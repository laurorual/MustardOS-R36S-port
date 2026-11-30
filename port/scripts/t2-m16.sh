#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016,SC2034,SC1091 # device-side quotes; the lib uses dev
# M14-M17 checkpoint T2 (the trial root of an image): games on the image's
# and on a p3 core, the in-game KMS screenshot, Wasabi, the web services,
# rsync, the storage binds and the hotkey overlay toggle.
# Log: build/logs/m16/t2-m16.log
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
. port/scripts/t2-game.lib.sh
log=build/logs/m16/t2-m16.log; mkdir -p "${log%/*}"
exec > >(tee "$log") 2>&1
ok=0 bad=0
check() { if "$@" > /dev/null 2>&1; then echo "ok   $desc"; ok=$((ok+1)); else echo "FAIL $desc"; bad=$((bad+1)); fi; }
r 'export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1' || :
desc='trial root'; check r '/usr/libexec/muos-root-trial status | grep -q "trial-root yes"'
desc='rsync present'; check r 'command -v rsync'
desc='storage binds healthy'; check r '/etc/init.d/S90muos-storage status'
desc='cores merged'; check r '/usr/libexec/muos-cores status'
desc='web dashboard'; check curl -sf --max-time 10 -o /dev/null "http://$(r 'cat /run/muos/network/address')/"
game() { # DIR FILE [CORE]
    local d=$1 f=$2 c=${3:-} hz
    if [ -n "$c" ]; then
        wait_module muxlaunch 40 || :
        r 'touch /run/muos/perf-capture; rm -f /run/muos/storage/pickles/performance.csv
           printf "%s\n" "'"${f%.*}"'" "'"$c"'" x 0 0 mu-test /mnt/mmc/ROMS "/'"$d"'" "'"$f"'" > /run/muos/content
           echo explore > /run/muos/action; '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
        wait_module muxretro 20 || return 1
    else
        game_start "$f" "$d" > /dev/null 2>&1 || return 1
    fi
    # muxretro writes the first capture 15 s after arming it (~19 s after
    # the launch on m20f): wait for it instead of a fixed 18 s
    hz=$(r 'for _ in $(seq 1 40); do [ -f /run/muos/storage/pickles/performance.csv ] && break; sleep 1; done
            sleep 1; grep "^observed_present_hz," /run/muos/storage/pickles/performance.csv | cut -d, -f2')
    echo "     $d/$f ${c:+($c) }hz=$hz"
    game_stop > /dev/null 2>&1
    awk -v h="$hz" 'BEGIN { exit !(h > 49) }'
}
desc='NES (image core)'; check game NES "Super Mario Bros. 3 (USA) (Rev 1).nes"
desc='Cave Story (data seeded)'; check game CAVESTORY "Cave Story.exe"
desc='C64'; check game C64 smoke.prg
desc='MSX (C-BIOS)'; check game MSX smoke.rom
desc='Stella from p3 (Core Management)'; check game ATARI2600 "Pac-Man (USA).a26" stella_libretro.so
desc='in-game screenshot (KMS)'
shot() {
    game_start "$(game_rom)" > /dev/null 2>&1 || return 1; sleep 6
    local n0 n1; n0=$(r 'ls /userdata/MUOS/screenshot | wc -l')
    r '/usr/libexec/muos-press x+l2+r2'; sleep 3
    n1=$(r 'ls /userdata/MUOS/screenshot | wc -l'); game_stop > /dev/null 2>&1
    [ "$n1" -gt "$n0" ]
}
check shot
desc='overlay toggle'; check r '/usr/libexec/muos-press y+l2+r2; sleep 1; test -e /run/muos/overlay.disable && /usr/libexec/muos-press y+l2+r2 && sleep 1 && ! test -e /run/muos/overlay.disable'
wasabi() {
    wait_module muxlaunch 40 || :
    r 'printf "%s\n" test-video ext-video "Media Player" 0 0 ext-wasabi /mnt/mmc/ROMS /MEDIA test-video.mp4 > /run/muos/content; echo explore > /run/muos/action; '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
    for _ in $(seq 15); do r 'pidof muxmedia' && break; sleep 1; done
    sleep 5; r 'pidof muxmedia' || return 1
    r '/usr/libexec/muos-press fn+start'; sleep 4; ! r 'pidof muxmedia'
}
desc='Wasabi video, Fn+Start quits'; check wasabi
echo "t2-m16: $ok ok, $bad failed"
[ "$bad" = 0 ]
