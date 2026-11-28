#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016,SC2034,SC1091 # device-side quotes; dev and the lib are used by t2-game.lib.sh
# M14: upstream's emergency hotkeys (muos-osf, opt/muos/share/hotkey/osf.json)
# by injected presses on the bench:
#   1. Y+L2+R2 twice: /run/muos/overlay.disable appears and goes.
#   2. a NES game, R2+SELECT+B: muxretro killed, the menu comes back.
#   3. a NES game, L2+R2+START: muxretro saves its autosave state (a newer
#      autosave.state), the device reboots and comes back to the menu.
# The power-off combo (L2+R2+SELECT) is left to T3: nobody could power the
# bench on again. Log: build/logs/m14/t2-osf.log.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
. port/scripts/t2-game.lib.sh
log=build/logs/m14/t2-osf.log; mkdir -p "${log%/*}"
exec > >(tee "$log") 2>&1
ok=0 bad=0
check() { if "$@"; then echo "ok   ${desc}"; ok=$((ok+1)); else echo "FAIL ${desc}"; bad=$((bad+1)); fi; }

desc='overlay toggle on'
r 'rm -f /run/muos/overlay.disable; /usr/libexec/muos-press y+l2+r2; sleep 1'
check r 'test -e /run/muos/overlay.disable'
desc='overlay toggle off'
r '/usr/libexec/muos-press y+l2+r2; sleep 1'
check r '! test -e /run/muos/overlay.disable'

rom=$(game_rom)
game_start "$rom"
sleep 8
desc='force quit (R2+SELECT+B) ends muxretro'
r '/usr/libexec/muos-press r2+select+b'
check wait_module muxplore 20
game_snapshot restore

game_start "$rom"
sleep 10
st="/userdata/MUOS/pickles/state/fceumm/NES/${rom%.*}/autosave.state"
before=$(r "stat -c %Y \"$st\" 2>/dev/null || echo 0")
boot=$(r 'cat /proc/sys/kernel/random/boot_id')
# the user's pickles snapshot must survive the reboot: /run is lost
r 'rm -rf /userdata/MUOS/t2/osf-snap; mkdir -p /userdata/MUOS/t2 && cp -a /run/t2-pickles /userdata/MUOS/t2/osf-snap'
r '/usr/libexec/muos-press start+l2+r2'
desc='safe restart: device went down'
gone() { for _ in $(seq 60); do r true > /dev/null 2>&1 || return 0; sleep 1; done; return 1; }
check gone
desc='safe restart: device back with a new boot id'
back() { for _ in $(seq 120); do b=$(r 'cat /proc/sys/kernel/random/boot_id' 2>/dev/null) && [ -n "$b" ] && [ "$b" != "$boot" ] && return 0; sleep 2; done; return 1; }
check back
desc='safe restart: menu up after the reboot'
check wait_module muxlaunch 60
after=$(r "stat -c %Y \"$st\" 2>/dev/null || echo 0")
desc="safe restart: autosave state written ($before -> $after)"
check test "$after" -gt "$before"
r 'cat /opt/muos/log/osf.log | tail -8'
r 'rm -rf /run/t2-pickles && cp -a /userdata/MUOS/t2/osf-snap /run/t2-pickles && rm -rf /userdata/MUOS/t2/osf-snap'
game_snapshot restore
echo "osf: $ok ok, $bad failed"
[ "$bad" = 0 ]
