#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T1 (M22 item 13): muos-led's colours for every setting, on the clones'
# two lines (red + blue files) and the R35S's one line (red file only:
# 0 blue, 1 red; off shows blue), sleep/wake and blinking.
set -u
repo=$(cd "$(dirname "$0")/../.." && pwd)
led=$repo/port/device/rk-r35s-p0/rootfs/usr/libexec/muos-led
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/c/settings/led" "$t/r"
ok=1
run() { env MUOS_CONFIG_DIR="$t/c" MUOS_RUN_DIR="$t/r" MUOS_LED_RED="$t/red" ${two:+MUOS_LED_BLUE="$t/blue"} "$led" "$@"; }
check() { # NAME WANT-RED [WANT-BLUE]
    got="$(cat "$t/red" 2>/dev/null)"; [ -n "${two:-}" ] && got="$got $(cat "$t/blue" 2>/dev/null)"
    want=$2; [ -n "${two:-}" ] && want="$2 $3"
    if [ "$got" = "$want" ]; then echo "ok   $1 ($got)"; else echo "FAIL $1: got '$got', want '$want'"; ok=0; fi
}
set_cfg() { echo "$2" > "$t/c/settings/led/$1"; }
for two in 1 ''; do
    lines=two; [ -z "$two" ] && lines=one
    rm -f "$t/c/settings/led/"*
    run normal; check "$lines default normal = blue" 0 1
    run low; check "$lines default low = red" 1 0
    set_cfg normal 1; run normal; check "$lines normal red" 1 0
    set_cfg normal 2; run normal; check "$lines normal both" 1 1
    set_cfg normal 3; run normal; check "$lines normal off" 0 0
    set_cfg low 1; run low; check "$lines low blue" 0 1
    set_cfg low 3; run low; check "$lines low off" 0 0
    set_cfg normal 0; set_cfg sleep 1; run normal; run sleep; check "$lines sleep off" 0 0
    run wake; check "$lines wake back to normal" 0 1
    set_cfg sleep 0; run sleep; check "$lines sleep as before" 0 1
    run charge; check "$lines charge as normal" 0 1
    set_cfg charge 1; run charge; check "$lines charge off" 0 0
    set_cfg charge 0; run hold; run charge; run wake; check "$lines battery screen of an off console" 0 0
    run release; check "$lines Start on the battery screen" 0 1; set_cfg charge 1
    set_cfg low 0; run low; run refresh; check "$lines low over charge off" 1 0
    run normal; check "$lines cable out" 0 1
    set_cfg low 4; run low; sleep 0.7; a="$(cat "$t/red")"; sleep 0.5; b="$(cat "$t/red")"
    run normal; sleep 0.6; check "$lines blink stopped by normal" 0 1
    [ "$a" != "$b" ] && echo "ok   $lines low blinking ($a then $b)" || { echo "FAIL $lines low blinking: $a $b"; ok=0; }
done
[ "$ok" = 1 ] && echo PASS || { echo FAIL; exit 1; }
