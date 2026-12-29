#!/bin/sh
# SPDX-License-Identifier: MIT
# Issue #17 test: Rockchip's newer memory set-up program (DDR v2.12) in the
# start-up area of THIS card, in place of v1.10. For a spare card only: if
# the board doesn't start with it, the card has to be written again.
# First start: checks and writes it, reads it back, restarts. Next start:
# writes the memory size and a memory check to MUOS/log/issue17-ddr.log.
src=$(dirname "$0")/issue17-ddr log=/userdata/MUOS/log/issue17-ddr.log
old=8c892b47588e3fbc3ca9670db5c0cf744bdee059179f1c45843c19140c8a610f
new=7eb1ae8fafd37c29545a4be75f2e67ff84e110837751822a67439d9cfb3adaeb
size=145156
say() { echo "$(date '+%F %T') $*" >> "$log"; sync; }
disk=$(/usr/libexec/muos-boot-disk) || exit 0
card() { sync; echo 3 > /proc/sys/vm/drop_caches; dd if="$disk" bs=512 skip=64 count=284 2>/dev/null | head -c $size | sha256sum | cut -d' ' -f1; }
report() {
    say "$1: os_reg2 $(devmem 0xff010208) os_reg3 $(devmem 0xff01020c) $(grep MemTotal /proc/meminfo | tr -s ' ') kernel $(uname -r) $(tr -d '\0' < /proc/device-tree/model)"
}
now=$(card)
case $now in
"$old")
    report 'before, DDR v1.10'
    [ "$(sha256sum < "$src/idb-2.12.img" | cut -d' ' -f1)" = $new ] || { say 'the file in the package is damaged: nothing written'; exit 0; }
    [ ! -e "$src/written" ] || { say 'written once already, but the old one is back: nothing done'; exit 0; }
    : > "$src/written"; sync
    dd if="$src/idb-2.12.img" of="$disk" bs=512 seek=64 conv=fsync,notrunc 2>/dev/null
    if [ "$(card)" = $new ]; then say 'DDR v2.12 written and read back, restarting'; sleep 2; reboot
    else
        say 'the read-back is wrong: writing v1.10 back'
        dd if="$src/idb-1.10.img" of="$disk" bs=512 seek=64 conv=fsync,notrunc 2>/dev/null
        [ "$(card)" = $old ] && say 'v1.10 is back' || say 'v1.10 is NOT back: write the card again before you turn the console off'
    fi ;;
"$new")
    report 'after, DDR v2.12'
    # Fill the free memory with copies of a random file, then compare them
    (
        sleep 20; t=/run/issue17; mb=$(($(awk '/MemAvailable/ { print $2 }' /proc/meminfo) / 1024 - 110))
        mkdir -p $t && mount -t tmpfs -o size=$((mb + 5))m none $t || { say 'no room for the memory check'; exit; }
        dd if=/dev/urandom of=$t/0 bs=1M count=20 2>/dev/null; want=$(sha256sum < $t/0); n=1 bad=0
        while [ $(((n + 1) * 20)) -le "$mb" ]; do cp $t/0 $t/$n || break; n=$((n + 1)); done
        for _ in 1 2 3; do i=0; while [ $i -lt $n ]; do [ "$(sha256sum < $t/$i)" = "$want" ] || bad=$((bad + 1)); i=$((i + 1)); done; done
        umount $t; say "memory check: $((n * 20)) MB, 3 times, $bad errors"
    ) & ;;
*) say "this card has another start-up program ($now): nothing done" ;;
esac
