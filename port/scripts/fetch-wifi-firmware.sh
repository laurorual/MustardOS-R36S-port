#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M10: the pinned linux-firmware files for the mainline USB Wi-Fi drivers
# (port/packaging/wifi-firmware.txt).
#   fetch-wifi-firmware.sh            download the missing files into
#                                     build/upstream/linux-firmware-TAG
#   fetch-wifi-firmware.sh verify     check every file against its sha256
#   fetch-wifi-firmware.sh stage DIR  verify, then install the firmware to
#                                     DIR/lib/firmware (+ links) and the
#                                     licences to DIR/usr/share/licenses/linux-firmware
#                                     (used by build-image.sh stage_overlay)
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
list=$repo/port/packaging/wifi-firmware.txt
tag=$(awk '$1 == "tag" {print $2}' "$list")
src=$repo/build/upstream/linux-firmware-$tag
url=https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain
# PATH@TAG: that file from another linux-firmware tag (M20: the RTL8821C
# Bluetooth firmware the 4.4 btrtl can load); stored and installed as PATH
entries() { awk '$1 ~ /^[0-9a-f]{64}$/' "$list"; }
ptag() { case $1 in *@*) echo "${1#*@}" ;; *) echo "$tag" ;; esac; }
verify() {
    local want path link bad=0
    while read -r want path link; do
        path=${path%@*}
        [ "$(sha256sum "$src/$path" 2>/dev/null | cut -d' ' -f1)" = "$want" ] ||
            { echo "wifi firmware: $path missing or does not match" >&2; bad=1; }
    done < <(entries)
    return "$bad"
}
case "${1:-fetch}" in
fetch)
    while read -r want path link; do
        t=$(ptag "$path") path=${path%@*}
        [ "$(sha256sum "$src/$path" 2>/dev/null | cut -d' ' -f1)" != "$want" ] || continue
        mkdir -p "$(dirname "$src/$path")"
        curl -fsS -o "$src/$path.tmp" "$url/$path?h=$t"
        mv "$src/$path.tmp" "$src/$path"
    done < <(entries)
    # M21: the source of the GPL-2.0 parts of the open ath9k_htc firmware
    fw=$repo/build/m21/open-ath9k-htc-firmware fwpin=146bff1075a9f62c5d64c984bf6db502f8cd2671 # tag 1.4.0
    if [ "$(git -C "$fw" rev-parse HEAD 2>/dev/null)" != "$fwpin" ]; then
        rm -rf "$fw"; git init -q "$fw"
        git -C "$fw" fetch -q --depth 1 https://github.com/qca/open-ath9k-htc-firmware.git "$fwpin"
        git -C "$fw" checkout -q FETCH_HEAD
    fi
    verify && echo "wifi firmware $tag: $(entries | wc -l) files ok" ;;
verify) verify && echo "wifi firmware $tag: ok" ;;
stage)
    dir=${2:?stage DIR}
    verify
    while read -r want path link; do
        path=${path%@*}
        case "$path" in
            LICENSES/*) install -D -m 0644 "$src/$path" "$dir/usr/share/licenses/linux-firmware/${path#LICENSES/}" ;;
            *) install -D -m 0644 "$src/$path" "$dir/lib/firmware/$path"
               [ -z "$link" ] || ln -sfn "$path" "$dir/lib/firmware/$link" ;;
        esac
    done < <(entries)
    printf 'linux-firmware %s (%s), unmodified: %s\n' "$tag" \
        "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git" \
        "the licence of each file is in WHENCE there and in this folder" \
        > "$dir/usr/share/licenses/linux-firmware/README" ;;
*) echo 'Usage: fetch-wifi-firmware.sh [fetch|verify|stage DIR]' >&2; exit 2 ;;
esac
