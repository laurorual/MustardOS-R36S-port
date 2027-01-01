#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Decision 109: Mupen64Plus-pirry (N64 libretro core for the RK3326, GLideN64
# on Vulkan), the author's own release, unmodified: the core, its per-game
# values and its shader lists. Its source (since
# 1.5.2) goes into the source bundle; the author's build stays: it has his
# gameplay profile (PGO), which is not published.
#   fetch-mupen64plus-pirry.sh   download, check, stage in build/n64-pirry-pin/stage
#                                (opt/muos/share/core + share/emulator/mupen64plus-pirry)
#                                and pin both in firmware-inputs.json
# Its .info (ours: warm-up frames, no netplay) is in the port's rootfs.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
ver=1.5.2
url=https://github.com/pirrypirrypirry/Mupen64Plus-pirry-release/releases/download/v$ver/Mupen64Plus-pirry-$ver.zip
sum=1ea84585f969a7201be1ff5d05602ad4c17f82c3fe03612737ad0bc0831e102a
core_sum=d82cb873d90f097da8f241ded4e601e0113b6f78f8dbb66d20caf103350a3985
w=$repo/build/n64-pirry-pin zip=$w/Mupen64Plus-pirry-$ver.zip st=$w/stage/opt/muos/share
mkdir -p "$w"
echo "$sum  $zip" | sha256sum -c --quiet 2>/dev/null || curl -fL --retry 3 -o "$zip" "$url"
echo "$sum  $zip" | sha256sum -c --quiet
rm -rf "$w/x" "$w/stage"; mkdir -p "$w/x" "$st/core" "$st/emulator/mupen64plus-pirry/shaders"
unzip -q "$zip" -d "$w/x"
tgz=$(find "$w/x" -name "mupen64plus-pirry-$ver.tgz")
tar xzf "$tgz" -C "$w/x"
p=$(dirname "$(find "$w/x" -name MD5SUMS)")
(cd "$p" && md5sum -c --quiet MD5SUMS)
echo "$core_sum  $p/cores/mupen64plus_pirry_libretro.so" | sha256sum -c --quiet
install -m 755 "$p/cores/mupen64plus_pirry_libretro.so" "$st/core/"
e=$st/emulator/mupen64plus-pirry
install -m 644 "$p/config/Mupen64Plus-pirry/mupen64plus-pirry.ini" "$p/README.txt" "$e/"
install -m 644 "$p"/shaders/*.pipes "$e/shaders/"
echo "$ver" > "$e/VERSION"
rm -rf "$w/x"
m=$repo/port/packaging/firmware-inputs.json
python3 "$repo/port/scripts/firmware-inputs.py" pin-file "$m" /opt/muos/share/core/mupen64plus_pirry_libretro.so "$st/core/mupen64plus_pirry_libretro.so"
python3 "$repo/port/scripts/firmware-inputs.py" pin-tree "$m" "$w/stage" opt/muos/share/emulator/mupen64plus-pirry
echo "staged $ver: $(find "$e/shaders" -type f | wc -l) shader lists"
