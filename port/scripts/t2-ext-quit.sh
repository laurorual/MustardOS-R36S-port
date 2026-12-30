#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # device-side commands in single quotes
# T2: open a standalone emulator as a menu launch, look at it, quit with
# Fn+Start N times: did it end by itself, in how long, was a state written,
# and where does it hang if not (wait channels of its threads after 5 s).
#   t2-ext-quit.sh CORE DIR FILE PROC [N] [SECS]
# ~40 s a round; pictures in build/logs/shots/ext-PROC-N.png: look at them.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
# shellcheck source=port/scripts/t2-game.lib.sh
. port/scripts/t2-game.lib.sh
core=$1 dir=$2 file=$3 proc=$4 n=${5:-1} secs=${6:-15}
"$dev" push build/m7/t2-fbgrab /run > /dev/null
for i in $(seq "$n"); do
    wait_module muxlaunch 5 || { r '/usr/libexec/muos-press b'; wait_module muxlaunch 10; }
    label=${file##*/}; label=${label%.*}
    r 'touch /run/ext-t0; printf "%s\n" "'"$label"'" '"$core"' x 0 0 '"$core"' /mnt/mmc/ROMS /'"$dir"' "'"$file"'" > /run/muos/content; echo explore > /run/muos/action
       '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
    r 'proc='"$proc"'; chmod 755 /run/t2-fbgrab; k=0; until p=$(pidof $proc); do sleep 0.5; k=$((k+1)); [ $k -lt 60 ] || { echo "did not start"; tail -5 /opt/muos/log/frontend.log; exit 1; }; done
       sleep '"$secs"'; /run/t2-fbgrab /run/s.ppm 2 > /dev/null; t=$(cut -d. -f1 /proc/uptime); /usr/libexec/muos-press fn+start; k=0
       while [ -d /proc/$p ]; do sleep 0.2; k=$((k+1)); if [ $k = 25 ]; then echo "still there after 5 s:"; for x in /proc/$p/task/*; do echo "$(cat $x/comm) $(cut -d" " -f3 $x/stat) $(cat $x/wchan) $(cut -d" " -f1,2 $x/syscall)"; done | sort | uniq -c; fi; [ $k -lt 100 ] || break; done
       echo "quit after $(($(cut -d. -f1 /proc/uptime) - t)) s; $(tail -n2 /run/muos/standalone-quit.log | grep -c SIGKILL) killed; written:"
       find /userdata/MUOS/port /userdata/MUOS/save /userdata/ROMS/'"$dir"' -newer /run/ext-t0 -type f \( -iname "*.state*" -o -iname "*.ppst" -o -iname "*.st*" -o -iname "*.sav*" -o -iname "*.ds*" -o -iname "*.srm" -o -iname "*.mcd" \) 2>/dev/null | head -5'
    "$dev" pull /run/s.ppm build/logs/shots > /dev/null && magick build/logs/shots/s.ppm -resize 400x "build/logs/shots/ext-$proc-$i.png"; rm -f build/logs/shots/s.ppm
done
