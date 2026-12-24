#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# T2 (P3, PS1): DavStation builds and settings compared on one fixed scene
# (as t2-davcast-ab.sh): a resume state is copied in, KEY is held, and the
# emulator's own counters ("davfps") are averaged.
#   t2-davstation-ab.sh STATE SERIAL GAME KEY VARIANT...
#     STATE    file in p3 MUOS/t2, or none: from power-on
#     SERIAL   the game's, for the state's name (SCUS-94426)
#     GAME     ROM file in ROMS/PSX
#     KEY      muos-press key held during the window, or none
#     VARIANT  DIR[:Section/Key=value[,...]]: the build in MUOS/t2/DIR
#              ("image" = the installed one) with settings.ini values
#   SECS=12 window; WAIT=9 before it; MHZ=1008 CPU cap; NOBIOS=1 hides
#   MUOS/bios (OpenBIOS). The user's settings, states and memory cards are
#   put back. Screens: build/logs/emu-bench/psab-N.ppm (look at them).
#   e.g. t2-davstation-ab.sh ctr-race.sav SCUS-94426 \
#        "CTR - Crash Team Racing (USA).cue" b image ds100 ds100:GPU/ResolutionScale=2
set -euo pipefail
dev=$(dirname "$0")/device.sh
[ $# -ge 5 ] || { sed -n '4,20p' "$0"; exit 2; }
state=$1 serial=$2 game=$3 key=$4; shift 4
q() { printf "'%s'" "${1//\'/\'\\\'\'}"; }
out=$(dirname "$0")/../../build/logs/emu-bench; mkdir -p "$out"
"$dev" push "$(dirname "$0")/../../build/m7/t2-fbgrab" /run >/dev/null
vars=; for v in "$@"; do vars="$vars $(q "$v")"; done
"$dev" run "state=$(q "$state") serial=$serial game=$(q "$game") key=$key secs=${SECS:-12} wait=${WAIT:-9} khz=${MHZ:-1008}000 nobios=${NOBIOS:-}
set --$vars"'
taskset -p f $$ > /dev/null
export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run
w=/userdata/MUOS/port/davstation; e=/opt/muos/share/emulator/davstation; b=/run/davstation-ab
c=/sys/devices/system/cpu/cpu0/cpufreq; max=$(cat $c/scaling_max_freq) gov=$(cat $c/scaling_governor)
vol=$(cat /opt/muos/config/settings/general/volume); old=$(readlink $e)
mkdir -p $b/save $b/cards; cp -a $w/settings.ini $b/; cp -a $w/savestates/. $b/save/; cp -a $w/memcards/. $b/cards/
fin() {
    q=$(pidof davstation) && kill -9 $q; rm -f /run/muos/perf-capture; echo $max > $c/scaling_max_freq; echo $gov > $c/scaling_governor
    [ -z "$nobios" ] || umount /mnt/mmc/MUOS/bios
    cp -a $b/settings.ini $w/; rm -f "$w/savestates/${serial}_resume.sav"; cp -a $b/save/. $w/savestates/; cp -a $b/cards/. $w/memcards/; rm -r /run/davstation-ab
    ln -sfn "$old" $e
    /opt/muos/script/device/audio.sh "$vol" >/dev/null 2>&1; /etc/init.d/S99muos-ui start >/dev/null 2>&1
}
trap fin EXIT
/etc/init.d/S99muos-ui stop >/dev/null 2>&1; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1
[ -z "$nobios" ] || { mkdir -p /run/nobios; mount --bind /run/nobios /mnt/mmc/MUOS/bios; }
echo performance > $c/scaling_governor; echo $khz > $c/scaling_max_freq; touch /run/muos/perf-capture
printf "%-34s %6s %5s %6s %6s %6s %5s\n" variant speed min frame cpu quit temp
k=1; for v in "$@"; do
    d=${v%%:*} o=; [ "$v" = "$d" ] || o=${v#*:}
    if [ "$d" = image ]; then ln -sfn "$old" $e; else ln -sfn "/userdata/MUOS/t2/$d" $e; fi
    cp $b/settings.ini $w/settings.ini
    for s in $(echo "$o" | tr , " "); do
        sec=${s%%/*} kv=${s#*/}; sed -i "/^\[$sec\]/,/^\[/{/^${kv%%=*} = /d}; s/^\[$sec\]\$/[$sec]\n${kv%%=*} = ${kv#*=}/" $w/settings.ini
    done
    if [ "$state" = none ]; then rm -f "$w/savestates/${serial}_resume.sav"; else cp "/userdata/MUOS/t2/$state" "$w/savestates/${serial}_resume.sav"; fi
    l=/run/davstation-ab.log; /usr/libexec/muos-davstation "/mnt/mmc/ROMS/PSX/$game" > $l 2>&1 &
    sleep $wait
    [ "$key" = none ] || MUOS_PRESS_HOLD=$((secs + 1)) /usr/libexec/muos-press hold:$key &
    sleep 1; n=$(wc -l < $l); sleep $secs
    tail -n +$((n + 1)) $l | grep -a "^davfps" > /run/davstation-ab.win
    /run/t2-fbgrab /run/muos/psab-$k.ppm >/dev/null; k=$((k + 1)); temp=$(($(cat /sys/class/thermal/thermal_zone0/temp) / 1000))
    p=$(pidof davstation) || { echo "$v: gone"; tail -n 5 $l; continue; }
    grep -a "muos-davstation: resume" $l | grep -v ": ok$"
    sleep 1; a=$(cut -d" " -f1 /proc/uptime); kill -TERM $p
    i=0; while kill -0 $p 2>/dev/null && [ $i -lt 80 ]; do sleep 0.1; i=$((i + 1)); done; z=$(cut -d" " -f1 /proc/uptime)
    sed "s/[a-z]*=//g; s/%//g; s/ms//g" /run/davstation-ab.win | awk -v v="$v" -v a=$a -v z=$z -v t=$temp "{ n++; s += \$2; f += \$5; c += \$6; if (n == 1 || \$2 < m) m = \$2 }
        END { if (n) printf \"%-34s %5.1f%% %4d%% %6.1f %5.0f%% %5.1fs %4dC\n\", v, s / n, m, f / n, c / n, z - a, t; else print v \": no samples\" }"
done'
for k in $(seq $#); do "$dev" run "cat /run/muos/psab-$k.ppm; rm -f /run/muos/psab-$k.ppm" > "$out/psab-$k.ppm"; done
