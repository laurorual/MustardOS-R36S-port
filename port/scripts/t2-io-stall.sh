#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # device-side commands in single quotes
# T2 (M21 item 7): how long small file operations on p3 wait while a big
# copy streams onto the card over the network (the menu stalls of round 14
# during an SFTP copy). For each dirty_ratio/dirty_background_ratio pair:
# the host streams MB of data into a p3 file over SSH while a device-side
# probe, every 0.5 s, times a small write+close (like a frontend saving its
# config) and an uncached 64 KiB read (O_DIRECT, like loading an image);
# reports max and p95 of both, in ms, and the copy speed. The pairs are
# written straight to /proc and the saved values put back at the end
# (muos-danger apply). The data file is removed.
#   t2-io-stall.sh [MB] [RATIO/BACKGROUND ...]   (default 512 16/4 5/2 2/1)
set -euo pipefail
cd "$(dirname "$0")/../.."
dev=port/scripts/device.sh
mb=${1:-512}; shift || :
[ $# -gt 0 ] || set -- 16/4 5/2 2/1
log=build/logs/m21/io-stall; mkdir -p "$log"
"$dev" run 'awk '\''$2 == "/userdata" { print "p3:", $3 }'\'' /proc/mounts; cat /proc/sys/vm/dirty_ratio /proc/sys/vm/dirty_background_ratio | tr "\n" " "; echo "(saved)"'
trap '"$dev" run "/usr/libexec/muos-danger apply > /dev/null 2>&1; rm -f /userdata/t2-stall.bin /userdata/t2-stall.probe; touch /run/t2-stall.stop" > /dev/null 2>&1 || :' EXIT
# the device-side probe (busybox: /proc/uptime has 10 ms steps, enough for
# stalls of seconds)
"$dev" run 'cat > /run/t2-stall-probe; chmod 755 /run/t2-stall-probe' <<'PROBE'
#!/bin/sh
src=$(find /userdata/ROMS -type f -size +4M 2>/dev/null | head -n 1)
ms() { awk '{ printf "%d", $1 * 1000 }' /proc/uptime; }
while [ ! -e /run/t2-stall.stop ]; do
    t0=$(ms); echo x > /userdata/t2-stall.probe; t1=$(ms)
    dd if="$src" of=/dev/null bs=64k count=1 skip=$((RANDOM % 64)) iflag=direct 2> /dev/null; t2=$(ms)
    echo "$((t1 - t0)) $((t2 - t1))"
    sleep 0.5
done
PROBE
for pair in "$@"; do
    r=${pair%/*} b=${pair#*/}
    "$dev" run "echo $r > /proc/sys/vm/dirty_ratio; echo $b > /proc/sys/vm/dirty_background_ratio; sync
        rm -f /userdata/t2-stall.bin /run/t2-stall.stop
        setsid /run/t2-stall-probe > /run/t2-stall.lat 2>&1 < /dev/null &"
    t0=$(date +%s.%N)
    head -c "$((mb * 1048576))" /dev/zero | "$dev" run 'cat > /userdata/t2-stall.bin; sync'
    t1=$(date +%s.%N)
    sleep 5
    res=$("$dev" run 'touch /run/t2-stall.stop; sleep 2
        sort -n -k1 /run/t2-stall.lat | awk "{ w[NR] = \$1 } END { printf \"write max %d p95 %d \", w[NR], w[int(NR * 0.95)] }"
        sort -n -k2 /run/t2-stall.lat | awk "{ r[NR] = \$2 } END { printf \"read max %d p95 %d (n=%d)\n\", r[NR], r[int(NR * 0.95)], NR }"
        cp /run/t2-stall.lat /run/t2-stall.lat.last; rm -f /run/t2-stall.lat /userdata/t2-stall.bin; sync')
    "$dev" run 'cat /run/t2-stall.lat.last' > "$log/lat-$r-$b.txt"
    echo "dirty $r/$b: $(awk -v m="$mb" -v a="$t0" -v b="$t1" 'BEGIN { printf "%.2f MB/s", m / (b - a) }'); $res ms" | tee -a "$log/summary.txt"
done
