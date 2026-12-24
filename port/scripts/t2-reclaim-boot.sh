#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2 (v1.3.2.1): S89muos-data's own mount step (check, mount, give back the
# lost space) on a simulated exFAT card that lost 64 MiB, twice: the space is
# back after the first start and the second one changes nothing. The new S89
# and muos-reclaim-space are taken from the repo (files in /run/muos/t2).
set -euo pipefail
cd "$(dirname "$0")/../.."
r=port/device/rk-r35s-p0/rootfs
for f in etc/init.d/S89muos-data usr/libexec/muos-reclaim-space; do
    port/scripts/device.sh push "$r/$f" /run/muos/t2 > /dev/null
done
port/scripts/device.sh run 'sh -s' <<'D' | tee /dev/stderr | grep -q '^END fail=0'
w=/userdata/MUOS/t2/reclaim m=/run/muos/rc-card r=/run/muos/rc-root d=/run/muos/t2 fail=0
trap 'umount $r $m 2>/dev/null; [ -z "$l" ] || losetup -d $l; rm -rf $w; echo "END fail=$fail"' EXIT
ok() { if [ "$2" "$3" "$4" ]; then echo "ok   $1 ($2 $3 $4)"; else echo "FAIL $1 ($2 $3 $4)"; fail=1; fi; }
used() { df -m $m | awk 'NR==2{print $3}'; }
rm -rf $w; mkdir -p $w $m $r; modprobe -q exfat; truncate -s 400M $w/card; mkfs.exfat -c 32K $w/card > /dev/null
l=$(losetup -f); losetup $l $w/card; mount -t exfat $l $m; mkdir -p $m/MUOS/port $m/MUOS/trial $m/MUOS/log
base=$(used); f=$m/MUOS/trial/rootfs.img; dd if=/dev/zero of=$f bs=1M count=64 2>/dev/null; mke2fs -q -F -t ext4 $f
mount -o loop,ro $f $r; rm -f $f; sync; dd if=$l of=$w/head bs=1M count=32 2>/dev/null; umount $r; umount $m
dd if=$w/head of=$l bs=1M conv=notrunc 2>/dev/null; sync
# the functions of S89 only, with the card and the tool of this test
sed -n '1,/^case "\${1:-}" in/p' $d/S89muos-data | sed '$d' |
    sed -e "s#^data=.*#data=$m#" -e "s#/usr/libexec/muos-reclaim-space#$d/muos-reclaim-space#g" > $d/fn.sh
printf 'part() { echo %s; }\nmount_p3; echo "mount_p3 rc=$? took=$took"; printf "%%s\\n" "$fsck" | head -1\n' "$l" >> $d/fn.sh
for n in 1 2; do
    /usr/libexec/muos-run-bounded 120 sh $d/fn.sh
    ok "start $n: mounted rw" "$(awk -v m=$m '$2 == m {print $3, substr($4, 1, 2)}' /proc/mounts)" = "exfat rw"
    ok "start $n: space" $(used) -le $((base + 1))
    ok "start $n: log lines" $(wc -l < $m/MUOS/log/space-reclaimed.log) -eq 1
    ok "start $n: marker" "$(ls $m/MUOS/port)" = space-reclaimed
    ok "start $n: options" "$(grep -c " $m .*nosuid,nodev,noatime.*errors=remount-ro" /proc/mounts)" = 1
    umount $m
done
D
