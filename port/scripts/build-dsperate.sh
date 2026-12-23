#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# P3 (decision 95): DSperate, an open Nintendo DS/DSi emulator with a
# DraStic-style JIT (github.com/beebono/DSperate, GPL-3.0). Left out: its
# built-in analog controls database, which has no licence (its README); a
# usrcheat-analog.dat beside the settings still works. PGO: the committed
# profiles are for other GCC versions; ours is recorded on the R35S
# (port/patches/dsperate/pgo.tar.gz).
#   build-dsperate.sh fetch     network: the pinned clone in build/dsperate-src
#   build-dsperate.sh build     offline, with the profile -> build/m8/dsperate/
#                               tree/opt/muos/share/emulator/dsperate
#   build-dsperate.sh plain     the same without a profile -> build/m8/dsperate-plain
#   build-dsperate.sh generate  instrumented: writes *.gcda below
#                               $GCOV_PREFIX at exit -> build/m8/dsperate-generate
#   build-dsperate.sh profile DIR   pack the .gcda files found in DIR
set -euo pipefail
export LC_ALL=C
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
src=$repo/build/dsperate-src/src version=v4.6.0 src_commit=6e87946d10732cd6d56b6399bdf4d53029086b42
vkh=$repo/build/davcast-src/src/core/deps/Vulkan-Headers/include # build-davcast.sh fetch
patches=$repo/port/patches/dsperate work=$repo/build/phase4 dest=opt/muos/share/emulator/dsperate
mode=${1:-}
case "$mode" in
fetch)
    [ -d "$src/.git" ] || git clone -q --depth 1 -b "$version" https://github.com/beebono/DSperate "$src"
    [ "$(git -C "$src" rev-parse HEAD)" = "$src_commit" ] || { echo "$version is not $src_commit" >&2; exit 1; }
    echo fetched; exit ;;
profile)
    d=${2:?DIR}; first=$(find "$d" -name '*.gcda' -print -quit)
    [ -n "$first" ] || { echo "no .gcda below $d" >&2; exit 1; }
    find "$(dirname "$first")" -maxdepth 1 -name '*.gcda' | wc -l
    mkdir -p "$patches"
    (cd "$(dirname "$first")" && find . -maxdepth 1 -name '*.gcda' -print0 | sort -z |
        tar --null -T - --owner=0 --group=0 --numeric-owner --mtime=@0 -c) | gzip -9n > "$patches/pgo.tar.gz"
    ls -l "$patches/pgo.tar.gz"; exit ;;
build) name=dsperate ;;
plain | generate) name=dsperate-$mode ;;
*) sed -n '4,18p' "$0"; exit 2 ;;
esac
[ "$(git -C "$src" rev-parse HEAD)" = "$src_commit" ] || { echo 'build/dsperate-src is not at the pinned commit (fetch)' >&2; exit 1; }
[ -f "$vkh/vulkan/vulkan.h" ] || { echo "no $vkh (build-davcast.sh fetch)" >&2; exit 1; }
area=$repo/build/m8/$name tree=$area/tree stage=$area/stage
rm -rf "$stage" "$tree"; mkdir -p "$stage/b" "$stage/pgo" "$area/logs"
cp -r --reflink=auto "$src" "$stage/src"
rm -rf "$stage/src/.git"
cp -r --reflink=auto "$vkh" "$stage/vulkan"
: > "$stage/src/src/core/cheat/analog_db/usrcheat-analog.dat"
if [ -d "$patches" ]; then find "$patches" -name '*.patch' -exec cp {} "$stage/" \;; fi
if [ "$mode" = build ]; then
    [ -s "$patches/pgo.tar.gz" ] || { echo "no $patches/pgo.tar.gz (generate, run, profile)" >&2; exit 1; }
    tar -C "$stage/pgo" -xzf "$patches/pgo.tar.gz"
fi
code='set -eu
sdk=/work/graphics-config/output/host
export PATH=$sdk/bin:$PATH CCACHE_DISABLE=1
S=$sdk/aarch64-buildroot-linux-gnu/sysroot
export PKG_CONFIG=$sdk/bin/pkg-config PKG_CONFIG_SYSROOT_DIR=$S PKG_CONFIG_LIBDIR=$S/usr/lib/pkgconfig:$S/usr/share/pkgconfig
cd /stage/src
for p in /stage/*.patch; do [ ! -f "$p" ] || patch -s -Np1 < "$p"; done
P="-ffile-prefix-map=/stage=."
case $MODE in
generate) P="$P -fprofile-generate=/pgo -fprofile-prefix-path=/stage/b -fprofile-update=prefer-atomic" ;;
build) P="$P -fprofile-use=/stage/pgo -fprofile-prefix-path=/stage/b -fprofile-correction -Wno-missing-profile -Wno-coverage-mismatch" ;;
esac
cmake -S . -B /stage/b -G Ninja -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_FLAGS_RELEASE="-O3 -DNDEBUG" -DCMAKE_CXX_FLAGS_RELEASE="-O3 -DNDEBUG" -DCMAKE_C_FLAGS="$P" -DCMAKE_CXX_FLAGS="$P" \
    -DDSPERATE_TUNE="-march=armv8-a+crc -mtune=cortex-a35" -DDSPERATE_VERSION=$VERSION -DDSPERATE_VULKAN_INCLUDE=/stage/vulkan \
    -DDSPERATE_TESTS=OFF -DDSPERATE_HEADLESS=OFF -DDSPERATE_WAYLAND=OFF -DDSPERATE_PGO=OFF
ninja -C /stage/b -j"$JOBS" dsperate
aarch64-buildroot-linux-gnu-strip /stage/b/src/frontend/sdl/dsperate'
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec -e MODE="$mode" -e VERSION="${version#v}" -e JOBS="${JOBS:-14}" \
    -v "$work:/work:ro,z" -v "$stage:/stage:rw,z" "$(cat "$work/rootfs-container.iid")" sh -c "$code" \
    > "$area/logs/build.log" 2>&1 || { tail -25 "$area/logs/build.log"; echo "build failed (log $area/logs/build.log)" >&2; exit 1; }
mkdir -p "$tree/$dest"
cp "$stage/b/src/frontend/sdl/dsperate" "$tree/$dest/"
cp "$src/LICENSE" "$tree/$dest/"
cp "$src/src/core/bios/LICENSE.freebios" "$tree/$dest/"
rm -rf "$stage"
(cd "$tree/$dest" && find . -type f | sort | xargs -d '\n' sha256sum > "$area/SHA256SUMS")
ls -l "$tree/$dest"
