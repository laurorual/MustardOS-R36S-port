#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016,SC2034,SC1091 # device-side quotes; the lib uses dev
# T3 round 2 fixes (M14-M18 checkpoint 2) on the bench, best on the trial
# root of an image: gptokeyb2 for upstream launchers (mReader), Fn+Start
# for upstream launchers (mReader, Pyxel), RetroArch's first start of the
# boot (muOS config, A/B), the Restore/Storage tasks run as muxtask does
# (exec), Core Management's installed state, the Doom ".doom" folder
# launch, the colour-shader GPU floor, the screenshot shutter.
# Needs: Extras mReader, Pyxel, RetroArch installed; ROMS/PYXEL/megaball.pyxapp,
# ROMS/DOOM/Freedoom.doom/freedoom1.wad; Wi-Fi for Core Management's list.
# Volume 10 for the run (night rule). Log: build/logs/t3r2/t2-t3r2.log
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
. port/scripts/t2-game.lib.sh
out=build/logs/t3r2; mkdir -p "$out"
exec > >(tee "$out/t2-t3r2.log") 2>&1
pass=0 failn=0
check() { if "${@:2}"; then echo "ok   $1"; pass=$((pass + 1)); else echo "FAIL $1"; failn=$((failn + 1)); fi; }
r 'export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1' || :
to_launcher() { wait_module muxlaunch 20 || { r '/usr/libexec/muos-press b b b'; wait_module muxlaunch 10; }; }
handoff() { # NAME CORE SYSTEM LAUNCH DIR FILE
    to_launcher
    r 'printf "%s\n" "'"$1"'" "'"$2"'" "'"$3"'" 0 0 "'"$4"'" /mnt/mmc/ROMS "/'"$5"'" "'"$6"'" > /run/muos/content; echo explore > /run/muos/action; '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
}
running() { for _ in $(seq 20); do r "pidof $1" > /dev/null 2>&1 && return 0; sleep 1; done; return 1; }
quit_ok() { # PROCESS: Fn+Start's handler ends it and its gptokeyb2, back in Explore
    r '/usr/libexec/muos-standalone-quit > /dev/null'; sleep 3
    ! r "pidof $1" > /dev/null 2>&1 && ! r 'pidof gptokeyb2' > /dev/null 2>&1 && wait_module muxplore 15
}

# mReader: gptokeyb2 loads (libinterpose link), Fn+Start ends the session
handoff t2-book ext-mreader-landscape "Book Reader" "ext-mreader landscape" BOOKS t2-book.txt
check "mReader starts" running reader
sleep 3
check "mReader gptokeyb2 running" r 'pidof gptokeyb2 > /dev/null'
check "mReader Fn+Start quits" quit_ok reader

# Pyxel: Fn+Start ends it
handoff megaball ext-pyxel Pyxel ext-pyxel PYXEL megaball.pyxapp
check "Pyxel starts" running python3
sleep 4
check "Pyxel Fn+Start quits" quit_ok python3

# RetroArch app, first start of this boot: muOS's config, the pad configured
to_launcher
r 'echo /opt/muos/share/application/RetroArch > /run/muos/application; echo app > /run/muos/action; '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
check "RetroArch starts" running retroarch
sleep 6
check "RetroArch ~/.config link" r '[ "$(readlink /root/.config/retroarch)" = /opt/muos/share/emulator/retroarch ]'
check "RetroArch A = button 1, B = 0" r 'grep -qx "input_a_btn = \"1\"" /opt/muos/share/emulator/retroarch/autoconfig/udev/muOS-Keys.cfg && grep -qx "input_b_btn = \"0\"" /opt/muos/share/emulator/retroarch/autoconfig/udev/muOS-Keys.cfg'
r '/usr/libexec/muos-standalone-quit > /dev/null'; sleep 3
check "RetroArch Fn+Start quits" r '! pidof retroarch > /dev/null'

# tasks: run as muxtask does (exec; a 0644 script fails with 127)
check "Mount USB task runs (no device: its own error)" r 'MUOS_TASK_UI=1 "/opt/muos/share/task/Storage Tasks/Mount USB External Storage.sh" < /dev/null | grep -q "^MUOS:ERROR\|^MUOS:COMPLETE"'
check "Restore tasks executable" r 'for f in "/opt/muos/share/task/Restore Tasks/"*.sh; do [ -x "$f" ] || exit 1; done'

# Core Management: image cores newer than upstream's build show installed
check "bundled cores installed" r 'python3 -I -c "
import json
l = json.load(open(\"/opt/muos/share/info/manifest/manifest.json\")); r = json.load(open(\"/mnt/mmc/MUOS/info/core-manifest.json\"))
n = sum(1 for k in l if k in r and r[k][\"sha256\"] == l[k][\"sha256\"]); print(\"installed\", n); raise SystemExit(n < 45)"'

# Doom: the .doom folder launches with the Doom system's prboom
to_launcher
r 'printf "%s\n" Freedoom prboom_libretro.so Doom 0 0 mu-prboom /mnt/mmc/ROMS /DOOM/Freedoom.doom Freedoom.doom > /run/muos/content; echo explore > /run/muos/action; '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
check "Freedoom.doom runs (muxretro)" wait_module muxretro 20
sleep 4
r '/usr/libexec/muos-press fn+start'; wait_module muxplore 15 || :

# NES with the user's shader + filter: GPU floor up while it runs, back after
game_start "$(game_rom)" > /dev/null
sleep 4
check "shader GPU floor at the top OPP" r '[ -e /run/muos/shader.gpufloor ] && [ "$(cat /sys/class/devfreq/ff400000.gpu/min_freq)" = "$(cat /sys/class/devfreq/ff400000.gpu/max_freq)" ]'
r 'rm -f /run/muos/storage/pickles/performance.csv'; sleep 25
r 'cat /run/muos/storage/pickles/performance.csv' > "$out/t2-t3r2-nes.csv" 2>/dev/null
check "NES shader frame <= 16.8 ms" awk -F, '/^frame,/{exit !($4 <= 16.8)}' "$out/t2-t3r2-nes.csv"
# m17b: the mean queue varies 27-38 ms between runs of the same image;
# the crackle (round 2) was a 14 ms mean with underruns: judge those
check "NES audio queue >= 25 ms, <= 5 underruns" awk -F, '/^audio_queue,/{q = $4} /^audio_queue_empty_samples,/{e = $2} END {exit !(q >= 25 && e <= 5)}' "$out/t2-t3r2-nes.csv"
# screenshot shutter: the backlight goes to 0 and comes back
r 'bl=/sys/class/backlight/backlight/brightness; ( for i in $(seq 1 30); do cat $bl; sleep 0.02; done | tr "\n" " " > /run/t2-bl.trace ) & /usr/libexec/muos-press x+l2+r2; sleep 2'
check "screenshot shutter (backlight 0 then back)" r 'grep -q " 0 " /run/t2-bl.trace && [ "$(cat /sys/class/backlight/backlight/brightness)" -gt 0 ]'
game_stop > /dev/null 2>&1
check "GPU floor back to the lowest OPP" r '[ ! -e /run/muos/shader.gpufloor ] && [ "$(cat /sys/class/devfreq/ff400000.gpu/min_freq)" = "$(tr " " "\n" < /sys/class/devfreq/ff400000.gpu/available_frequencies | grep . | sort -n | head -n1)" ]'
echo "t2-t3r2: $pass ok, $failn failed"
[ "$failn" = 0 ]
