#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# P3 (decision 82): DavCast, DavOS's Dreamcast emulator (a Flycast fork by
# djparentx, GPL-2.0). Public source: the snapshot of 2026-11-21,
# github.com/pirrypirrypirry/Davcast = flyinghead/flycast 5aa091fd (the
# commit of the port's Flycast v2.7) + performance counters. The later
# DavCast (v1.0.0, "speed-fix") is a private repository; its public build
# recipe (djparentx/rk3326_core_builds_dArkOSen 559d7e9b, scripts/
# davcast.sh, MIT) is followed here: the same flags, ALSA from a writer
# thread with SoundTouch time stretch (port/patches/davcast 0001-0002, its
# patches 006-007), Vulkan and GLES, and PGO. The PGO profile is our own,
# recorded on the R35S (port/patches/davcast/pgo.tar.gz).
#   build-davcast.sh fetch     network: the pinned clones in build/davcast-src
#   build-davcast.sh build     offline, with the profile -> build/m8/davcast/
#                              tree/opt/muos/share/emulator/davcast
#   build-davcast.sh plain     the same without a profile -> build/m8/davcast-plain
#   build-davcast.sh generate  instrumented: writes *.gcda below
#                              $GCOV_PREFIX at exit -> build/m8/davcast-generate
#   build-davcast.sh profile DIR   pack the .gcda files found in DIR
# The variants use separate stages: they can be built at the same time.
set -euo pipefail
export LC_ALL=C
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
src=$repo/build/davcast-src/src src_commit=b4e87573c8b1b0aa9b1483dd783345d3d0c8959d
st=$repo/build/davcast-src/soundtouch st_commit=b281fda49645c158c2085e1f2e0c3b82c84379ac
subs="libchdr luabridge Vulkan-Headers VulkanMemoryAllocator glslang rcheevos asio libjuice websocketpp tinygettext freetype DreamPicoPort-API xbyak"
patches=$repo/port/patches/davcast work=$repo/build/phase4 dest=opt/muos/share/emulator/davcast
mode=${1:-}
case "$mode" in
fetch)
    [ -d "$src/.git" ] || git clone -q https://github.com/pirrypirrypirry/Davcast.git "$src"
    git -C "$src" checkout -q "$src_commit"
    for s in $subs; do git -C "$src" submodule --quiet update --init --recursive --depth 1 "core/deps/$s"; done
    [ -d "$st/.git" ] || git clone -q https://github.com/stenzek/soundtouch.git "$st"
    git -C "$st" checkout -q "$st_commit"; echo fetched; exit ;;
profile)
    d=${2:?DIR}; root=$(find "$d" -type d -path '*/stage/b' | head -n1)
    [ -n "$root" ] || { echo "no stage/b below $d" >&2; exit 1; }
    find "$root" -name '*.gcda' | wc -l
    tar -C "$root" --sort=name --owner=0 --group=0 --numeric-owner --mtime=@0 -c . | gzip -9n > "$patches/pgo.tar.gz"
    ls -l "$patches/pgo.tar.gz"; exit ;;
build) name=davcast ;;
plain | generate) name=davcast-$mode ;;
*) sed -n '4,25p' "$0"; exit 2 ;;
esac
[ "$(git -C "$src" rev-parse HEAD)" = "$src_commit" ] && [ "$(git -C "$st" rev-parse HEAD)" = "$st_commit" ] ||
    { echo 'build/davcast-src is not at the pinned commits (fetch)' >&2; exit 1; }
area=$repo/build/m8/$name tree=$area/tree stage=$area/stage
rm -rf "$stage" "$tree"; mkdir -p "$stage/b" "$area/logs"
cp -r --reflink=auto "$src" "$stage/src"
cp -r --reflink=auto "$st" "$stage/src/core/deps/soundtouch"
if [ "$mode" = build ]; then
    [ -s "$patches/pgo.tar.gz" ] || { echo "no $patches/pgo.tar.gz (generate, run, profile)" >&2; exit 1; }
    tar -C "$stage/b" -xzf "$patches/pgo.tar.gz"
fi
code='set -eu
sdk=/work/graphics-config/output/host
export PATH=$sdk/bin:$PATH CCACHE_DISABLE=1
cd /stage/src
for p in /patches/*.patch; do patch -s -Np1 < "$p"; done
F="-Ofast -march=armv8-a+crc -mtune=cortex-a35 -ftree-vectorize -funsafe-math-optimizations -DNDEBUG -ffile-prefix-map=/stage=."
L=
case $MODE in
generate) F="$F -fprofile-generate -fprofile-update=prefer-atomic -DDAVCAST_PGO_GEN"; L=-fprofile-generate ;;
build) F="$F -fprofile-use -fprofile-partial-training -fprofile-correction -Wno-missing-profile -Wno-error=coverage-mismatch" ;;
esac
mkdir -p /stage/b && cd /stage/b
cmake ../src -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_FLAGS_RELEASE="" -DCMAKE_CXX_FLAGS_RELEASE="" -DCMAKE_C_FLAGS="$F" -DCMAKE_CXX_FLAGS="$F -Wno-error=array-bounds" \
    -DCMAKE_EXE_LINKER_FLAGS="$L" -DWITH_SYSTEM_ZLIB=ON -DUSE_HOST_SDL=ON -DUSE_ALSA=ON -DUSE_PULSEAUDIO=OFF -DUSE_LIBAO=OFF \
    -DUSE_BREAKPAD=OFF -DUSE_OPENMP=ON -DUSE_VULKAN=ON -DUSE_GLES=ON
make -j"$JOBS" flycast
aarch64-buildroot-linux-gnu-strip flycast'
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec -e MODE="$mode" -e JOBS="${JOBS:-14}" -v "$work:/work:ro,z" \
    -v "$stage:/stage:rw,z" -v "$patches:/patches:ro,z" "$(cat "$work/rootfs-container.iid")" sh -c "$code" \
    > "$area/logs/build.log" 2>&1 || { tail -25 "$area/logs/build.log"; echo "build failed (log $area/logs/build.log)" >&2; exit 1; }
mkdir -p "$tree/$dest"
cp "$stage/b/flycast" "$tree/$dest/davcast"
cp "$src/LICENSE" "$tree/$dest/"
rm -rf "$stage"
(cd "$tree/$dest" && find . -type f | sort | xargs -d '\n' sha256sum > "$area/SHA256SUMS")
ls -l "$tree/$dest"
