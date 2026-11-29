#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016,SC1091,SC2034 # device-side quotes; the lib uses dev
# M20 (decision 64): an updated core may not cost performance. Each game
# runs on the new core and on the old one (copied to p3 as NAMEold_libretro.so
# from OLDPATH), 20 s each without input; compared: muxretro's CPU time
# (utime+stime over seconds 8-20, % of one core) and observed_present_hz.
#   t2-core-update.sh DIR|ROM|CORE|OLDPATH ...
# Log: build/logs/m20/t2-core-update.log
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
. port/scripts/t2-game.lib.sh
log=build/logs/m20/t2-core-update.log; mkdir -p "${log%/*}"
exec > >(tee "$log") 2>&1
r 'export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1' || :
run() { # DIR ROM CORE -> "cpu% hz"
    local d=$1 f=$2 c=$3
    wait_module muxlaunch 40 || :
    r 'touch /run/muos/perf-capture; rm -f /run/muos/storage/pickles/performance.csv
       printf "%s\n" "'"${f%.*}"'" "'"$c"'" x 0 0 mu-test /mnt/mmc/ROMS "/'"$d"'" "'"$f"'" > /run/muos/content
       echo explore > /run/muos/action; '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
    wait_module muxretro 20 || { echo "- -"; return; }
    r 'sleep 8; p=$(pidof muxretro); a=$(awk "{print \$14+\$15}" /proc/$p/stat); sleep 12
       b=$(awk "{print \$14+\$15}" /proc/$p/stat); hz=$(grep "^observed_present_hz," /run/muos/storage/pickles/performance.csv | cut -d, -f2)
       echo "$(( (b - a) * 100 / 1200 )) ${hz:--}"'
    game_stop > /dev/null 2>&1
}
for spec in "$@"; do
    IFS='|' read -r d f c old <<< "$spec"
    o=${c%_libretro.so}old_libretro.so
    r "cp '$old' /userdata/MUOS/port/core/$o && /usr/libexec/muos-cores refresh" > /dev/null
    new=$(run "$d" "$f" "$c"); was=$(run "$d" "$f" "$o")
    r "rm -f /userdata/MUOS/port/core/$o; /usr/libexec/muos-cores refresh" > /dev/null
    echo "$c: new cpu%/hz $new | old $was"
done
