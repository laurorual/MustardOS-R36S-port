#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# T2 (P3, DC): DavCast builds and settings compared on one fixed scene: a
# save state is copied in, KEY is held, and the emulator's own counters
# ("davcfps") are averaged. The menu is stopped meanwhile; the CPU is held
# at MHZ (default 1008) so that heat does not decide the result.
#   t2-davcast-ab.sh STATE GAME KEY VARIANT...
#     STATE    file in p3 MUOS/t2/davcast (NAME.state), or none: from power-on
#     GAME     ROM file in ROMS/DC
#     KEY      muos-press key held during the window (r2 = accelerate)
#     VARIANT  DIR[:key=value[,key=value]]: the build in MUOS/t2/davcast/DIR
#              ("image" = the installed one) with transient emu.cfg values
#              of [config] (pvr.rend=0: GLES, 4: Vulkan) or
#              section:key=value (audio:backend=sdl2)
#   SECS=12    window; MHZ=1008; WAIT=9 before the window (more for a boot);
#   UNLIMITED=1  no speed limit (MUOS_FLYCAST_UNLIMITED: what is left over)
#   COOL=68    each window starts below this temperature (at most 60 s of
#              waiting); "cut" = samples where the thermal governor held the
#              CPU below MHZ: a window with any is not a result
#              each variant takes about SECS + WAIT + 5 s. A variant called
#              "generate" (build-davcast.sh generate) writes its profile
#              counts to p3 MUOS/t2/davcast/gcov
# The screens at the start and the end of each window go to build/logs/
# emu-bench/ab-Na.ppm and ab-N.ppm: check that it is the scene (Fn+Start pauses a game before it
# saves: make the state with kill -TERM).
#   e.g. t2-davcast-ab.sh ct-race.state "Crazy Taxi (USA) (En,Ja).cue" r2 \
#        plain pgo plain:pvr.rend=0
set -euo pipefail
dev=$(dirname "$0")/device.sh
[ $# -ge 4 ] || { sed -n '4,27p' "$0"; exit 2; }
state=$1 game=$2 key=$3; shift 3
q() { printf "'%s'" "${1//\'/\'\\\'\'}"; }
out=$(dirname "$0")/../../build/logs/emu-bench; mkdir -p "$out"
"$dev" push "$(dirname "$0")/../../build/m7/t2-fbgrab" /run >/dev/null
vars=; for v in "$@"; do vars="$vars $(q "$v")"; done
"$dev" run "state=$(q "$state") game=$(q "$game") key=$key secs=${SECS:-12} khz=${MHZ:-1008}000 keep=${KEEP_STUCK:-} wait=${WAIT:-9} cool=${COOL:-68} unlim=${UNLIMITED:-}
set --$vars"'
# an SSH session is bound to one core (the Wi-Fi side): use all, as the menu
taskset -p f $$ > /dev/null
# one bench at a time: a run whose ssh was cut goes on for a while and would
# change the build under the next one
exec 8> /run/t2-ab.lock; flock -n 8 || { echo "another bench is running"; exit 1; }
export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run
t=/userdata/MUOS/t2/davcast w=/userdata/MUOS/port/flycast; st="$w/data/flycast/${game%.*}.state"
c=/sys/devices/system/cpu/cpu0/cpufreq; max=$(cat $c/scaling_max_freq) gov=$(cat $c/scaling_governor)
vol=$(cat /opt/muos/config/settings/general/volume)
[ ! -f "$st" ] || cp "$st" /tmp/user.state
old=$(readlink /opt/muos/share/emulator/davcast)
fin() {
    q=$(pidof davcast) && kill -9 $q; rm -f /run/muos/perf-capture; echo $max > $c/scaling_max_freq; echo $gov > $c/scaling_governor
    if [ -f /tmp/user.state ]; then mv /tmp/user.state "$st"; else rm -f "$st"; fi
    [ -z "$old" ] || ln -sfn "$old" /opt/muos/share/emulator/davcast
    /opt/muos/script/device/audio.sh "$vol" >/dev/null 2>&1; /etc/init.d/S99muos-ui start >/dev/null 2>&1 8>&-
}
trap fin EXIT; trap "exit 1" HUP TERM INT
rm -f /run/muos/swapstat.so # t2-psp-fps.sh leaves it; muos-flycast would preload it, and Flycast hangs with it on Vulkan
# muos-frontend audio_check: a stuck PipeWire sink (a menu restart can leave
# one) stops every client. KEEP_STUCK=1 leaves it, to test that case
stuck() {
    pcm() { awk "/^appl_ptr/ {a=\$3} /^hw_ptr/ {h=\$3} END {print a, h}" /proc/asound/card0/pcm0p/sub0/status; }
    set -- $(pcm); sleep 0.1; set -- "$@" $(pcm); [ $# = 4 ] && [ "$1" = "$3" ] && [ "$2" != "$4" ]
}
/etc/init.d/S99muos-ui stop >/dev/null 2>&1; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1
echo performance > $c/scaling_governor; echo $khz > $c/scaling_max_freq; touch /run/muos/perf-capture
[ -z "$unlim" ] || export MUOS_FLYCAST_UNLIMITED=1
printf "%-28s %6s %5s %6s %6s %5s %6s %5s %4s\n" variant speed min shown emu rend quit temp cut
k=1; for v in "$@"; do
    d=${v%%:*} o=; [ "$v" = "$d" ] || o=${v#*:}
    [ "$d" = image ] || ln -sfn "$t/$d" /opt/muos/share/emulator/davcast
    if stuck; then echo "sink stuck"; [ -n "$keep" ] || setsid -w /opt/muos/script/init/S80pipewire.sh restart >/dev/null 2>&1 </dev/null 8>&-; fi
    if [ "$state" = none ]; then rm -f "$st"; else cp "$t/$state" "$st"; fi
    i=0; while [ $(($(cat /sys/class/thermal/thermal_zone0/temp) / 1000)) -ge $cool ] && [ $i -lt 60 ]; do sleep 1; i=$((i + 1)); done
    unset GCOV_PREFIX; lim=80; [ "$d" != generate ] || { export GCOV_PREFIX=$t/gcov; lim=600; }
    l=/run/davcast-ab.log; [ ! -f $l ] || mv $l $l.prev
    MUOS_DAVCAST_CONFIG="$(echo "$o" | tr , "\n" | sed "/:/!s/^./config:&/" | tr "\n" , | sed "s/,\$//")" /usr/libexec/muos-flycast --dav "/mnt/mmc/ROMS/DC/$game" > $l 2>&1 8>&- &
    sleep $wait; n=$(wc -l < $l)
    [ "$key" = none ] || MUOS_PRESS_HOLD=$((secs + 1)) /usr/libexec/muos-press hold:$key &
    sleep 1; n=$(wc -l < $l); /run/t2-fbgrab /run/muos/ab-${k}a.ppm >/dev/null
    i=0 cut=0; while [ $i -lt $secs ]; do sleep 1; i=$((i + 1)); [ "$(cat $c/scaling_max_freq)" -ge $khz ] || cut=$((cut + 1)); done
    /run/t2-fbgrab /run/muos/ab-$k.ppm >/dev/null; k=$((k + 1))
    tail -n +$((n + 1)) $l | grep -a "^davcfps" > /run/davcast-ab.win; temp=$(($(cat /sys/class/thermal/thermal_zone0/temp) / 1000))
    p=$(pidof davcast) || { echo "$v: gone"; tail -n 3 $l; continue; }
    sleep 1; a=$(cut -d" " -f1 /proc/uptime); kill -TERM $p
    i=0; while kill -0 $p 2>/dev/null && [ $i -lt $lim ]; do sleep 0.1; i=$((i + 1)); done; b=$(cut -d" " -f1 /proc/uptime)
    sed "s/[a-z]*=//g; s/%//g" /run/davcast-ab.win | awk -v v="$v" -v a=$a -v b=$b -v t=$temp -v c=$cut "{ n++; s += \$2; h += \$3; e += \$5; r += \$6; if (n == 1 || \$2 < m) m = \$2 }
        END { if (n) printf \"%-28s %5.1f%% %4d%% %6.1f %5.0f%% %4.0f%% %5.1fs %4dC %4d\n\", v, s / n, m, h / n, e / n, r / n, b - a, t, c; else print v \": no samples\" }"
done'
for k in $(seq $#); do for x in "${k}a" "$k"; do "$dev" run "cat /run/muos/ab-$x.ppm; rm -f /run/muos/ab-$x.ppm" > "$out/ab-$x.ppm"; done; done
