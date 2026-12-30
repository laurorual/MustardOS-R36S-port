#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016
# M25 T2: the same games and scenes on the old and the new frontend, with
# t2-core-ab.sh (flips, CPU of muxretro, speed of the core, pictures), and
# the menu's own cost.
#   t2-m25-ab.sh LABEL [game|menu]...   default: every game, then the menu
# Lines go to build/logs/m25/LABEL.txt, sheets to build/logs/cores/m25-LABEL-*.png:
# look at them, only a scene in play counts.
set -uo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd); dev=$repo/port/scripts/device.sh
label=${1:?LABEL}; shift; [ $# -gt 0 ] || set -- nes snes gba ps1 n64 menu
out=$repo/build/logs/m25; mkdir -p "$out"; f=$out/$label.txt
ab() { echo "## $k"; NAME=m25-$label-$k KEYS=$1 timeout 280 "$repo/port/scripts/t2-core-ab.sh" "${@:2}" 2>&1 | grep -v '^$'; }
menu() { "$dev" run 'exe() { for x in /proc/[0-9]*; do case "$(readlink $x/exe)" in */muxfrontend) echo ${x#/proc/} ;; esac; done; }
sleep 20; p=$(exe | head -n1); echo "## menu"
b=$(awk "{print \$14 + \$15}" /proc/$p/stat); i=$(awk "/^cpu /{print \$5}" /proc/stat); sleep 30
echo "menu | cpu% $(( ($(awk "{print \$14 + \$15}" /proc/$p/stat) - b) / 30 )) idle% $(( ($(awk "/^cpu /{print \$5}" /proc/stat) - i) / 120 )) | $(awk "/VmRSS|RssAnon/ {printf \"%s %d MB \", \$1, \$2 / 1024}" /proc/$p/status)| $(free -m | awk "/Mem:/ {print \"available\", \$7}") MB | $(cat /sys/class/power_supply/battery/current_now) uA"'; }
for k in "$@"; do case $k in
    nes) ab "start s4 hold:right" NES "Nintendo NES - Famicom" 8 3 "Super Mario Bros. (World).nes" fceumm ;;
    snes) ab "start s3 start s3 a s3 a s3 a s8 a s8 hold:right" SNES "Nintendo SNES - SFC" 16 4 "Donkey Kong Country (USA) (Rev 2).sfc" snes9x2005_plus ;;
    gba) ab "start s2 a s2 a s2 a s2 a s3 a s2 a s2 up s6 hold:right" GBA "Nintendo Game Boy Advance" 12 3 "Kirby - Nightmare in Dream Land (USA).gba" mgba ;;
    ps1) ab "start s4 start s4 start s50" PSX "Sony PlayStation" 22 6 "CTR - Crash Team Racing (USA).cue" pcsx_rearmed ;;
    n64) ab "start s3 start s3 a s2 a s2 a s2 a s2 a s2 a s2 a s2 a s8 hold:a" N64 "Nintendo N64" 24 4 "Mario Kart 64 (USA).z64" mupen64plus_pirry ;;
    n64demo) ab "" N64 "Nintendo N64" 42 4 "Mario Kart 64 (USA).z64" mupen64plus_pirry ;; # no keys: the same demo race every time
    menu) menu ;;
esac; done | tee -a "$f"
