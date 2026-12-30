#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# T2 (decision 95): one game on several cores from power-on, launched as the
# menu does, with the same key presses. In 5 s steps: frames on the panel
# (t2-flipcount), CPU time of the emulator (100 % = one core) and, for
# libretro cores, audio frames and new pictures per second (t2-coremeter:
# audio against the core's own rate = the game's real speed).
#   t2-core-ab.sh DIR SYSTEM START STEPS GAME VARIANT...
#     DIR SYSTEM  ROM folder and its coredb system ("N64" "Nintendo N64")
#     START    seconds from the launch to the first key; STEPS 5-s steps
#     VARIANT  CORE[:option=value[,...]]: mupen64plus_next, arq_n64 (a core of
#              the image or in p3 MUOS/port/core) or ext-mupen64plus-rice
#   KEYS     muos-press keys after START, before the steps: "start s2 a
#            hold:a" (sN = N s; hold: until the last step)
#   GOV      the CPU governor (default performance)
# The screen after every step goes into build/logs/cores/${NAME:-sheet}.png (a
# row per variant): look at it, a menu, title or paused game is not a
# measurement. The emulator is killed at the end: no state is written; new
# files of the game below MUOS/pickles are removed.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
dev=$repo/port/scripts/device.sh
[ $# -ge 6 ] || { sed -n '4,22p' "$0"; exit 2; }
dir=$1 system=$2 start=$3 steps=$4 game=$5; shift 5
q() { printf "'%s'" "${1//\'/\'\\\'\'}"; }
out=$repo/build/logs/cores; mkdir -p "$out"
for f in "$repo/build/m7/t2-fbgrab" "$repo/build/m7/t2-flipcount" "$repo/build/m8e/coremeter.so"; do "$dev" push "$f" /run >/dev/null; done
vars=; for v in "$@"; do vars="$vars $(q "$v")"; done
"$dev" run "start=$start steps=$steps dir=$(q "$dir") system=$(q "$system") game=$(q "$game") keys=$(q "${KEYS:-}") gov=${GOV:-performance}
set --$vars"'
taskset -p f $$ > /dev/null; chmod 755 /run/t2-fbgrab /run/t2-flipcount; export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run
pk=/userdata/MUOS/pickles s=/run/core-ab n=${game%.*} P=/usr/libexec/muos-press; rm -rf $s; mkdir -p $s
vol=$(cat /opt/muos/config/settings/general/volume); find $pk -type f | sort > $s/before; cp -a $pk/resume.ini $s/ 2>/dev/null
exe() { for x in /proc/[0-9]*; do case "$(readlink $x/exe)" in $1) echo ${x#/proc/} ;; esac; done; }
opt= p= sa=$pk/state/mupen64plus_sa/$dir/$n/autosave.st
[ ! -e "$sa" ] || mv "$sa" "$sa.t2" # it has no fresh start of its own
fin() {
    [ -z "$p" ] || kill -9 $p 2>/dev/null
    rm -f /run/muos/perf-capture /run/muos/coremeter.so; [ -z "$opt" ] || rm -f "$opt"
    [ ! -e "$sa.t2" ] || mv -f "$sa.t2" "$sa"
    find $pk -type f | grep -vxFf $s/before | grep -F "$n" | while read -r x; do rm -f "$x"; done
    [ ! -e $s/resume.ini ] || cp -a $s/resume.ini $pk/; /opt/muos/script/device/audio.sh "$vol" >/dev/null 2>&1
}
trap fin EXIT
menu() { i=0 up=0; while [ $up -lt 5 ]; do [ $i -lt 90 ] || { echo "FAIL menu not up"; exit 1; }
    if [ -n "$(exe /opt/muos/frontend/module/muxfrontend)" ] && [ ! -e /run/muos/content ]; then up=$((up + 1)); else up=0; fi; sleep 0.3; i=$((i + 1)); done; }
cpu() { awk "{print \$14 + \$15}" /proc/$p/stat; }
k=1; for v in "$@"; do
    l=mu-x c=${v%%:*} o=; [ "$v" = "$c" ] || o=${v#*:}; opt=
    case $c in ext-*) a=$c l=$c m=${c#ext-} m="*/${m%%-*}/*" ;; *) a=${c}_libretro.so m=/opt/muos/frontend/module/muxretro ;; esac
    menu; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1
    if [ -n "$o" ]; then
        opt=$pk/coreopt/core/$c.ini; [ ! -e "$opt" ] || { echo "$opt exists: the variant options are not used"; opt=; }
        [ -z "$opt" ] || { mkdir -p "${opt%/*}"; { echo "[options]"; echo "$o" | tr , "\n"; } > "$opt"; }
    fi
    cp /run/coremeter.so /run/muos/; touch /run/muos/perf-capture /tmp/ra_no_load; rm -f /run/coremeter.log
    printf "%s\n" "$n" "$a" "$system" 0 0 "$l" /mnt/mmc/ROMS "/$dir" "$game" > /run/muos/content
    echo "$gov" > /run/muos/governor; echo explore > /run/muos/action; kill -TERM $(exe /opt/muos/frontend/module/muxfrontend)
    i=0; until p=$(exe "$m"); [ -n "$p" ]; do sleep 0.3; i=$((i + 1)); [ $i -lt 50 ] || { echo "$v did not start (or was not recognised)"; /usr/libexec/muos-press fn+start; break; }; done
    [ -n "$p" ] || continue
    p=${p%%[!0-9]*}; sleep "$start"
    for x in $keys; do case $x in
        s[0-9]*) sleep "${x#s}" ;;
        hold:*) MUOS_PRESS_HOLD=$((steps * 6)) $P "$x" & ;;
        *) $P "$x"; sleep 0.3 ;;
    esac; done
    f= u= r=; i=0; while [ $i -lt "$steps" ]; do
        kill -0 $p 2>/dev/null || break; b=$(cpu); : > /run/coremeter.log
        y=$(/run/t2-flipcount 5 | awk "{n++; s += \$2} END {printf \"%.0f\", s / n}"); f="$f $y" u="$u $((($(cpu) - b) / 5))"; i=$((i + 1))
        r="$r $(awk "{n++; a += \$2; w += \$3} END {if (n) printf \"%d/%.0f\", a / n, w / n; else printf \"-\"}" /run/coremeter.log)"
        kill -STOP $p; sleep 0.05; /run/t2-fbgrab $s/g.ppm 2 > /dev/null; kill -CONT $p; gzip -1 < $s/g.ppm > $s/$k-$i.gz
    done
    w=$(awk "/VmHWM/ {print int(\$2 / 1024)}" /proc/$p/status 2>/dev/null)
    echo "$v | flips$f | cpu%$u | audio/new$r | $(($(cat /sys/class/thermal/thermal_zone0/temp) / 1000)) C, ${w:-gone} MB"
    kill -9 $p 2>/dev/null; p=; [ -z "$opt" ] || rm -f "$opt"; k=$((k + 1)); sleep 2
done; menu' || echo "device side failed: rc=$?"
rm -rf "$out/shots"; timeout 60 "$dev" pull /run/core-ab "$out/shots" > /dev/null ||
    { "$dev" wait 120 > /dev/null; "$dev" pull /run/core-ab "$out/shots" > /dev/null; }
python3 - "$out" "$#" "$steps" "${NAME:-sheet}" <<'EOF'
import gzip, io, os, sys
from PIL import Image
out, rows, cols, name = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
sheet = Image.new("RGB", (cols * 240, rows * 180))
for r in range(rows):
    for c in range(cols):
        f = f"{out}/shots/core-ab/{r + 1}-{c + 1}.gz"
        if os.path.exists(f):
            sheet.paste(Image.open(io.BytesIO(gzip.open(f).read())).convert("RGB").resize((238, 178)), (c * 240, r * 180))
sheet.save(f"{out}/{name}.png")
EOF
