#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# muOS R35S port (M20, decision 62): script/system/swap.sh after MustardOS
# internal (550cc58f): Advanced Settings -> Swapfile / Zramfile (MB, 0 = off).
# Port differences: the root is read-only, so the swap file lives on the
# games card (MUOS/port/swapfile); ext4 swaps on it directly, exFAT/FAT32
# (no swapfile support in the 4.4 kernel) through a loop device. zram uses
# lzo (the 4.4 zram has lzo and deflate), set through sysfs. Same
# priorities as upstream (zram -1, file -2). Run at boot and after a save (tweak.sh).
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
cfg=/opt/muos/config/settings/advanced
num() { v=$(head -n1 "$cfg/$1" 2>/dev/null); case $v in ''|*[!0-9]*) echo 0 ;; *) echo "$v" ;; esac; }
say() { echo "swap: $*"; }
zram=/dev/zram0 file=/userdata/MUOS/port/swapfile
zsize=$(num zramfile) fsize=$(num swapfile)

active() { grep -q "^$1 " /proc/swaps; }
# zram
if [ "$zsize" -eq 0 ]; then
    active $zram && swapoff $zram && say "zram off"
    [ -e /sys/block/zram0/reset ] && echo 1 > /sys/block/zram0/reset 2>/dev/null
else
    # sysfs, not zramctl: util-linux 2.40's `zramctl --reset` hot-removes
    # the device; zram0 is added back if something removed it
    z=/sys/block/zram0 want=$((zsize * 1024 * 1024))
    [ -d $z ] || cat /sys/class/zram-control/hot_add > /dev/null 2>&1
    have=$(cat $z/disksize 2>/dev/null || echo 0)
    if [ "$have" != "$want" ]; then
        active $zram && swapoff $zram
        echo 1 > $z/reset 2>/dev/null
        { echo lzo > $z/comp_algorithm && echo "$want" > $z/disksize; } 2>/dev/null || say "zram ${zsize}M failed"
    fi
    n=0; while [ ! -b $zram ] && [ $n -lt 20 ]; do sleep 0.1; n=$((n + 1)); done
    if ! active $zram; then
        mkswap $zram > /dev/null && swapon --priority -1 $zram && say "zram ${zsize}M on"
    fi
fi
# swap file on p3 (directly on ext4, else through a loop device)
loop_of() { losetup -a 2>/dev/null | awk -v f="$file" 'index($0, f) {sub(":.*", ""); print; exit}'; } # busybox losetup
off_file() {
    l=$(loop_of)
    if [ -n "$l" ]; then active "$l" && swapoff "$l"; losetup -d "$l"; fi
    active "$file" && swapoff "$file"
    :
}
if [ "$fsize" -eq 0 ]; then
    off_file
    [ -e "$file" ] && rm -f "$file" && say "swap file removed"
    exit 0
fi
if [ ! -e "$file" ] || [ "$(stat -c %s "$file")" != $((fsize * 1024 * 1024)) ]; then
    off_file
    rm -f "$file"
    mkdir -p "${file%/*}"
    dd if=/dev/zero of="$file" bs=1M count="$fsize" 2>/dev/null || { say "no space for ${fsize}M"; rm -f "$file"; exit 1; }
    chmod 0600 "$file" 2>/dev/null
    new=1
fi
fs=$(awk '$2 == "/userdata" {print $3; exit}' /proc/mounts)
if [ "$fs" = ext4 ]; then
    dev=$file
else
    dev=$(loop_of)
    if [ -z "$dev" ]; then
        dev=$(losetup -f) && losetup "$dev" "$file" || { say "no loop device"; exit 1; }
    fi
fi
active "$dev" && exit 0
{ [ "${new:-0}" = 1 ] || ! swapon --priority -2 "$dev" 2>/dev/null; } && { mkswap "$dev" > /dev/null; swapon --priority -2 "$dev"; }
active "$dev" && say "swap file ${fsize}M on ($fs)"
:
