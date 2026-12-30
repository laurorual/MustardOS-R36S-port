#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# P3 (decisions 53 and 93): yabasanshiro-pirry, the RK3326-optimized
# YabaSanshiro (github.com/pirrypirrypirry/yabasanshiro-pirry, GPL-2.0+),
# dArkOSen's and ROCKNIX's Saturn emulator for this SoC, built from source
# with its release's flags (README: -O3 -mcpu=cortex-a35, LTO). No Boost,
# libcurl only by dlopen (RetroAchievements). Our patches
# (port/patches/yabasanshiro-pirry) go on top: data in $HOME itself, saves
# in $HOME/save, dArkOSen's button order, vblank flips, the T2 fps log, a
# crash stack, auto save state.
#
#   build-yabasanshiro-pirry.sh build   offline, in the phase4-rootfs
#       container: the clone build/yabasanshiro-pirry-src (pinned commit),
#       eigen from build/yabasanshiro-sa-src (the same submodule commit),
#       build/yabasanshiro-sa-deps and libpng as build-yabasanshiro-sa.sh
#       -> build/m8/yabasanshiro-pirry/tree/opt/muos/share/emulator/
#       yabasanshiro-pirry/yabasanshiro
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
work=$repo/build/phase4 area=$repo/build/m8/yabasanshiro-pirry
tree=$area/tree dest=opt/muos/share/emulator/yabasanshiro-pirry
src=$repo/build/yabasanshiro-pirry-src src_commit=381d4ad9e7118c928231513413318fe18fae138b # v1.6.4 + PR 8
eigen=$repo/build/yabasanshiro-sa-src/yabause/src/retro_arena/nanogui-sdl/ext/eigen
eigen_commit=c34a9130bc585b288703bd9716d7efae194974e2
png=$repo/build/m8/dl/libpng-1.6.37.tar.gz
png_sha=daeb2620d829575513e35fecc83f0d3791a620b9b93d800b763542ece9390fb4
deps=$repo/build/yabasanshiro-sa-deps
case "${1:-}" in
build)
    for d in "$src:$src_commit" "$eigen:$eigen_commit" \
             "$deps/zlib:50893291621658f355bc5b4d450a8d06a563053d" \
             "$deps/json:359f98d14065bf4e53eeb274f5987fd08f16e5bf" \
             "$deps/libchdr:074ff1614f2a685f2b5a95b0e788bff6297d5680"; do
        [ "$(git -C "${d%:*}" rev-parse HEAD 2>/dev/null)" = "${d##*:}" ] || { echo "${d%:*} is not at ${d##*:}" >&2; exit 1; }
    done
    [ "$(sha256sum "$png" | cut -d' ' -f1)" = "$png_sha" ] || { echo 'libpng tarball SHA256 mismatch' >&2; exit 1; }
    stage=$area/stage
    rm -rf "$stage" "$tree"; mkdir -p "$stage/patches" "$area/logs"
    cp -r --reflink=auto "$src/yabause" "$stage/yabause"
    rmdir "$stage/yabause/src/retro_arena/nanogui-sdl/ext/eigen" 2>/dev/null || :
    cp -r --reflink=auto "$eigen" "$stage/yabause/src/retro_arena/nanogui-sdl/ext/eigen"
    cp "$repo"/port/patches/yabasanshiro-pirry/*.patch "$stage/patches/"
    code='set -eu
sdk=/work/graphics-config/output/host
export PATH=$sdk/bin:$PATH CCACHE_DISABLE=1
cross=aarch64-buildroot-linux-gnu
cd /stage
for p in /stage/patches/*.patch; do patch -s -Np1 < "$p"; done
ra=yabause/src/retro_arena
# offline: the ExternalProjects clone the pinned local copies in /deps
sed -i "s#^set(ZLIB_URL .*#set(ZLIB_URL /deps/zlib)#" yabause/CMake/Packages/external_zlib.cmake
sed -i "s#^set(png_URL .*#set(png_URL file:///png.tar.gz)#" yabause/CMake/Packages/external_libpng.cmake
sed -i "s#GIT_REPOSITORY \"https://github.com/devmiyax/libchdr.git\"#GIT_REPOSITORY /deps/libchdr#" yabause/CMake/Packages/external_libchdr.cmake
sed -i "s#GIT_REPOSITORY https://github.com/nlohmann/json.git#GIT_REPOSITORY /deps/json#; s#GIT_TAG v3.2.0#GIT_TAG 359f98d14065bf4e53eeb274f5987fd08f16e5bf#" $ra/CMakeLists.txt
grep -q "/deps/libchdr" yabause/CMake/Packages/external_libchdr.cmake && grep -q "/deps/json" $ra/CMakeLists.txt
# no desktop libGL in this sysroot: GLES3 by EGL is enough
sed -i "s/^\tif (OPENGL_FOUND )$/\tif (OPENGL_FOUND OR USE_EGL)/" yabause/src/CMakeLists.txt
grep -q "if (OPENGL_FOUND OR USE_EGL)" yabause/src/CMakeLists.txt
# cross and LTO: the dependencies need the toolchain file and gcc-ar too
sed -i "s#^\( *\)\\\${ADDITIONAL_CMAKE_ARGS}#\1\\\${ADDITIONAL_CMAKE_ARGS} -DCMAKE_TOOLCHAIN_FILE=\\\${CMAKE_TOOLCHAIN_FILE} -DCMAKE_AR=\\\${CMAKE_AR} -DCMAKE_RANLIB=\\\${CMAKE_RANLIB}#" \
    yabause/CMake/Packages/external_zlib.cmake yabause/CMake/Packages/external_libchdr.cmake \
    yabause/CMake/Packages/external_libpng.cmake
# an obsolete, empty header this sysroot lacks (dArkOS patch 03)
grep -rl "GLES3/gl3ext.h" yabause/src --include=*.c --include=*.h --include=*.cpp | xargs sed -i "/#include <GLES3\/gl3ext.h>/d"
# one nanovg (M8d T3 5, build-yabasanshiro-sa.sh): the menu carries an older
# one whose renderFill lacks an argument; mixed, the menu crashed
for f in nanovg.c nanovg.h nanovg_gl.h nanovg_gl_utils.h fontstash.h stb_image.h stb_truetype.h; do cp yabause/src/nanovg/$f $ra/nanogui-sdl/ext/nanovg/; done
# the data directory is $HOME itself (the launcher sets it), not hidden
sed -i "s#\"/\.yabasanshiro/#\"/#" $ra/main.cpp $ra/Preference.cpp $ra/RetroAchievements.cpp
sed -i "s#~/\.yabasanshiro/#MUOS/port/yabasanshiro-pirry/#g" $ra/MenuScreen.cpp
! grep -n "\"[^\"]*/\.yabasanshiro" $ra/*.cpp
mkdir -p build && cd build
W="-Wno-implicit-function-declaration -Wno-incompatible-pointer-types -Wno-int-conversion"
F="-O3 -mcpu=cortex-a35 -fno-strict-aliasing -D_GNU_SOURCE -flto=8 -fno-fat-lto-objects -ffile-prefix-map=/stage=."
cmake ../yabause -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake \
    -DYAB_PORTS=retro_arena -DYAB_WANT_DYNAREC_DEVMIYAX=ON -DYAB_WANT_VULKAN=OFF -DUSE_EGL=ON \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_FLAGS="$F $W" -DCMAKE_CXX_FLAGS="$F" \
    -DCMAKE_EXE_LINKER_FLAGS="-Wl,--allow-multiple-definition -flto=8 -O3 -mcpu=cortex-a35" \
    -DCMAKE_AR=$sdk/bin/$cross-gcc-ar -DCMAKE_RANLIB=$sdk/bin/$cross-gcc-ranlib \
    -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=BOTH -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=BOTH \
    -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=BOTH
make -j8
cp src/retro_arena/yabasanshiro /stage/yabasanshiro.debug
$cross-strip src/retro_arena/yabasanshiro'
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec -v "$work:/work:ro,z" -v "$stage:/stage:rw,z" \
        -v "$deps:/deps:ro,z" -v "$png:/png.tar.gz:ro,z" "$(cat "$work/rootfs-container.iid")" sh -c "$code" \
        > "$area/logs/build.log" 2>&1 ||
        { tail -40 "$area/logs/build.log"; echo "build failed (log $area/logs/build.log)" >&2; exit 1; }
    mkdir -p "$tree/$dest"
    cp "$stage/build/src/retro_arena/yabasanshiro" "$tree/$dest/"
    # unstripped copy for addr2line on a crash stack (not shipped)
    mv "$stage/yabasanshiro.debug" "$area/yabasanshiro.debug"
    cp "$src/LICENSE" "$src/THIRD-PARTY-NOTICES.md" "$tree/$dest/"
    rm -rf "$stage"
    (cd "$tree/$dest" && find . -type f | sort | xargs -d '\n' sha256sum > "$area/SHA256SUMS")
    ls -l "$tree/$dest" ;;
*) sed -n '4,22p' "$0"; exit 2 ;;
esac
