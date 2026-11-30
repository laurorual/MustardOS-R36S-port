#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # device-side commands in single quotes
# T2 of the v1.1.3 T3 round 6 fixes (test128-m20e), on the running root:
#  1. the volume bar preloads by name in both ELF classes (aarch64 from
#     /usr/lib, armhf from /usr/lib32 through the armhf ld.so.cache);
#  2. PortMaster's /usr/lib32/gamecontrollerdb.txt is the live pad mapping
#     (the same link as /usr/lib's; sdl-env.sh writes the file per launch);
#  3. muos-volume-step takes the fast path on the built-in output only;
#  4. the scan screen's pairing runs the port's bt_device.sh (an absent MAC
#     fails cleanly with bluetoothctl's answer in the log);
#  5. kernel patch 0014 is in the Image this p2 ships (muos-boot-sync
#     installs it on p1 after write-p2).
# Summary on stdout; details in build/logs/t2-t3r6.log.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && cd .. && pwd)
dev=$repo/port/scripts/device.sh
log=$repo/build/logs/t2-t3r6.log
mkdir -p "${log%/*}"; : > "$log"
pass=0 fail=0
check() { # NAME DEVICE-COMMAND (exit 0 = pass)
    local out rc=0
    out=$(timeout 180 "$dev" run "$2" 2>&1) || rc=$?
    printf '== %s (rc %s)\n%s\n' "$1" "$rc" "$out" >> "$log"
    if [ "$rc" = 0 ]; then pass=$((pass + 1)); echo "ok   $1"; else fail=$((fail + 1)); echo "FAIL $1"; fi
}
check levelbar-aarch64 'LD_PRELOAD=libmuos-levelbar.so /lib/ld-linux-aarch64.so.1 --list /bin/busybox 2>&1 | grep -q "libmuos-levelbar.so => /usr/lib/libmuos-levelbar.so\|/usr/lib64/libmuos-levelbar.so\|/lib64/libmuos-levelbar.so"'
check levelbar-armhf 'f=$(find /mnt/mmc/ports -maxdepth 2 -name gmloader 2>/dev/null | head -n1); [ -n "$f" ] || f=/usr/lib32/libSDL2-2.0.so.0; cd "${f%/*}" && LD_LIBRARY_PATH=/usr/lib32:./libs LD_PRELOAD=libmuos-levelbar.so /usr/lib32/ld-linux-armhf.so.3 --list "$f" 2>&1 | grep "levelbar\|not found"; LD_LIBRARY_PATH=/usr/lib32:./libs LD_PRELOAD=libmuos-levelbar.so /usr/lib32/ld-linux-armhf.so.3 --list "$f" 2>&1 | grep -q "libmuos-levelbar.so => /usr/lib32/libmuos-levelbar.so"'
check pad-mapping-lib32 '[ "$(readlink /usr/lib32/gamecontrollerdb.txt)" = "$(readlink /usr/lib/gamecontrollerdb.txt)" ] && readlink /usr/lib32/gamecontrollerdb.txt'
check volume-step-builtin 'v=$(cat /opt/muos/config/settings/general/volume); /usr/libexec/muos-volume-step U; a=$(cat /opt/muos/config/settings/general/volume); /usr/libexec/muos-volume-step D; b=$(cat /opt/muos/config/settings/general/volume); echo "$v $a $b"; [ "$b" = "$v" ]'
check bt-scan-pairing 'grep -q "bt_device.sh\" connect" /opt/muos/script/mux/bt_scan.sh && /opt/muos/script/mux/bt_scan.sh connect AA:BB:CC:DD:EE:01 >/dev/null 2>&1; rc=$?; grep "Pairing .AA:BB:CC:DD:EE:01.: Device AA:BB:CC:DD:EE:01 not available" /opt/muos/log/*bt_device.log | tail -n1; [ "$rc" != 0 ] && grep -q "Default agent request successful" /run/muos/bt_pair.out'
check kernel-0014 'for k in /usr/share/muos-r35s/boot/Image-*; do echo "$k"; grep -a -q "past fcc %d, voltage %d: full" "$k" || exit 1; done'
echo "t2-t3r6: $pass passed, $fail failed (log ${log#"$repo"/})"
[ "$fail" = 0 ]
