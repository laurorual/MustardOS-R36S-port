#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# P3 (decision 102): PPSSPP 2.0.2 with jokubasver's RK3326 patches
# (github.com/lcdyk0517/3326_cores_builds, scripts/build_ppsspp.sh modern: GE
# lists on their own thread, less work per draw and per block, NEON video and
# sound mixing) and his flags (clang, ThinLTO, his PGO profile). Compiler: port/packaging/
# clang-toolchain.Containerfile (build-flycast-jk.sh image); headers,
# libstdc++ and libraries: the port's Buildroot SDK. SDL3 is the one
# DavStation ships (build-davstation.sh deps), found at run time beside it
# (RPATH). No SDL3_ttf: the atlas fonts, as the port's other PPSSPPs.
#   build-ppsspp-jk.sh fetch   network: PPSSPP at the pin with submodules
#                              (the recipes: build-flycast-jk.sh fetch)
#   build-ppsspp-jk.sh build   offline -> build/m8/ppsspp-jk/tree/opt/muos/
#                              share/emulator/ppsspp/ (PPSSPPSDL, assets/)
set -euo pipefail
export LC_ALL=C
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
src=$repo/build/jb-src/ppsspp src_commit=facf1f401c5fe1cf56c66463352c80ec1f2f7419 # v2.0.2
jk=$repo/build/jb-src/recipes
jk_commit=$(sed -n 's/^jk=.* jk_commit=//p' "$repo/port/scripts/build-flycast-jk.sh")
deps=$repo/build/m8/davstation/deps
img=localhost/muos-r35s-clang:43 work=$repo/build/phase4 area=$repo/build/m8/ppsspp-jk
tree=$area/tree dest=opt/muos/share/emulator/ppsspp
case "${1:-}" in
fetch)
    [ -d "$src/.git" ] || { git init -q "$src"; git -C "$src" remote add origin https://github.com/hrydgard/ppsspp.git; }
    git -C "$src" fetch -q --depth 1 origin "$src_commit"; git -C "$src" checkout -q "$src_commit"
    git -C "$src" submodule --quiet update --init --recursive --depth 1 --jobs 8; echo fetched; exit ;;
build) ;;
*) sed -n '4,19p' "$0"; exit 2 ;;
esac
[ "$(git -C "$jk" rev-parse HEAD)" = "$jk_commit" ] && [ "$(git -C "$src" rev-parse HEAD)" = "$src_commit" ] ||
    { echo 'not at the pinned commits (fetch)' >&2; exit 1; }
[ -z "$(git -C "$src" status --porcelain)" ] || { echo "$src has local changes" >&2; exit 1; }
[ -d "$deps/lib/cmake/SDL3" ] || { echo 'run build-davstation.sh deps first' >&2; exit 1; }
stage=$area/stage; rm -rf "$stage" "$tree"; mkdir -p "$stage" "$area/logs"
cp -r --reflink=auto "$src" "$stage/src"
code='set -eu
sdk=/work/graphics-config/output/host tgt=aarch64-buildroot-linux-gnu
root=$sdk/$tgt/sysroot
cd /stage/src
patch -s -Np1 < /jk/patch/ppsspp.patch
patch -s -Np1 < /jk/patch/ppsspp-ffmpeg-neon.patch
# no SDL3_ttf in the SDK: the atlas fonts, the path of the Switch build
sed -i "s/^if(SDL_LIB_TARGET AND NOT USE_LIBNX AND NOT MACOSX)/if(OFF)/" CMakeLists.txt
xz -dc /jk/patch/ppsspp.profdata.xz > /stage/ppsspp.profdata
cat > /stage/tc.cmake <<EOF
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)
set(CMAKE_SYSROOT $root)
set(CMAKE_C_COMPILER_TARGET $tgt)
set(CMAKE_CXX_COMPILER_TARGET $tgt)
set(CMAKE_ASM_COMPILER_TARGET $tgt)
set(CMAKE_C_COMPILER /usr/bin/clang)
set(CMAKE_CXX_COMPILER /usr/bin/clang++)
set(CMAKE_ASM_COMPILER /usr/bin/clang)
set(CMAKE_AR /usr/bin/llvm-ar)
set(CMAKE_RANLIB /usr/bin/llvm-ranlib)
set(CMAKE_FIND_ROOT_PATH $root /deps)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
EOF
export PKG_CONFIG_SYSROOT_DIR=$root PKG_CONFIG_LIBDIR=$root/usr/lib/pkgconfig:$root/usr/share/pkgconfig
G=--gcc-install-dir=$sdk/lib/gcc/$tgt/13.4.0
# lld refuses the libmali blob (section symbols in the global part of its
# table): link against a stub with the same functions
mkdir -p /stage/stub
for l in GLESv2:gl EGL:egl; do
    llvm-nm -D --defined-only $root/usr/lib64/lib${l%:*}.so | sed -n "s/.* T \(${l#*:}[A-Z][A-Za-z0-9]*\)$/.globl \1\n.type \1,%function\n\1:/p" > /stage/stub/s.s
    clang --target=$tgt $G --sysroot=$root -fuse-ld=lld -nostdlib -shared -Wl,-soname,lib${l%:*}.so -o /stage/stub/lib${l%:*}.so /stage/stub/s.s
done
F="$G -O3 -fomit-frame-pointer -mcpu=cortex-a35+crc+crypto -mtune=cortex-a35 -fno-plt -mno-outline-atomics -ffile-prefix-map=/stage=."
cmake -G Ninja -S . -B /stage/b -DCMAKE_TOOLCHAIN_FILE=/stage/tc.cmake -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CXX_STANDARD=17 -DCMAKE_CXX_STANDARD_REQUIRED=ON \
    -DCMAKE_C_FLAGS="$F" -DCMAKE_CXX_FLAGS="$F -fno-strict-aliasing" -DCMAKE_ASM_FLAGS="$G" \
    -DCMAKE_EXE_LINKER_FLAGS="-fuse-ld=lld -L/stage/stub" -DPPSSPP_PROFILE=/stage/ppsspp.profdata \
    -DSDL3_DIR=/deps/lib/cmake/SDL3 -DFFMPEG_DIR= -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
    -DCMAKE_INSTALL_RPATH="\$ORIGIN/../davstation/lib" -DCMAKE_INSTALL_RPATH_USE_LINK_PATH=OFF \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DGOLD=ON -DVULKAN=ON -DUSING_EGL=OFF -DUSING_GLES2=ON -DUSE_FFMPEG=ON \
    -DUSE_SYSTEM_FFMPEG=OFF -DUSE_SYSTEM_LIBPNG=OFF -DUSE_VULKAN_DISPLAY_KHR=ON -DUSING_X11_VULKAN=OFF -DPPSSPP_NO_X11=ON \
    -DUSE_WAYLAND_WSI=OFF -DUSING_FBDEV=ON -DUSE_MINIUPNPC=OFF -DUSING_QT_UI=OFF -DUSE_DISCORD=OFF -DUNITTEST=OFF
ninja -C /stage/b -j"$JOBS" PPSSPPGold
llvm-strip /stage/b/PPSSPPGold'
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec -e JOBS="${JOBS:-12}" -e HOME=/tmp -v "$work:/work:ro,z" -v "$deps:/deps:ro,z" \
    -v "$stage:/stage:rw,z" -v "$jk:/jk:ro,z" "$img" sh -c "$code" \
    > "$area/logs/build.log" 2>&1 || { tail -25 "$area/logs/build.log"; echo "build failed (log $area/logs/build.log)" >&2; exit 1; }
mkdir -p "$tree/$dest"
cp "$stage/b/PPSSPPGold" "$tree/$dest/PPSSPPSDL"
cp -rL "$stage/b/assets" "$tree/$dest/"
rm -rf "$tree/$dest/assets/debugger"
cp "$src/LICENSE.TXT" "$tree/$dest/"
rm -rf "$stage"
(cd "$tree/$dest" && find . -type f | sort | xargs -d '\n' sha256sum > "$area/SHA256SUMS")
du -sh "$tree/$dest"; ls -l "$tree/$dest"
