#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M20 (decision 61): the armhf (32-bit) userland PortMaster's armhf-only
# ports need. A second Buildroot (the image's tree, 2025.02.19, the same
# glibc 2.41/gcc 13 and kernel headers) for cortex-a35 AArch32 hard-float
# builds the libraries; `stage` copies them into a tree for the image:
#   /usr/lib32/*            the shared libraries (glibc, libstdc++, SDL2 and
#                           its add-ons, OpenAL, PipeWire client, codecs…)
#   /usr/lib32/libmali.so.1 Hardkernel's r13p0 arm32 member (the same driver
#                           release as the aarch64 one) + EGL/GLES/gbm links
#   /lib/ld-linux-armhf.so.3 -> /usr/lib32/ld-linux-armhf.so.3 (PortMaster's
#                           device_info.txt tests it: DEVICE_HAS_ARMHF)
#   /usr/lib32/libmuos-levelbar.so  the armhf volume/brightness bar
#                           (build-levelbar.sh)
#   /usr/lib32/ld.so.conf   /usr/lib32 (the input of the cache only: Buildroot
#                           refuses an /etc/ld.so.conf in its target)
#   /etc/ld.so.cache        written by the armhf ldconfig under qemu-armhf:
#                           armhf entries only, the aarch64 loader skips
#                           them and keeps its default paths
#
#   build-armhf.sh prepare | source | build | stage | status
#
# source uses the network (shared download cache build/phase4/rootfs-downloads);
# build runs offline, detached (container muos-r35s-armhf, log
# build/m20/armhf/logs/build.log). Output tree: build/m20/armhf/tree.
set -euo pipefail
export LC_ALL=C
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
work=$repo/build/phase4 area=$repo/build/m20/armhf out=$area/output tree=$area/tree
defconfig=$repo/port/device/rk-r35s-p0/armhf.defconfig
mali_zip=$work/mali-r13/rk3326_r13p0_gbm_with_vulkan_and_cl.zip
mali_member=libmali.so_rk3326_gbm_arm32_r13p0_with_vulkan_and_cl
mali_sha=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["mali_arm32_sha256"])' "$repo/port/packaging/armhf.json" 2>/dev/null || true)
name=muos-r35s-armhf
mkdir -p "$area/logs"
iid() { cat "$work/rootfs-container.iid"; }
running() { podman container exists "$name" && [ "$(podman inspect --format '{{.State.Running}}' "$name")" = true ]; }
# shellcheck disable=SC2054 # commas are inside option values
opts=(--read-only --cap-drop=all --security-opt=no-new-privileges --userns=keep-id
    --memory=12g --pids-limit=2048 --tmpfs /tmp:rw,nosuid,nodev,size=2g
    -v "$work:/work:ro,z" -v "$work/rootfs-downloads:/work/rootfs-downloads:rw,z"
    -v "$area:/a:rw,z" -v "$repo/port:/port:ro,z" -w /work/buildroot
    -e SOURCE_DATE_EPOCH="$(git -C "$work/buildroot" show -s --format=%ct HEAD)")
make_args='O=/a/output BR2_DL_DIR=/work/rootfs-downloads'
case "${1:-status}" in
prepare)
    ! running || { echo 'a job is running' >&2; exit 1; }
    cp "$defconfig" "$area/armhf.defconfig"
    podman run --rm --network=none "${opts[@]}" "$(iid)" sh -euc "make $make_args BR2_DEFCONFIG=/a/armhf.defconfig defconfig" \
        > "$area/logs/prepare.log" 2>&1
    while IFS= read -r l; do
        case "$l" in BR2_*=*) grep -qxF "$l" "$out/.config" || { echo "not applied: $l" >&2; exit 1; } ;; esac
    done < "$defconfig"
    echo "prepared $(grep -c '^BR2_PACKAGE_.*=y' "$out/.config") package options" ;;
source|build)
    ! running || { echo 'a job is running; use status' >&2; exit 1; }
    cmp -s "$defconfig" "$area/armhf.defconfig" || { echo 'defconfig changed: run prepare' >&2; exit 1; }
    podman container exists "$name" && podman rm "$name" >/dev/null
    net=none goal="${GOAL:+$GOAL }all" # GOAL: e.g. pipewire-dirclean (a patch changed)
    [ "$1" = source ] && { net=pasta; goal=source; }
    # As in build-image.sh: SDL2 configured before PipeWire was in staging
    # has no pipewire audio driver; rebuilt from scratch once it is there.
    sdl_fix="strings /a/output/target/usr/lib/libSDL2-2.0.so.0 | grep -q libpipewire || { echo '>>> armhf: SDL2 lacks pipewire: sdl2-dirclean + rebuild'; make $make_args sdl2-dirclean && make $make_args BR2_JLEVEL=${JOBS:-$(nproc)} all; }"
    [ "$1" = build ] || sdl_fix=true
    podman run --detach --name "$name" --network="$net" "${opts[@]}" "$(iid)" sh -c \
        "{ make $make_args BR2_JLEVEL=${JOBS:-$(nproc)} $goal && $sdl_fix; } > /a/logs/$1.log 2>&1; echo \$? > /a/logs/$1.exit" >/dev/null
    echo "started $1 (log build/m20/armhf/logs/$1.log)" ;;
status)
    for s in source build; do
        [ -f "$area/logs/$s.log" ] || continue
        printf '%s: exit=%s last=%s\n' "$s" "$(cat "$area/logs/$s.exit" 2>/dev/null || echo pending)" \
            "$(grep '^>>>' "$area/logs/$s.log" | tail -1 | cut -c1-100)"
    done ;;
stage)
    [ "$(cat "$area/logs/build.exit" 2>/dev/null)" = 0 ] || { echo 'run build first' >&2; exit 1; }
    t=$out/target
    rm -rf "$tree.tmp"; mkdir -p "$tree.tmp/usr/lib32" "$tree.tmp/lib" "$tree.tmp/etc"
    # every shared library of the armhf target (lib and usr/lib), links kept;
    # the PipeWire/SPA plugin folders the client library loads, gconv for iconv
    (cd "$t" && find lib usr/lib -maxdepth 1 \( -name '*.so' -o -name '*.so.*' \) ! -name '*.py' \( -type f -o -type l \) -print0) |
        while IFS= read -r -d '' f; do cp -a "$t/$f" "$tree.tmp/usr/lib32/"; done
    for d in spa-0.2 pipewire-0.3 gconv alsa-lib; do
        [ -d "$t/usr/lib/$d" ] && cp -a "$t/usr/lib/$d" "$tree.tmp/usr/lib32/"
    done
    # the Mali blob: Hardkernel's arm32 member instead of Buildroot's
    # rockchip-mali (same release as the image's aarch64 one)
    rm -f "$tree.tmp"/usr/lib32/libmali* "$tree.tmp"/usr/lib32/libEGL.so* "$tree.tmp"/usr/lib32/libGLESv*.so* \
        "$tree.tmp"/usr/lib32/libgbm.so* "$tree.tmp"/usr/lib32/libOpenCL.so* "$tree.tmp"/usr/lib32/libMali*
    python3 -I -c 'import sys, zipfile; open(sys.argv[3], "wb").write(zipfile.ZipFile(sys.argv[1]).read(sys.argv[2]))' \
        "$mali_zip" "$mali_member" "$tree.tmp/usr/lib32/libmali.so.1"
    got=$(sha256sum "$tree.tmp/usr/lib32/libmali.so.1" | cut -d' ' -f1)
    [ -z "$mali_sha" ] || [ "$got" = "$mali_sha" ] || { echo "libmali arm32 $got != $mali_sha" >&2; exit 1; }
    chmod 0755 "$tree.tmp/usr/lib32/libmali.so.1"
    for l in libmali.so libEGL.so libEGL.so.1 libGLESv1_CM.so libGLESv1_CM.so.1 libGLESv2.so libGLESv2.so.2 \
        libgbm.so libgbm.so.1 libOpenCL.so libOpenCL.so.1; do
        ln -sfn libmali.so.1 "$tree.tmp/usr/lib32/$l"
    done
    ln -sfn /usr/lib32/ld-linux-armhf.so.3 "$tree.tmp/lib/ld-linux-armhf.so.3"
    echo /usr/lib32 > "$tree.tmp/usr/lib32/ld.so.conf"
    # v1.1.3 (T3 round 6): the armhf volume/brightness bar (build-levelbar.sh),
    # in the cache (ldconfig takes lib*.so* names only) so launchers preload it
    # by name (LD_PRELOAD=libmuos-levelbar.so, /usr/lib has the link too:
    # each loader finds its own class)
    lb=$repo/build/m12/levelbar/tree/usr/lib32/muos-levelbar.so
    [ -f "$lb" ] || { echo "run build-levelbar.sh first ($lb)" >&2; exit 1; }
    install -m 0755 "$lb" "$tree.tmp/usr/lib32/libmuos-levelbar.so"
    # the cache: the armhf ldconfig (from the armhf target) under qemu-armhf
    cp "$out/host/arm-buildroot-linux-gnueabihf/sysroot/sbin/ldconfig" "$area/ldconfig.armhf" # Buildroot keeps it out of the target
    podman run --rm --network=none --read-only --cap-drop=all --userns=keep-id -v "$area:/a:rw,z" "$(iid)" \
        sh -euc 'qemu-armhf -L /a/output/target /a/ldconfig.armhf -r /a/tree.tmp -C /etc/ld.so.cache -f /usr/lib32/ld.so.conf -X'
    n=$(find "$tree.tmp/usr/lib32" -maxdepth 1 -type f -name '*.so*' | wc -l)
    rm -rf "$tree"; mv "$tree.tmp" "$tree"
    echo "armhf tree: $n libraries, $(du -sh "$tree" | cut -f1); libmali arm32 $got" ;;
*) sed -n '3,22p' "$0"; exit 2 ;;
esac
