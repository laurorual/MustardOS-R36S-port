#!/bin/sh
# SPDX-License-Identifier: MIT
# Free Update Space, for MustardOS for R36S/R35S (unofficial port) v1.2.0 to
# v1.3.2: gives back the card space that earlier updates lost on exFAT and
# FAT32 cards (1 GB each), so that the next update fits.
#
# Use: copy this file to MUOS/init on the card. On the console: Configuration,
# cursor on General (don't open it), X (Advanced), "I Understand", R1 to the
# System section, User Init Scripts = Enabled, B, Save. Then restart. Once the
# menu is up the screen goes black for up to a minute and the console
# restarts by itself. Don't switch it off meanwhile.
# It runs once (it renames itself to .done) and writes what it did to
# MUOS/log/free-update-space.log. Games, saves and settings stay.
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
data=/userdata me=/userdata/MUOS/init/free-update-space.sh
log=$data/MUOS/log/free-update-space.log tmp=/run/muos/free-update-space
opt=rw,noatime,nosuid,nodev,uid=0,gid=0,fmask=0022,dmask=0022,iocharset=utf8,errors=remount-ro
say() { echo "$(date '+%F %T') $*" >> "$out"; }

# 1: from the card: run a copy from memory, as the card is unmounted below
if [ "${1:-}" != go ]; then
    mkdir -p "$tmp" && cp "$0" "$tmp/run.sh" || exit 1
    cd / && exec sh "$tmp/run.sh" go
fi
out=$tmp/log; : > "$out"
finish() { # NAME_SUFFIX: keep the log, never run again by itself
    mkdir -p "$data/MUOS/log"; cat "$out" >> "$log"; [ ! -f "$me" ] || mv -f "$me" "$me.$1"; sync
}
dev=$(awk -v d="$data" '$2 == d { print $1; exit }' /proc/mounts)
t=$(awk -v d="$data" '$2 == d { print $3; exit }' /proc/mounts)
say "$(sed -n 's/^release=//p' /etc/muos-port-release 2>/dev/null), card $dev $t, free $(df -m "$data" | awk 'NR == 2 { print $4 }') MB"

# 2: an update waiting for its restart or running now: not the time
if [ -f "$data/MUOS/update/pending" ] || [ -e /etc/muos-developer ] ||
    awk '$2 == "/" { print $1 }' /proc/mounts | grep -q '^/dev/loop'; then
    say 'an update is in progress (or a developer image): nothing done'; finish skipped; exit 0
fi
# 3: files that a failed or cut off update left
for f in rootfs.img rootfs.img.tmp p2-previous.img p2-previous.img.tmp p2-previous.img.sha256; do
    [ ! -f "$data/MUOS/trial/$f" ] || { rm -f "$data/MUOS/trial/$f"; say "deleted MUOS/trial/$f"; }
done
# 4: FAT32: the start's own check already made the lost space files; only
# those of exactly 1 GiB that hold a system image (ext4) are deleted
if [ "$t" = vfat ]; then
    for f in "$data"/FSCK[0-9][0-9][0-9][0-9].REC; do
        [ -f "$f" ] && [ "$(stat -c %s "$f")" = 1073741824 ] || continue
        [ "$(dd if="$f" bs=1 skip=1080 count=2 2>/dev/null | od -An -tx1 | tr -d ' \n')" = 53ef ] || continue
        rm -f "$f"; say "deleted ${f##*/} (1024 MB)"
    done
fi
if [ "$t" != exfat ]; then
    say "done, free $(df -m "$data" | awk 'NR == 2 { print $4 }') MB"; finish 'done'; exit 0
fi
if [ -d "$data/LOST+FOUND" ]; then
    say 'LOST+FOUND is already on the card: nothing done (look into it, then delete it)'; finish skipped; exit 0
fi

# 5: exFAT: with the menu up (no game yet), stop everything that uses the
# card, unmount it, collect the lost space into files and delete them
n=0
menu() {
    grep -q 'rc start done' /run/muos-rc.log 2>/dev/null &&
        [ "$(cat /opt/muos/config/system/foreground_process 2>/dev/null)" = muxfrontend ]
}
until menu || [ $n -ge 120 ]; do sleep 1; n=$((n + 1)); done
[ $n -lt 120 ] || { say 'the menu did not start: nothing done'; finish failed; exit 0; }
mv -f "$me" "$me.running"; me=$me.running; sync # no second try by itself, whatever happens
over() { me=${me%.running}; mv -f "$me.running" "$me" 2>/dev/null; finish "$1"; umount "$data" 2>/dev/null; sync; reboot; exit; }
for s in S99muos-ui S97muos-battery S96muos-input-ready S95muos-core S91muos-runtime S90muos-storage S76muos-bluetooth S89muos-data; do
    [ ! -x /etc/init.d/$s ] || env HOME=/root XDG_RUNTIME_DIR=/run PIPEWIRE_RUNTIME_DIR=/run \
        PATH=/opt/muos/frontend:/opt/muos/bin:$PATH LD_LIBRARY_PATH=/opt/muos/frontend/lib \
        /etc/init.d/$s stop > /dev/null 2>&1
done
sync
pidof bluetoothd > /dev/null || umount /var/lib/bluetooth 2>/dev/null # its storage is a file on the card
n=0
while grep -q "^$dev " /proc/mounts && [ $n -lt 30 ]; do umount "$data" 2>/dev/null || sleep 1; n=$((n + 1)); done
if grep -q "^$dev " /proc/mounts; then
    say 'the card is busy: nothing done'; mount -o remount,rw "$data"; over failed
fi
c=$(fsck.exfat -n "$dev" 2>&1)
case $c in
*': clean.'*)
    # a stopped service's last `sleep` can hold a log on the card up to 20 s
    n=0
    while :; do
        r=$(fsck.exfat -y -s "$dev" 2>&1); rc=$?
        case $r in *busy*) ;; *) break ;; esac
        [ $n -lt 45 ] || break
        sleep 1; n=$((n + 1))
    done ;;
*) r=$c rc=99 ;;
esac
mount -t exfat -o "$opt" "$dev" "$data" || { reboot; exit; }
# 0 = clean, 1 = repaired
[ "$rc" -le 1 ] || { say "nothing given back (rc=$rc): $r"; over failed; }
n=0 kb=0
for f in "$data/LOST+FOUND"/FILE*.CHK; do
    [ -f "$f" ] || continue
    s=$(stat -c %s "$f"); rm -f "$f" && n=$((n + 1)) kb=$((kb + s / 1024))
done
rmdir "$data/LOST+FOUND" 2>/dev/null
say "given back: $((kb / 1024)) MB ($n pieces, rc=$rc), free now $(df -m "$data" | awk 'NR == 2 { print $4 }') MB"
over 'done'
