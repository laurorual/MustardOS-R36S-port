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
variant=${2:-}
row=ppsspp name=ppsspp patches=ppsspp
xc='' xcxx='' xld='' vk=OFF
[ "$variant" != vk ] || { name=ppsspp-vk vk=ON; }
# 2021 code predates GCC 14's header clean-ups (strcasecmp, uint8_t)
case $variant in 2021*) ;; *) false ;; esac && { row=ppsspp2021 name=ppsspp-2021 patches=ppsspp-2021
    xc='-include strings.h' xcxx='-include cstdint -include strings.h'
    xld=-no-pie; } # its bundled FFmpeg .a files are not PIC (dArkOS rebuilds them)
[ "$variant" != 2021vk ] || { name=ppsspp-2021-vk vk=ON; }
work=$repo/build/phase4 area=$repo/build/m8/$name
tree=$area/tree dest=opt/muos/share/emulator/$name
mkdir -p "$area/logs"
read -r _ _ commit want _ < <(grep "^$row " "$repo/port/scripts/build-cores.sh")
tarball=$repo/build/m3c/cores/cache/$row-$commit.tar
case "${1:-}" in
build)
    [ -s "$tarball" ] || { echo "run build-cores.sh fetch ppsspp first" >&2; exit 1; }
    [ "$(sha256sum "$tarball" | cut -d' ' -f1)" = "$want" ] || { echo 'ppsspp tarball SHA256 mismatch' >&2; exit 1; }
    stage=$area/stage; rm -rf "$stage" "$tree"; mkdir -p "$stage"
    tar -C "$stage" -xf "$tarball"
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
    -DCMAKE_CXX_FLAGS="-fpermissive -ffile-prefix-map=/stage=. $XCXX" -DCMAKE_EXE_LINKER_FLAGS="$XLD"
make -j8 PPSSPPSDL
aarch64-buildroot-linux-gnu-strip PPSSPPSDL'
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec -e XC="$xc" -e XCXX="$xcxx" -e XLD="$xld" -e VK="$vk" -v "$work:/work:ro,z" -v "$stage:/stage:rw,z" \
        -v "$repo/port/patches/$patches:/patches:ro,z" "$(cat "$work/rootfs-container.iid")" sh -c "$code" \
        > "$area/logs/build.log" 2>&1 ||
        { tail -25 "$area/logs/build.log"; echo "build failed (log $area/logs/build.log)" >&2; exit 1; }
    mkdir -p "$tree/$dest"
    cp "$stage/src/build/PPSSPPSDL" "$tree/$dest/"
    # dArkOS ships build/assets whole; the debugger web UI and the PPSSPP
    # UI's own language files are left out (unused on this device)
    cp -r "$stage/src/build/assets" "$tree/$dest/"
    rm -rf "$tree/$dest/assets/debugger"
    cp "$stage/src/LICENSE.TXT" "$tree/$dest/"
    rm -rf "$stage"
    (cd "$tree/$dest" && find . -type f | sort | xargs -d '\n' sha256sum > "$area/SHA256SUMS")
    du -sh "$tree/$dest"; grep -c . "$area/SHA256SUMS" ;;
*) sed -n '3,21p' "$0"; exit 2 ;;
esac
