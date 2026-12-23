#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# T2 (P3, NDS): DraStic and DSperate on the same games from power-on, with
# the same key presses: frames on the panel (t2-flipcount) and CPU time of the emulator, in
# 5 s steps. The menu is stopped meanwhile, the CPU held at MHZ.
#   t2-nds-ab.sh START STEPS GAME VARIANT...
#     START    seconds from the launch to the first step; STEPS 5-s steps
#     GAME     ROM file in ROMS/NDS
#     VARIANT  drastic | image (the installed DSperate) | DIR (the build in
#              p3 MUOS/t2/dsperate/DIR), DSperate ones with [:--option[,...]]
#   KEYS     muos-press keys sent after START, before the steps: "a s2 a s2
#            hold:a" (sN = N s; hold: until the last step). Attract demos are
#            random (Mario Kart: another track every time): play instead
#   MHZ=1008   e.g. t2-nds-ab.sh 20 5 "Mario Kart DS (USA).nds" drastic plain plain:--gpu3d
# "cpu" 100 % = one core; MHz below the cap = throttled (hot, on the charger). The screen after every step goes into
# build/logs/nds/${NAME:-sheet}.png (a row per variant): look at it, a menu, title or
# paused game is not a measurement.
# Battery saves and states of the user stay untouched (scratch directories).
set -euo pipefail
dev=$(dirname "$0")/device.sh
[ $# -ge 4 ] || { sed -n '4,17p' "$0"; exit 2; }
start=$1 steps=$2 game=$3; shift 3
q() { printf "'%s'" "${1//\'/\'\\\'\'}"; }
out=$(dirname "$0")/../../build/logs/nds; mkdir -p "$out"
"$dev" push "$(dirname "$0")/../../build/m7/t2-fbgrab" /run >/dev/null
"$dev" push "$(dirname "$0")/../../build/m7/t2-flipcount" /run >/dev/null
vars=; for v in "$@"; do vars="$vars $(q "$v")"; done
"$dev" run "start=$start steps=$steps game=$(q "$game") khz=${MHZ:-1008}000 keys=$(q "${KEYS:-}")
set --$vars"'
taskset -p f $$ > /dev/null # an SSH session is bound to one core
chmod 755 /run/t2-fbgrab /run/t2-flipcount
export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run
c=/sys/devices/system/cpu/cpu0/cpufreq; max=$(cat $c/scaling_max_freq) gov=$(cat $c/scaling_governor)
vol=$(cat /opt/muos/config/settings/general/volume); s=/run/nds-ab; rm -rf $s; mkdir -p $s/backup $s/states
p= old=$(readlink /opt/muos/share/emulator/dsperate)
fin() {
    [ -z "$p" ] || kill -9 $p 2>/dev/null; rm -f /run/muos/perf-capture; echo $max > $c/scaling_max_freq; echo $gov > $c/scaling_governor
    for d in backup savestates; do umount /userdata/MUOS/port/drastic/$d 2>/dev/null; done;
    if [ -n "$old" ]; then ln -sfn "$old" /opt/muos/share/emulator/dsperate; else rm -f /opt/muos/share/emulator/dsperate; fi
    /opt/muos/script/device/audio.sh "$vol" >/dev/null 2>&1; /etc/init.d/S99muos-ui start >/dev/null 2>&1
}
trap fin EXIT
# muos-frontend audio_check: a stuck PipeWire sink (a menu restart can leave
# one) blocks DraStic, its watchdog ends it after 6 s
stuck() {
    pcm() { awk "/^appl_ptr/ {a=\$3} /^hw_ptr/ {h=\$3} END {print a, h}" /proc/asound/card0/pcm0p/sub0/status; }
    set -- $(pcm); sleep 0.1; set -- "$@" $(pcm); [ $# = 4 ] && [ "$1" = "$3" ] && [ "$2" != "$4" ]
}
/etc/init.d/S99muos-ui stop >/dev/null 2>&1; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1
mkdir -p /userdata/MUOS/port/drastic/backup /userdata/MUOS/port/drastic/savestates
mount -o bind $s/backup /userdata/MUOS/port/drastic/backup; mount -o bind $s/states /userdata/MUOS/port/drastic/savestates
echo performance > $c/scaling_governor; echo $khz > $c/scaling_max_freq; touch /run/muos/perf-capture
cpu() { awk "{print \$14 + \$15}" /proc/$p/stat; }
k=1; for v in "$@"; do
    d=${v%%:*} o=; [ "$v" = "$d" ] || o=$(echo "${v#*:}" | tr , " ")
    if stuck; then echo "sink stuck"; setsid -w /opt/muos/script/init/S80pipewire.sh restart >/dev/null 2>&1 </dev/null; fi
    rm -rf $s/backup/* $s/states/*; l=$s/$k.log
    if [ "$d" = drastic ]; then
        /usr/libexec/muos-drastic "/mnt/mmc/ROMS/NDS/$game" > $l 2>&1 &
    else
        e=/opt/muos/share/emulator/dsperate
        [ "$d" = image ] || ln -sfn "/userdata/MUOS/t2/dsperate/$d" $e
        # the instrumented build (build-dsperate.sh generate) adds its counts here
        [ "$d" != generate ] || export GCOV_PREFIX=/userdata/MUOS/t2/dsperate/gcov
        MUOS_DSPERATE_OPTS="--states $s/states $o" /usr/libexec/muos-dsperate --fresh "/mnt/mmc/ROMS/NDS/$game" > $l 2>&1 &
    fi
    p=$!; sleep "$start"; f= u= h=
    for x in $keys; do case $x in
        s[0-9]*) sleep "${x#s}" ;;
        hold:*) MUOS_PRESS_HOLD=$((steps * 6)) /usr/libexec/muos-press "$x" & ;;
        *) /usr/libexec/muos-press "$x"; sleep 0.3 ;;
    esac; done
    i=0; while [ $i -lt "$steps" ]; do
        kill -0 $p 2>/dev/null || break; a=$(cpu)
        n=$(/run/t2-flipcount 5 | awk "{n++; s += \$2} END {printf \"%.0f\", s / n}"); b=$(cpu); f="$f $n" u="$u $(((b - a) / 5))" h="$h $(($(cat $c/cpuinfo_cur_freq) / 1000))"; i=$((i + 1))
        kill -STOP $p; sleep 0.05; /run/t2-fbgrab $s/g.ppm 2 > /dev/null; kill -CONT $p; gzip -1 < $s/g.ppm > $s/$k-$i.gz
    done
    m=$(awk "/VmHWM/ {print int(\$2 / 1024)}" /proc/$p/status 2>/dev/null)
    echo "$v | fps$f | cpu%$u | MHz$h | $(($(cat /sys/class/thermal/thermal_zone0/temp) / 1000)) C, ${m:-gone} MB"
    [ "$d" = drastic ] || grep -a "fps (" $l | tail -n 1 | cut -c1-150
    kill -TERM $p 2>/dev/null; i=0; while kill -0 $p 2>/dev/null && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done; kill -9 $p 2>/dev/null; p=; k=$((k + 1)); sleep 1
done'
rm -rf "$out/shots"; timeout 60 "$dev" pull /run/nds-ab "$out/shots" > /dev/null ||
    { "$dev" wait 120 > /dev/null; "$dev" pull /run/nds-ab "$out/shots" > /dev/null; }
# one row per variant, one picture per step
python3 - "$out" "$#" "$steps" <<'EOF'
import gzip, io, os, sys
from PIL import Image
out, rows, cols = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
sheet = Image.new("RGB", (cols * 240, rows * 180))
for r in range(rows):
    for c in range(cols):
        f = f"{out}/shots/nds-ab/{r + 1}-{c + 1}.gz"
        if os.path.exists(f):
            sheet.paste(Image.open(io.BytesIO(gzip.open(f).read())).convert("RGB").resize((238, 178)), (c * 240, r * 180))
sheet.save(f"{out}/{os.environ.get('NAME', 'sheet')}.png")
EOF
