#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # device-side commands in single quotes
# M25 T2: a long session, for memory leaks and leftovers: MINUTES of menu
# walking, games opened, played, slept through and quit, each round the
# same. Prints one line per round: memory available (MB), the memory of the
# system's own programs (KB), open files, processes, temperature, loop
# restarts and errors. A leak shows as a slope, not as a level.
#   t2-m25-soak.sh [MINUTES]     (default 35; volume 5 for the run)
# Pictures of the last game of each round: build/logs/shots/soak-N.png.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
mins=${1:-35} end=$((SECONDS + ${1:-35} * 60)) n=0
r() { "$dev" run "$@" < /dev/null; }
"$dev" push build/m7/t2-fbgrab /run > /dev/null
vol=$(r 'chmod 755 /run/t2-fbgrab; cat /opt/muos/config/settings/general/volume; /opt/muos/script/device/audio.sh 5 > /dev/null 2>&1')
trap 'r "/opt/muos/script/device/audio.sh $vol > /dev/null 2>&1"' EXIT
stat() {
    r 'a=$(awk "/MemAvailable/ {print int(\$2/1024)}" /proc/meminfo); l="avail=$a"
       for p in muxfrontend muhotkey muinput mubattery pipewire wireplumber muweb; do
           q=$(pidof $p | cut -d" " -f1); [ -z "$q" ] || l="$l $p=$(awk "/VmRSS/ {print \$2}" /proc/$q/status)/$(ls /proc/$q/fd | wc -l)"
       done
       echo "$l procs=$(ls -d /proc/[0-9]* | wc -l) shm=$(df -k /run | awk "NR==2 {print \$3}") temp=$(($(cat /sys/class/thermal/thermal_zone0/temp) / 1000)) starts=$(grep -c "loop start" /opt/muos/log/system/frontend-loop.log 2>/dev/null || grep -c "loop start" /userdata/MUOS/log/system/frontend-loop.log) bad=$(grep -c "exit rc=[1-9]" /userdata/MUOS/log/system/frontend-loop.log) oom=$(dmesg | grep -c -i "out of memory")"'
}
game() { # NAME CORE LAUNCH DIR FILE SECS
    r 'printf "%s\n" "'"$1"'" "'"$2"'" x 0 0 "'"$3"'" /mnt/mmc/ROMS "/'"$4"'" "'"$5"'" > /run/muos/content; echo explore > /run/muos/action
       kill -TERM $(pidof muxfrontend); s='"$6"'; while [ $s -gt 0 ]; do /usr/libexec/muos-press right; /usr/libexec/muos-press a; sleep 3; s=$((s - 3)); done
       /run/t2-fbgrab /run/s.ppm > /dev/null; /usr/libexec/muos-press fn+start
       for _ in $(seq 40); do pidof muxfrontend > /dev/null && break; sleep 0.5; done; sleep 2'
}
echo "round 0 $(stat)"
while [ "$SECONDS" -lt "$end" ]; do
    n=$((n + 1))
    # the menu: Explore, back, Applications' list, Settings, back
    r 'P=/usr/libexec/muos-press; echo launcher > /run/muos/action; kill -TERM $(pidof muxfrontend); sleep 4
       for _ in 1 2 3; do $P a; sleep 1; for k in down down down down up up; do $P $k; sleep 0.3; done; $P b; sleep 1
       for k in down down down down down; do $P $k; sleep 0.4; done; $P a; sleep 1; for k in down down up; do $P $k; sleep 0.3; done; $P b; sleep 1
       for k in up up up up up; do $P $k; sleep 0.4; done; done'
    game "Super Mario Bros. 3 (USA) (Rev 1)" fceumm_libretro.so mu-fceumm NES "Super Mario Bros. 3 (USA) (Rev 1).nes" 30
    game "Super Mario 64 (USA)" mupen64plus_pirry_libretro.so mu-mupen64plus_pirry N64 "Super Mario 64 (USA).z64" 45
    game "Tekken 3 (USA)" ext-davstation ext-davstation PSX "Tekken 3 (USA).cue" 45
    game "Power Stone 2 (USA)" ext-flycast ext-flycast DC "Power Stone 2 (USA).cue" 45
    "$dev" pull /run/s.ppm build/logs/shots > /dev/null && magick build/logs/shots/s.ppm "build/logs/shots/soak-$n.png" && rm -f build/logs/shots/s.ppm
    echo "round $n $(stat)"
done
echo "done: $n rounds in $mins min"
