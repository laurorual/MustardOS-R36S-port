#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # device-side commands in single quotes
# Issue #17: a newer memory set-up program (DDR blob) in the idbloader
# (sector 64), next to the same miniloader. A bootloader write: `install`
# and `restore` only with the user there. The bench card only.
#   t2-ddr.sh build            build/m23-ddr/idb-{1.10,2.12}.img; refuses to
#                              go on if the 1.10 one isn't the shipped file
#   t2-ddr.sh status           which loader the card has, memory size
#   t2-ddr.sh install 2.12     write it (the card must hold the shipped 1.10),
#   t2-ddr.sh restore          the shipped 1.10 back; both read back. No restart.
#   t2-ddr.sh check [SECONDS]  size registers, memory test while the memory
#                              clock steps through its frequencies (default 40 s)
# If the console doesn't start after `install`: card in the PC, then
#   sudo dd if=build/m23-ddr/idb-1.10.img of=/dev/sdX bs=512 seek=64 conv=fsync
# (sdX = the card itself, not a partition); no full reflash.
set -euo pipefail
cd "$(dirname "$0")/../.."
dev=port/scripts/device.sh o=build/m23-ddr
sum110=8c892b47588e3fbc3ca9670db5c0cf744bdee059179f1c45843c19140c8a610f
sum212=7eb1ae8fafd37c29545a4be75f2e67ff84e110837751822a67439d9cfb3adaeb
size=145156
card() { "$dev" run 'sync; echo 3 > /proc/sys/vm/drop_caches; dd if=$(/usr/libexec/muos-boot-disk) bs=512 skip=64 count=284 2>/dev/null | head -c '$size' | sha256sum | cut -d" " -f1' < /dev/null; }
name() { case $1 in "$sum110") echo "DDR v1.10 (shipped)" ;; "$sum212") echo "DDR v2.12 (test)" ;; *) echo "unknown $1" ;; esac; }
write() { # IMG SHA
    [ "$(sha256sum < "$1" | cut -d' ' -f1)" = "$2" ] || { echo "$1 is not the pinned file" >&2; exit 1; }
    "$dev" run 'cat > /run/idb.img && [ "$(sha256sum < /run/idb.img | cut -d" " -f1)" = '"$2"' ] && [ -e /etc/muos-developer ] &&
        dd if=/run/idb.img of=$(/usr/libexec/muos-boot-disk) bs=512 seek=64 conv=fsync,notrunc 2>/dev/null && sync && echo written; rm -f /run/idb.img' < "$1"
    [ "$(card)" = "$2" ] || { echo "READ-BACK FAILED: do not restart; run it again" >&2; exit 1; }
    echo "card: $(name "$2"), read back"
}
case "${1:-}" in
build)
    pkg=build/phase4/uboot-sd/probe.3utahq01 rk=build/m4d/rkbin
    f=rk3326_ddr_333MHz_v2.12.bin rev=71892e8f8b # rkbin (LICENSE next to it)
    mkdir -p "$o" "$rk"
    [ -f "$rk/$f" ] || curl -fsSL -o "$rk/$f" "https://raw.githubusercontent.com/rockchip-linux/rkbin/$rev/bin/rk33/$f"
    cp "$pkg"/package.ou1j44x6/payloads/rk3326_{miniloader_v1.12,ddr_333MHz_v1.10}.bin "$rk/$f" "$pkg/output/tools/mkimage" "$o/"
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges --userns=keep-id --tmpfs /tmp \
        -v "$PWD/$o:/w:rw,z" -w /w sha256:3cd1cfa51f9ac90aa5ce793a2274d982b62c240c2897808e582e11fcc7737f49 sh -c '
        for v in 1.10 2.12; do ./mkimage -n px30 -T rksd -d rk3326_ddr_333MHz_v$v.bin idb-$v.img > /dev/null && cat rk3326_miniloader_v1.12.bin >> idb-$v.img; done'
    printf '%s  %s\n' $sum110 "$o/idb-1.10.img" $sum212 "$o/idb-2.12.img" | sha256sum -c ;;
status)
    name "$(card)"
    "$dev" run 'for a in 0xff010208 0xff01020c; do echo "$a $(devmem $a)"; done; grep MemTotal /proc/meminfo; uname -r; hexdump -C /proc/device-tree/memory*/reg | head -4' ;;
install)
    [ "${2:-}" = 2.12 ] || { echo "install 2.12" >&2; exit 2; }
    [ "$(card)" = $sum110 ] || { echo "the card doesn't hold the shipped loader: $(name "$(card)")" >&2; exit 1; }
    write "$o/idb-2.12.img" $sum212 ;;
restore) write "$o/idb-1.10.img" $sum110 ;;
check)
    s=${2:-40}; gcc=$(ls build/phase4/rootfs-output/host/bin/aarch64-*-gcc | head -1)
    "$gcc" -O2 -Wall -static -pthread -o "$o/t2-memtest" port/scripts/t2-memtest.c
    "$dev" push "$o/t2-memtest" /run > /dev/null
    "$0" status
    "$dev" run 'd=/sys/class/devfreq/dmc; g=$(cat $d/governor); b=$(dmesg | wc -l)
        f=$(awk "/MemAvailable/ { print int(\$2 / 1024) - 120 }" /proc/meminfo)
        echo userspace > $d/governor 2>/dev/null || echo "no userspace governor"
        /run/t2-memtest $f '"$s"' & p=$!; seen=
        while kill -0 $p 2>/dev/null; do for h in $(cat $d/available_frequencies); do
            echo $h > $d/userspace/set_freq 2>/dev/null; sleep 0.7; c=$(cat $d/cur_freq); case "$seen" in *$c*) ;; *) seen="$seen $c" ;; esac; done; done
        wait $p; r=$?; echo $g > $d/governor; echo "clocks seen:$seen; governor $(cat $d/governor)"
        dmesg | tail -n +$((b+1)) | grep -iE "error|fail|oops|panic" | head -5; exit $r' < /dev/null ;;
*) sed -n '7,16p' "$0"; exit 2 ;;
esac
