#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2 (v1.3.2.1): the space updates lost on exFAT/FAT32 cards comes back.
# On the device, for each filesystem: a loop card under
# /userdata/MUOS/t2/reclaim, a system image on it (exFAT 64 MiB; FAT32 the
# real 1 GiB, as the tool looks at the size), deleted while it is mounted,
# then the card's first 32 MiB (FAT, bitmap, root folder) put back to that
# moment after the unmount: what a restart leaves. The boot's check and
# muos-reclaim-space run on it. p3 itself is only used as storage.
#   t2-reclaim-space.sh [exfat] [vfat]      needs ~1.5 GiB free on p3
# Runs detached on the device (vfat writes 1 GiB); this waits for its log.
set -euo pipefail
cd "$(dirname "$0")/../.."
[ $# -gt 0 ] || set -- exfat vfat
port/scripts/device.sh push port/device/rk-r35s-p0/rootfs/usr/libexec/muos-reclaim-space /run/muos/ > /dev/null
port/scripts/device.sh run "cat > /run/muos/t2-reclaim.sh; rm -f /run/muos/t2-reclaim.log; setsid sh /run/muos/t2-reclaim.sh $* > /run/muos/t2-reclaim.log 2>&1 < /dev/null &" <<'D'
w=/userdata/MUOS/t2/reclaim m=/run/muos/rc-card r=/run/muos/rc-root tool=/run/muos/muos-reclaim-space fail=0
clean() { umount $r 2>/dev/null; umount $m 2>/dev/null; rm -rf $w; }
trap 'clean; echo "END fail=$fail"' EXIT; clean; mkdir -p $w $m $r; modprobe -q exfat; modprobe -q vfat
used() { df -m $m | awk 'NR==2{print $3}'; }
ok() { if [ "$2" "$3" "$4" ]; then echo "ok   $1 ($2 $3 $4)"; else echo "FAIL $1 ($2 $3 $4)"; fail=1; fi; }
for t in "$@"; do
    echo "== $t"
    case $t in
        exfat) mb=64; truncate -s 400M $w/card; mkfs.exfat -c 32K $w/card >/dev/null; chk="fsck.exfat -p" ;;
        vfat) mb=1024; truncate -s 1600M $w/card; mkfs.vfat -F 32 $w/card >/dev/null; chk="fsck.fat -a -w" ;;
    esac
    mount -t $t -o loop $w/card $m
    mkdir -p $m/MUOS/port $m/MUOS/log $m/MUOS/trial $m/ROMS; head -c 20000000 /dev/urandom > $m/ROMS/game.bin; g=$(sha256sum < $m/ROMS/game.bin)
    base=$(used)
    dd if=/dev/zero of=$m/MUOS/trial/rootfs.img bs=1M count=$mb 2>/dev/null; mke2fs -q -F -t ext4 $m/MUOS/trial/rootfs.img
    mount -o loop,ro $m/MUOS/trial/rootfs.img $r
    rm -f $m/MUOS/trial/rootfs.img; sync; dd if=$w/card of=$w/head bs=1M count=32 2>/dev/null
    umount $r; umount $m; dd if=$w/head of=$w/card bs=1M conv=notrunc 2>/dev/null; sync
    out=$($chk $w/card 2>&1); l=$(losetup -f); losetup $l $w/card; mount -t $t $l $m
    ok "the loss shows after the boot check" $(used) -ge $((base + mb - 2))
    sh $tool $l $t $m rw,noatime "$out"; ok "tool rc" $? -eq 0
    ok "space back" $(used) -le $((base + 2))
    ok "the game is intact" "$(sha256sum < $m/ROMS/game.bin)" = "$g"
    ls $m; cat $m/MUOS/log/space-reclaimed.log
    sh $tool $l $t $m rw,noatime "$out"; ok "second run: one log line" $(wc -l < $m/MUOS/log/space-reclaimed.log) -eq 1
    umount $m; case $t in exfat) fsck.exfat -n $l ;; vfat) fsck.fat -n $l ;; esac > /run/muos/rc.out 2>&1; ok "clean afterwards" $? -eq 0
    losetup -d $l; rm -f $w/card
done
D
for _ in $(seq 60); do
    port/scripts/device.sh run 'grep -q ^END /run/muos/t2-reclaim.log' && break
    sleep 4
done
port/scripts/device.sh run 'cat /run/muos/t2-reclaim.log' | tee /dev/stderr | grep -q '^END fail=0'
