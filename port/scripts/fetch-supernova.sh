#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M25: the MustardOS 2612 sources of the image, as partial, sparse clones in
# build/m25/upstream at the pins of docs/upstream-revisions.txt (muos-2612/*;
# refs/ stays at 2606), the two language packs of
# port/packaging/muos-language.txt and the systems' definitions.
# internal comes without share/emulator's data, other resolutions than
# 640x480 and other devices; roux only gives the cores' definitions.
#   fetch-supernova.sh fetch    clone or move to the pins (network)
#   fetch-supernova.sh verify   everything at its pin and unchanged
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd); cd "$repo"
up=build/m25/upstream langcfg=port/packaging/muos-language.txt
pin() { awk -v n="muos-2612/$1" '$1 == n {print $2}' docs/upstream-revisions.txt; }
sparse() {
    case $1 in
    internal) printf '%s\n' /script/ /config/ /kiosk/ /LICENSE /device/rk-g350-v/ /device/rk-xu-mini-m/ '/share/*' \
        '!/share/emulator/*/' '!/share/soundfont/' '!/share/theme/*/[0-9]*x[0-9]*/' '/share/theme/*/640x480/' \
        /share/emulator/gptokeyb/ /share/emulator/retroarch/info/ '/share/emulator/*/manifest.json' ;;
    roux) printf '%s\n' /packages/recipes/ /packages/patches/ /packages/sets/ /packages/sources.tree /config/ \
        /device/common/settings.json '/device/rk-g350-v/*.json' '/device/rk-g350-v/*.conf' '/device/rk-xu-mini-m/*.json' \
        /device/platform/ /packages/files/portmaster/ /packages/files/libretro/ ;;
    esac
}
packs() { # VERSION FILE URL SHA256 of the two language packs
    awk '$1 ~ /^(2606|2612)$/ {print $1, $3, $4}' "$langcfg"
}
packfile() { case $1 in 2612) echo build/m25/lang/new.muxzip ;; 2606) echo build/upstream/language/lang.muxzip ;; esac; }
sum() { sha256sum "$1" 2>/dev/null | cut -d' ' -f1; }
case "${1:-}" in
fetch)
    for n in frontend internal roux; do
        d=$up/$n p=$(pin "$n")
        [ -d "$d/.git" ] || git clone -q --filter=blob:none --no-checkout "https://github.com/MustardOS/$n" "$d"
        git -C "$d" cat-file -e "$p^{commit}" 2>/dev/null || git -C "$d" fetch -q origin "$p"
        [ "$n" = frontend ] || sparse "$n" | git -C "$d" sparse-checkout set --no-cone --stdin
        git -C "$d" -c advice.detachedHead=false checkout -q "$p"
    done
    packs | while read -r v url want; do
        f=$(packfile "$v"); [ "$(sum "$f")" != "$want" ] || continue
        mkdir -p "${f%/*}"; curl -fsSL -o "$f.tmp" "$url"
        [ "$(sum "$f.tmp")" = "$want" ] || { rm -f "$f.tmp"; echo "language pack $v: wrong sha256" >&2; exit 1; }
        mv "$f.tmp" "$f"
    done
    rm -rf build/m25/core-manifest
    python3 port/scripts/core-manifests.py "$up/roux" "$up/internal" port/device/rk-r35s-p0/rootfs/usr/share/muos-r35s/core-assign.txt \
        "${CORES:-build/m3a/output/target/opt/muos/share/core}" build/m25/core-manifest
    "$0" verify ;;
verify)
    for n in frontend internal roux; do
        [ "$(git -C "$up/$n" rev-parse HEAD)" = "$(pin "$n")" ] || { echo "$up/$n is not at its pin: $0 fetch" >&2; exit 1; }
        [ -z "$(git -C "$up/$n" status --porcelain)" ] || { echo "$up/$n was changed" >&2; exit 1; }
    done
    packs | while read -r v _ want; do [ "$(sum "$(packfile "$v")")" = "$want" ] || { echo "language pack $v: $0 fetch" >&2; exit 1; }; done
    [ -d build/m25/core-manifest ] || { echo "no build/m25/core-manifest: $0 fetch" >&2; exit 1; } ;;
*) sed -n '10,11p' "$0"; exit 2 ;;
esac
