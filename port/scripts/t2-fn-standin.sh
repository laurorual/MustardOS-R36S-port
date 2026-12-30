#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016
# T2, about 20 s, menu up: the Fn button's stand-in (settings/hotkey/
# fn_substitute) on the system's pad: held Select, L3 or R3 give BTN_MODE
# (316), a short Select and Select combos stay Select (314), off changes
# nothing. The setting is put back.
set -euo pipefail
cd "$(dirname "$0")/../.."
port/scripts/device.sh run sh -s <<'R'
f=/opt/muos/config/settings/hotkey/fn_substitute old=$(cat $f 2>/dev/null); fail=0
back() { if [ -n "$old" ]; then echo "$old" > $f; else rm -f $f; fi; }
trap back EXIT
ev=$(grep -lx muOS-Keys /sys/class/input/event*/device/name | head -n1); ev=/dev/input/$(echo "$ev" | cut -d/ -f5)
[ -c "$ev" ] || { echo "FAIL no pad ($ev)"; exit 1; }
try() { # NAME WANT KEYS...
    n=$1 want=$2; shift 2
    dd if="$ev" bs=24 2>/dev/null > /run/fn.ev & d=$!; sleep 0.2
    MUOS_PRESS_HOLD=1 /usr/libexec/muos-press "$@"; sleep 0.5; kill $d; wait $d 2>/dev/null
    got=$(od -An -v -tu2 -w24 /run/fn.ev | awk '$9 == 1 && $10 >= 314 && $10 <= 318 && $11 < 2 {printf "%s%d=%d", s, $10, $11; s = " "}')
    if [ "$got" = "$want" ]; then echo "ok   $n: $got"; else echo "FAIL $n: '$got', want '$want'"; fail=1; fi
}
set_sub() { echo "$1" > $f; sleep 1.3; }
set_sub 0; try 'off, Select held' '314=1 314=0' hold:select; try 'off, L3' '317=1 317=0' l3
set_sub 1; try 'Select held' '316=1 316=0' hold:select; try 'Select, short' '314=1 314=0' select
try 'Select + X' '314=1 314=0' select+x
set_sub 2; try 'L3' '316=1 316=0' l3; try 'R3 stays' '318=1 318=0' r3
set_sub 3; try 'R3' '316=1 316=0' r3; try 'Select stays' '314=1 314=0' hold:select
exit $fail
R
