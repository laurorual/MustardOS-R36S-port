#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# P3 (decision 102): standalone Flycast v2.7 with jokubasver's RK3326 patches
# (github.com/lcdyk0517/3326_cores_builds, scripts/build_flycast.sh: shorter
# JIT code, ten SH4 registers kept in ARM registers, direct memory access,
# threaded sound, Vulkan depth/sorting fixes), his flags (clang, ThinLTO, his
# PGO profile) and the port's patches (port/patches/flycast-jk). The Flycast
# commit is the flycast2 row of build-cores.sh. The compiler is Fedora's
# clang (port/packaging/clang-toolchain.Containerfile), headers, libstdc++ and
# libraries are the port's Buildroot SDK.
#   build-flycast-jk.sh image   network: the clang container image
#   build-flycast-jk.sh fetch   network: his recipes at the pin, SoundTouch
#   build-flycast-jk.sh build   offline -> build/m8/flycast-jk/tree/opt/muos/
#                               share/emulator/flycast/flycast
set -euo pipefail
export LC_ALL=C
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
jk=$repo/build/jb-src/recipes jk_commit=17ad21027563e70241680686f916829ec00498bd
st=$repo/build/davcast-src/soundtouch st_commit=b281fda49645c158c2085e1f2e0c3b82c84379ac
img=localhost/muos-r35s-clang:43 work=$repo/build/phase4 area=$repo/build/m8/flycast-jk
tree=$area/tree dest=opt/muos/share/emulator/flycast
read -r _ _ commit want _ < <(grep "^flycast2 " "$repo/port/scripts/build-cores.sh")
tarball=$repo/build/m3c/cores/cache/flycast2-$commit.tar
case "${1:-}" in
image)
    podman build -q -t "$img" -f "$repo/port/packaging/clang-toolchain.Containerfile" "$repo/port/packaging"; exit ;;
fetch)
    [ -d "$jk/.git" ] || git clone -q https://github.com/lcdyk0517/3326_cores_builds.git "$jk"
    git -C "$jk" fetch -q origin; git -C "$jk" checkout -q "$jk_commit"
    [ -d "$st/.git" ] || git clone -q https://github.com/stenzek/soundtouch.git "$st"
    git -C "$st" checkout -q "$st_commit"; echo fetched; exit ;;
build) ;;
*) sed -n '4,18p' "$0"; exit 2 ;;
esac
[ "$(git -C "$jk" rev-parse HEAD)" = "$jk_commit" ] && [ "$(git -C "$st" rev-parse HEAD)" = "$st_commit" ] ||
    { echo 'not at the pinned commits (fetch)' >&2; exit 1; }
[ "$(sha256sum "$tarball" | cut -d' ' -f1)" = "$want" ] || { echo 'flycast2 tarball SHA256 mismatch' >&2; exit 1; }
stage=$area/stage; rm -rf "$stage" "$tree"; mkdir -p "$stage" "$area/logs"
tar -C "$stage" -xf "$tarball"
cp -r --reflink=auto "$st" "$stage/src/core/deps/soundtouch"
code='set -eu
sdk=/work/graphics-config/output/host tgt=aarch64-buildroot-linux-gnu
root=$sdk/$tgt/sysroot
cd /stage/src
for p in "" -speed -input -vulkan-depth -wince-idle -vulkan-sort -direct-memory -fixed-registers -opengl -onchip-ram -defaults; do
    patch -s -Np1 < "/jk/patch/flycast-v2.7$p.patch"
done
for p in /patches/*.patch; do patch -s -Np1 < "$p"; done
xz -dc /jk/patch/flycast-v2.7.profdata.xz > /stage/flycast.profdata
cat > /stage/tc.cmake <<EOF
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)
set(CMAKE_SYSROOT $root)
foreach(l C CXX ASM)
    set(CMAKE_\${l}_COMPILER_TARGET $tgt)
endforeach()
set(CMAKE_C_COMPILER /usr/bin/clang)
set(CMAKE_CXX_COMPILER /usr/bin/clang++)
set(CMAKE_ASM_COMPILER /usr/bin/clang)
set(CMAKE_AR /usr/bin/llvm-ar)
set(CMAKE_RANLIB /usr/bin/llvm-ranlib)
set(CMAKE_FIND_ROOT_PATH $root)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
set(CMAKE_EXE_LINKER_FLAGS_INIT "-fuse-ld=lld -Wl,--gc-sections")
EOF
export PKG_CONFIG_SYSROOT_DIR=$root PKG_CONFIG_LIBDIR=$root/usr/lib/pkgconfig:$root/usr/share/pkgconfig
G=--gcc-install-dir=$sdk/lib/gcc/$tgt/13.4.0
F="$G -O3 -mcpu=cortex-a35+crc+crypto -mno-outline-atomics -fno-plt -fno-strict-aliasing -flto=thin"
F="$F -fprofile-use=/stage/flycast.profdata -mllvm -static-func-full-module-prefix=false"
F="$F -Wno-profile-instr-unprofiled -Wno-profile-instr-out-of-date -Wno-backend-plugin -ffile-prefix-map=/stage=."
cmake -G Ninja -B /stage/b -DCMAKE_TOOLCHAIN_FILE=/stage/tc.cmake -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_FLAGS="$F" -DCMAKE_CXX_FLAGS="$F" -DCMAKE_ASM_FLAGS="$G" -DARCHITECTURE=arm64 -DUSE_GLES=ON -DUSE_GLES2=OFF -DUSE_OPENMP=OFF \
    -DUSE_VULKAN=ON -DUSE_HOST_SDL=ON -DUSE_ALSA=ON -DUSE_PULSEAUDIO=OFF -DUSE_LIBAO=OFF -DUSE_BREAKPAD=OFF \
    -DWITH_SYSTEM_ZLIB=ON -DCMAKE_POLICY_VERSION_MINIMUM=3.5
ninja -C /stage/b -j"$JOBS" flycast
llvm-strip /stage/b/flycast'
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec -e JOBS="${JOBS:-12}" -e HOME=/tmp -v "$work:/work:ro,z" \
    -v "$stage:/stage:rw,z" -v "$jk:/jk:ro,z" -v "$repo/port/patches/flycast-jk:/patches:ro,z" "$img" sh -c "$code" \
    > "$area/logs/build.log" 2>&1 || { tail -25 "$area/logs/build.log"; echo "build failed (log $area/logs/build.log)" >&2; exit 1; }
mkdir -p "$tree/$dest"
cp "$stage/b/flycast" "$stage/src/LICENSE" "$tree/$dest/"
rm -rf "$stage"
(cd "$tree/$dest" && find . -type f | sort | xargs -d '\n' sha256sum > "$area/SHA256SUMS")
ls -l "$tree/$dest"
