#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# M8 (decision 20; the user, 2026-11-20: standalone emulators follow
# dArkOSen): standalone PPSSPP (PPSSPPSDL) as dArkOS builds it for RK3326
# (christianhaitian/rk3326_core_builds scripts/ppsspp.sh): tag v1.20.4, its
# patches (port/patches/ppsspp, 001/002/003/006/007/008: no mouse, the
# handheld input, window size, FMV stutter, no mute), GLES2 without EGL
# (SDL's GL context), FBDEV, bundled FFmpeg, no Vulkan/Qt/Discord/UPnP, C
# flags -Ofast ... -mtune=cortex-a35 (its later -DCMAKE_CXX_FLAGS replaces
# the C++ ones with -fpermissive, so C++ gets the Release -O3). Built with
# the Buildroot SDK (gcc) instead of the dArkOS chroot's clang.
#
#   build-ppsspp-sa.sh build   offline, in the phase4-rootfs container, from
#                              the pinned tarball of build-cores.sh (row
#                              ppsspp) -> build/m8/ppsspp/tree/opt/muos/
#                              share/emulator/ppsspp/ (PPSSPPSDL, assets/)
#   build-ppsspp-sa.sh build 2021   v1.12.3 -> build/m8/ppsspp-2021/tree
#                              (share/emulator/ppsspp-2021)
#   build-ppsspp-sa.sh build vk     M19 (5.10 + libmali g29p1): v1.20.4 with
#                              Vulkan through VK_KHR_display on SDL's
#                              KMSDRM window (needs an SDL2 built with
#                              Vulkan) -> build/m8/ppsspp-vk/tree
#   build-ppsspp-sa.sh build 2021vk M19 T3 round 16: v1.12.3 (its CPU core is
#                              faster than 1.20's on God of War) with the same
#                              Vulkan options -> build/m8/ppsspp-2021-vk/tree
#   build-ppsspp-sa.sh fetch dav    network: DavPSP's diff (below)
#   build-ppsspp-sa.sh build dav    DavPSP v1.0.0 (djparentx, DavOS's PSP
#                              default) with the Vulkan options ->
#                              build/m8/davpsp/tree (share/emulator/davpsp)
set -euo pipefail
export LC_ALL=C
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
# VARIANT 2021 (M8 T3 3, the user: test dArkOSen's other PSP emulator):
# dArkOS's "standalone-2021", tag v1.12.3 + its ppsspp-2021 patches
# (port/patches/ppsspp-2021: 001-005, 008, 009; 010 is the port's: the
# emulated RAM through shm_open, v1.12 left a 151 MB file in / per start),
# same flags. dArkOS's 006 (fix-fmv-stutter: SetupStreams skipped, the
# old "reads too much" FFmpeg path) is left out (M22 round 11, first
# suspect of God of War's opening OOM; videos play at full rate without
# it). 011 is the port's: with FrameSkip 1 (dArkOS's ini) a video drawn
# from memory can land only in skipped flips; the host frame then never
# ends (screen frozen) and every DrawPixels upload stays queued (+15 MB/s
# until the OOM killer, round 12); output is forced after 4 flips
# without any.
# VARIANT dav (P3, decision 82: DavOS's emulators first): DavPSP is
# PPSSPP v1.20.4 (fa50bb19, the ppsspp row) plus djparentx's changes (GE
# thread, ARM64 JIT, texture cache, SoundTouch time-stretch; dArkOS's
# patches 001-008 already in it); its submodules are v1.20.4's (checked by
# fetch). So the build reuses the ppsspp tarball and applies the
# v1.20.4..v1.0.0 diff (1 MB) instead of a second 1.9 GB tarball. Flags as
# DavPSP's README (C++ gets them too); binary "davpsp".
dav_commit=e6e36db71eff5ea53ecb7310c4fd7f8f4fe8b895 # DavPSP tag v1.0.0, 2026-12-15
dav_diff_sha=da99608a030616825a6be7f43970e1a8efd9716971e1444185decb272f3413f7
variant=${2:-}
row=ppsspp name=ppsspp patches=$repo/port/patches/ppsspp target=PPSSPPSDL
xc='' xcxx='-fpermissive' xld='' vk=OFF
[ "$variant" != vk ] || { name=ppsspp-vk vk=ON; }
fl='-Ofast -D_NDEBUG -march=armv8-a+crc -mtune=cortex-a35 -ftree-vectorize -funsafe-math-optimizations'
[ "$variant" != dav ] || { name=davpsp vk=ON target=davpsp xcxx="$fl -fpermissive"; }
# 2021 code predates GCC 14's header clean-ups (strcasecmp, uint8_t)
case $variant in 2021*) ;; *) false ;; esac && { row=ppsspp2021 name=ppsspp-2021 patches=$repo/port/patches/ppsspp-2021
    xc='-include strings.h' xcxx='-fpermissive -include cstdint -include strings.h'
    xld=-no-pie; } # its bundled FFmpeg .a files are not PIC (dArkOS rebuilds them)
[ "$variant" != 2021vk ] || { name=ppsspp-2021-vk vk=ON; }
work=$repo/build/phase4 area=$repo/build/m8/$name
tree=$area/tree dest=opt/muos/share/emulator/$name
mkdir -p "$area/logs"
read -r _ _ commit want _ < <(grep "^$row " "$repo/port/scripts/build-cores.sh")
tarball=$repo/build/m3c/cores/cache/$row-$commit.tar
dav_diff=$repo/build/m3c/cores/cache/davpsp-$dav_commit.diff
case "${1:-}" in
fetch)
    [ "$variant" = dav ] || { echo 'fetch: only "dav" (the others come from build-cores.sh fetch)' >&2; exit 2; }
    g=$area/git; rm -rf "$g"; git init -q "$g"
    git -C "$g" fetch -q --depth 1 https://github.com/djparentx/DavPSP "$dav_commit" && git -C "$g" tag dav FETCH_HEAD
    git -C "$g" fetch -q --depth 1 https://github.com/djparentx/DavPSP "$commit" && git -C "$g" tag base FETCH_HEAD
    subs() { git -C "$g" ls-tree -r "$1" | awk '$2 == "commit" {print $3, $4}'; }
    [ "$(subs base)" = "$(subs dav)" ] || { echo 'DavPSP submodules differ from v1.20.4: a tarball of its own is needed' >&2; exit 1; }
    git -C "$g" -c core.quotepath=off diff --no-color --full-index base dav > "$dav_diff"
    rm -rf "$g"
    [ "$(sha256sum "$dav_diff" | cut -d' ' -f1)" = "$dav_diff_sha" ] || { echo 'DavPSP diff SHA256 mismatch' >&2; exit 1; }
    echo "davpsp diff ok $dav_diff_sha" ;;
build)
    [ -s "$tarball" ] || { echo "run build-cores.sh fetch ppsspp first" >&2; exit 1; }
    [ "$(sha256sum "$tarball" | cut -d' ' -f1)" = "$want" ] || { echo 'ppsspp tarball SHA256 mismatch' >&2; exit 1; }
    stage=$area/stage; rm -rf "$stage" "$tree"; mkdir -p "$stage"
    tar -C "$stage" -xf "$tarball"
    if [ "$variant" = dav ]; then
        [ "$(sha256sum "$dav_diff" 2>/dev/null | cut -d' ' -f1)" = "$dav_diff_sha" ] || { echo 'run build-ppsspp-sa.sh fetch dav first' >&2; exit 1; }
        patches=$area/patches; rm -rf "$patches"; mkdir -p "$patches"
        cp "$dav_diff" "$patches/davpsp.patch"
    fi
    code='set -eu
sdk=/work/graphics-config/output/host
export PATH=$sdk/bin:$PATH CCACHE_DISABLE=1
cd /stage/src
for p in /patches/*.patch; do patch -s -Np1 < "$p"; done
# dArkOS builds without SDL2_ttf (not in its chroot): the atlas fonts. The
# SDK has the library, found by pkg-config only, which then breaks the link.
sed -i "s/^\(\s*\)pkg_check_modules(SDL2_ttf_PKGCONFIG /\1#&/" CMakeLists.txt
mkdir -p build && cd build
cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake \
    -DCMAKE_BUILD_TYPE=Release -DUSING_EGL=OFF -DUSING_GLES2=ON -DUSE_FFMPEG=YES \
    -DUSE_SYSTEM_FFMPEG=NO -DUSE_SYSTEM_LIBPNG=OFF -DVULKAN=$VK -DUSE_VULKAN_DISPLAY_KHR=$VK \
    -DUSING_X11_VULKAN=OFF -DUSE_WAYLAND_WSI=OFF -DUSING_FBDEV=ON -DUSE_MINIUPNPC=OFF \
    -DUSING_QT_UI=OFF -DUSE_DISCORD=OFF -DUNITTEST=OFF -DHEADLESS=OFF \
    -DCMAKE_DISABLE_FIND_PACKAGE_SDL2_ttf=TRUE -DCMAKE_DISABLE_FIND_PACKAGE_Fontconfig=TRUE \
    -DCMAKE_C_FLAGS="-Ofast -fno-tree-slp-vectorize -D_NDEBUG -march=armv8-a+crc -mtune=cortex-a35 -ftree-vectorize -funsafe-math-optimizations -ffile-prefix-map=/stage=. $XC" \
    -DCMAKE_CXX_FLAGS="-ffile-prefix-map=/stage=. $XCXX" -DCMAKE_EXE_LINKER_FLAGS="$XLD"
make -j8 "$TARGET"
aarch64-buildroot-linux-gnu-strip "$TARGET"'
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec -e XC="$xc" -e XCXX="$xcxx" -e XLD="$xld" -e VK="$vk" -e TARGET="$target" -v "$work:/work:ro,z" -v "$stage:/stage:rw,z" \
        -v "$patches:/patches:ro,z" "$(cat "$work/rootfs-container.iid")" sh -c "$code" \
        > "$area/logs/build.log" 2>&1 ||
        { tail -25 "$area/logs/build.log"; echo "build failed (log $area/logs/build.log)" >&2; exit 1; }
    mkdir -p "$tree/$dest"
    cp "$stage/src/build/$target" "$tree/$dest/"
    # dArkOS ships build/assets whole; the debugger web UI and the PPSSPP
    # UI's own language files are left out (unused on this device)
    cp -r "$stage/src/build/assets" "$tree/$dest/"
    rm -rf "$tree/$dest/assets/debugger"
    cp "$stage/src/LICENSE.TXT" "$tree/$dest/"
    # DavPSP links SoundTouch (LGPL-2.1)
    [ ! -e "$stage/src/ext/soundtouch/COPYING.TXT" ] || cp "$stage/src/ext/soundtouch/COPYING.TXT" "$tree/$dest/SOUNDTOUCH-COPYING.TXT"
    rm -rf "$stage"
    (cd "$tree/$dest" && find . -type f | sort | xargs -d '\n' sha256sum > "$area/SHA256SUMS")
    du -sh "$tree/$dest"; grep -c . "$area/SHA256SUMS" ;;
*) sed -n '3,29p' "$0"; exit 2 ;;
esac
