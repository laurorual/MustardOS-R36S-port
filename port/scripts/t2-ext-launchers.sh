#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # device-side commands in single quotes
# shellcheck source=port/scripts/t2-game.lib.sh
# M17 T2 (needs Extras: mReader, OpenBOR, XRoar installed): upstream external launchers (mReader, OpenBOR, XRoar) through
# muos-frontend; grab the screen, stop the process, back at the launcher.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
. port/scripts/t2-game.lib.sh
mkdir -p build/logs/m17
r 'export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1' || :
r 'mkdir -p /userdata/ROMS/BOOKS /userdata/ROMS/OPENBOR /userdata/ROMS/COCO
   [ -f /userdata/ROMS/BOOKS/t2-book.txt ] || { for i in $(seq 1 200); do echo "Line $i of the T2 test book. The quick brown fox jumps over the lazy dog."; done > /userdata/ROMS/BOOKS/t2-book.txt; }
   : > /userdata/ROMS/OPENBOR/t2-none.pak; : > /userdata/ROMS/COCO/t2-none.cas'
# NAME CORE SYSTEM LAUNCH DIR FILE PROCESS
run1() {
    wait_module muxlaunch 30 || echo "not at launcher: $(module)"
    r 'printf "%s\n" "'"${6%.*}"'" "'"$2"'" "'"$3"'" 0 0 "'"$4"'" /mnt/mmc/ROMS "/'"$5"'" "'"$6"'" > /run/muos/content; echo explore > /run/muos/action; '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
    ok=
    for _ in $(seq 15); do r "pidof $7" >/dev/null 2>&1 && { ok=1; break; }; sleep 1; done
    sleep 6
    if r "pidof $7" >/dev/null 2>&1; then echo "$1: $7 running"; else echo "$1: $7 NOT running (started=${ok:-no})"; fi
    r "/usr/bin/muos-kmsgrab /run/t2-$1.png >/dev/null 2>&1 && echo grabbed"
    "$dev" pull "/run/t2-$1.png" build/logs/m17/ >/dev/null 2>&1
    r "kill \$(pidof $7) 2>/dev/null"; sleep 4
    r "grep -n 'content name=$1\\|$1\\|exit rc' /opt/muos/log/frontend.log | tail -3"
}
run1 mreader ext-mreader-landscape "Book Reader" "ext-mreader landscape" BOOKS t2-book.txt reader
run1 openbor ext-openbor7530 OpenBOR "ext-openbor v7530 - standalone" OPENBOR t2-none.pak OpenBOR7530
r 'ls -R /mnt/mmc/MUOS/port/emulator/openbor/userdata | head -12; ls /userdata | head -20'
run1 xroar xroar "Dragon and Tandy" ext-xroar COCO t2-none.cas xroar
wait_module muxlaunch 20 && echo "back at launcher" || echo "not at launcher: $(module)"
