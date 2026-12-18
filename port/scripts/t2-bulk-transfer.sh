#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # device-side commands in single quotes
# T2 (M21 item 1): bulk transfer over SSH, to reproduce the Wi-Fi stall of
# 2026-12-18 (a 3 GB tar of p3 from the device stalled twice). Streams a
# file from the device to the host (up = device transmits) or host data to
# the device's /dev/null (down), ROUNDS times, and records per round: MB/s,
# whether the stream finished, how long SSH took to come back, and the
# device's Wi-Fi state (worker status, link quality, kernel lines since the
# start).
#   t2-bulk-transfer.sh up|down [ROUNDS] [MB]
#   env: T2_BULK_FILE (device file for "up"; default the PSP test ISO)
set -uo pipefail
dev=$(dirname "$0")/device.sh
dir=${1:?up|down}; rounds=${2:-3}; mb=${3:-1024}
file=${T2_BULK_FILE:-/userdata/ROMS/PSP/God of War - Chains of Olympus (USA).iso}
r() { "$dev" run "$*" < /dev/null; }
mark=$(r 'cut -d. -f1 /proc/uptime') || { echo "FAIL no device"; exit 1; }
state() {
    r 'echo "worker: $(/usr/libexec/muos-network/worker status | head -1)"
       awk "NR > 2 { print \"wireless: \" \$0 }" /proc/net/wireless
       dmesg | awk -F"[][]" -v m='"$mark"' "\$2 + 0 >= m" | grep -i -E "8821|rtw|usb 1-|dwc2|wlan|mali|error|fail" | tail -8' 2>&1
}
fails=0
for i in $(seq 1 "$rounds"); do
    t0=$(date +%s.%N)
    if [ "$dir" = up ]; then
        got=$("$dev" run "dd if='$file' bs=1M count=$mb 2>/dev/null" < /dev/null | wc -c)
    else
        got=$(head -c "$((mb * 1048576))" /dev/zero | "$dev" run 'cat > /dev/null && echo received' 2>/dev/null | grep -c received)
        [ "$got" = 1 ] && got=$((mb * 1048576)) || got=0
    fi
    t1=$(date +%s.%N)
    secs=$(echo "$t1 - $t0" | bc)
    if [ "$got" -ge $((mb * 1048576)) ]; then
        echo "round $i $dir: ${mb} MB in ${secs} s ($(echo "scale=2; $mb / $secs" | bc) MB/s)"
    else
        fails=$((fails + 1))
        echo "round $i $dir: STALLED after $((got / 1048576)) MB, ${secs} s"
        w0=$(date +%s)
        if "$dev" wait 900 > /dev/null 2>&1; then echo "  SSH back after $(( $(date +%s) - w0 )) s"
        else echo "  SSH not back after 900 s"; fi
    fi
    state | sed 's/^/  /'
done
[ "$fails" = 0 ] && echo "PASS $rounds/$rounds $dir rounds" || echo "FAIL $fails/$rounds $dir rounds stalled"
