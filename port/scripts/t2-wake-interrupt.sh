#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016,SC1091
# T2 (v1.3.1.1): muos-game-wake interrupted while the dongle comes back in a
# game: asleep again 8 s after the wake, then the game quit 8 s after the
# next wake. Expected: Wi-Fi ready both times, no leftover state, every CPU
# back for the game.
set -euo pipefail
dev=$(dirname "$0")/device.sh
. "$(dirname "$0")/t2-game.lib.sh"
game_start "$(game_rom)" NES
sleep 5
r 'cat > /run/t2-interrupt.sh; chmod 755 /run/t2-interrupt.sh; nohup /run/t2-interrupt.sh > /run/t2-interrupt.log 2>&1 &' <<'EOS'
#!/bin/sh
log=/opt/muos/log/suspend.log net=/run/muos/network
resumed() { grep -c '^[0-9.]* resumed' "$log"; }
nap() { n=$(resumed); /usr/libexec/muos-press power; t=0; while [ "$(resumed)" -le "$n" ] && [ $t -lt 60 ]; do sleep 0.5; t=$((t + 1)); done; }
settle() { t=0; while [ $t -lt 60 ] && { [ -e /run/muos/game-wake ] || [ ! -e $net/ready ]; }; do sleep 1; t=$((t + 1)); done; echo "$1: Wi-Fi $([ -e $net/ready ] && echo ready || echo OFF) after $t s, left: $(ls /run/muos/game-wake $net/deferred 2>/dev/null | tr '\n' ' ')"; }
echo 8 > /run/muos/suspend-test-wake
nap; sleep 8; nap; sleep 7; settle 'asleep again'
for p in /proc/[0-9]*; do [ "$(readlink $p/exe)" = /opt/muos/frontend/module/muxretro ] && grep Cpus_allowed_list $p/status; done
sleep 2; nap; rm -f /run/muos/suspend-test-wake; sleep 8; /usr/libexec/muos-press fn+start; sleep 1; settle 'game quit'
echo done
EOS
sleep 60
"$dev" wait 120 > /dev/null || fail 'no SSH after the run'
for _ in $(seq 1 30); do r 'grep -q ^done /run/t2-interrupt.log' && break; sleep 2; done
for _ in 1 2 3; do [ "$(module)" = muxlaunch ] && break; r '/usr/libexec/muos-press b'; sleep 2; done
r 'rm -f /run/muos/perf-capture'; game_snapshot restore
r 'cat /run/t2-interrupt.log; tail -n 24 /opt/muos/log/suspend.log; ps | grep -c "[m]uos-game-wake"; rm -f /run/t2-interrupt.*'
