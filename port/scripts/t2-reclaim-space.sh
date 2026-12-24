#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2 (v1.3.2.1): the space updates lost on exFAT/FAT32 cards comes back.
# On the device, for each filesystem: a 1.6 GiB loop card under
# /userdata/MUOS/t2/reclaim, a 1 GiB system image on it, deleted while it is
# mounted, then the card detached the way a restart leaves it (a copy of the
# card file taken while the image is still open). The boot's check and
# muos-reclaim-space run on the copy. p3 itself is only used as storage.
#   t2-reclaim-space.sh [exfat] [vfat]      needs ~3.5 GiB free on p3
set -euo pipefail
cd "$(dirname "$0")/../.."
[ $# -gt 0 ] || set -- exfat vfat
port/scripts/device.sh push port/device/rk-r35s-p0/rootfs/usr/libexec/muos-reclaim-space /run/muos/ > /dev/null
port/scripts/device.sh run "sh -s $*" <<'D'
w=/userdata/MUOS/t2/reclaim; m=/run/muos/rc-card r=/run/muos/rc-root tool=/run/muos/muos-reclaim-space; fail=0
clean() { umount $r 2>/dev/null; umount $m 2>/dev/null; rm -rf $w; }
trap clean EXIT; clean; mkdir -p $w $m $r; modprobe -q exfat; modprobe -q vfat
used() { df -m $m | awk 'NR==2{print $3}'; }
ok() { if [ "$2" "$3" "$4" ]; then echo "ok   $1 ($2 $3 $4)"; else echo "FAIL $1 ($2 $3 $4)"; fail=1; fi; }
for t in "$@"; do
    echo "== $t"
    truncate -s 1600M $w/card
    case $t in exfat) mkfs.exfat -c 32K $w/card >/dev/null; chk="fsck.exfat -p" ;; vfat) mkfs.vfat -F 32 $w/card >/dev/null; chk="fsck.fat -a -w" ;; esac
    mount -t $t -o loop $w/card $m
    mkdir -p $m/MUOS/port $m/MUOS/log $m/MUOS/trial $m/ROMS; head -c 20000000 /dev/urandom > $m/ROMS/game.bin; g=$(sha256sum < $m/ROMS/game.bin)
    base=$(used)
    truncate -s 1024M $m/MUOS/trial/rootfs.img 2>/dev/null; mke2fs -q -F -t ext4 $m/MUOS/trial/rootfs.img
    dd if=/dev/zero of=$m/MUOS/trial/rootfs.img bs=1M seek=1023 count=1 conv=notrunc 2>/dev/null
    mount -o loop,ro $m/MUOS/trial/rootfs.img $r
    rm -f $m/MUOS/trial/rootfs.img; sync; cp $w/card $w/card2; umount $r; umount $m; rm -f $w/card
    out=$($chk $w/card2 2>&1); l=$(losetup -f); losetup $l $w/card2; mount -t $t $l $m
    ok "the leak shows after the boot check" $(used) -gt $((base + 1000))
    cp $tool $w/tool; /bin/sh $w/tool $l $t $m rw,noatime "$out"; ok "tool rc" $? -eq 0
    ok "space back" $(used) -le $((base + 2))
    ok "the game is intact" "$(sha256sum < $m/ROMS/game.bin)" = "$g"
    ls $m; cat $m/MUOS/log/space-reclaimed.log
    /bin/sh $w/tool $l $t $m rw,noatime "$out"; ok "second run: one log line" $(wc -l < $m/MUOS/log/space-reclaimed.log) -eq 1
    umount $m; $([ $t = exfat ] && echo fsck.exfat -n || echo fsck.fat -n) $l > /run/muos/rc.out 2>&1; ok "clean afterwards" $? -eq 0
    losetup -d $l; rm -f $w/card2 $w/tool
done
exit $fail
D
