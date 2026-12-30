#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# T2 (P3): run one game in a standalone emulator that logs its own speed
# once a second while /run/muos/perf-capture exists (DavStation "davfps",
# both YabaSanshiros "yabafps", DavCast "davcfps") and print the lines of a window.
#   t2-emu-bench.sh CORE SYSTEM DIR FILE PROCESS [STEP...]
#     CORE     ext-davstation, ext-yabasanshiro[-pirry], ext-davcast
#     STEP     sN sleep N s; fN print the speed lines of the next N s;
#              gNAME framebuffer to build/logs/emu-bench/NAME.png; hold:KEY
#              keeps KEY down in the background ($HOLD s, default 15);
#              else a muos-press key
#   FRESH=1    start without the saved state
#   e.g. t2-emu-bench.sh ext-davstation "Sony PlayStation" PSX \
#        "CTR - Crash Team Racing (USA).cue" davstation s6 start s5 f10 g1
# Compare at the same temperature: on the charger the R35S throttles.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
dev=$repo/port/scripts/device.sh
[ $# -ge 5 ] || { sed -n '3,19p' "$0"; exit 2; }
core=$1 system=$2 dir=$3 file=$4 proc=$5; shift 5
out=$repo/build/logs/emu-bench; mkdir -p "$out"
"$dev" push "$repo/build/m7/t2-fbgrab" /run >/dev/null
q() { printf "'%s'" "${1//\'/\'\\\'\'}"; }
steps=; for k in "$@"; do steps="$steps $(q "$k")"; done
"$dev" run "core=$(q "$core") system=$(q "$system") dir=$(q "$dir") file=$(q "$file") proc=$(q "$proc") fresh=${FRESH:-} MUOS_PRESS_HOLD=${HOLD:-15}
export MUOS_PRESS_HOLD PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run
set --$steps"'
P=/usr/libexec/muos-press L=/opt/muos/log/frontend.log; chmod 755 /run/t2-fbgrab
fe() { for p in /proc/[0-9]*; do [ "$(readlink $p/exe)" = /opt/muos/frontend/module/muxfrontend ] && echo ${p#/proc/}; done; }
# a content record written while the menu is away starts later, over the next test
n=0 up=0; while [ $up -lt 5 ]; do
    [ $n -lt 60 ] || { echo "FAIL menu not up"; exit 1; }
    if [ -n "$(fe)" ] && [ ! -e /run/muos/content ]; then up=$((up + 1)); else up=0; fi; sleep 0.3; n=$((n + 1))
done
vol=$(cat /opt/muos/config/settings/general/volume)
trap "rm -f /run/muos/perf-capture; /opt/muos/script/device/audio.sh $vol >/dev/null 2>&1" EXIT
/opt/muos/script/device/audio.sh 10 >/dev/null 2>&1
touch /run/muos/perf-capture; [ -z "$fresh" ] || touch /tmp/ra_no_load; l0=$(wc -l < $L)
printf "%s\n" "${file%.*}" "$core" "$system" 0 0 "$core" /mnt/mmc/ROMS "/$dir" "$file" > /run/muos/content
echo performance > /run/muos/governor; echo explore > /run/muos/action; kill -TERM $(fe)
i=0; until pid=$(pidof $proc); do sleep 0.3; i=$((i + 1)); [ $i -lt 50 ] || { echo "FAIL $proc did not start"; exit 1; }; done
for k in "$@"; do
    case $k in
        s[0-9]*) sleep ${k#s} ;;
        f[0-9]*) a=$(wc -l < $L); sleep ${k#f}; tail -n +$((a + 1)) $L | grep -a "^\(dav\|davc\|yaba\)fps"
            echo "-- $(($(cat /sys/class/thermal/thermal_zone0/temp) / 1000)) C, $(($(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq) / 1000)) MHz" ;;
        # stopped meanwhile: the copy takes longer than a frame, a running one mixes two
        g*) kill -STOP $pid; sleep 0.05; /run/t2-fbgrab /run/muos/bench-${k#g}.ppm >/dev/null; kill -CONT $pid ;;
        hold:*) $P $k & ;;
        sh:*) eval "${k#sh:}" ;;
        *) $P $k; sleep 0.6 ;;
    esac
    [ "$(pidof $proc)" = "$pid" ] || { echo "FAIL $proc gone at step $k"; break; }
done
t0=$(cut -d" " -f1 /proc/uptime); $P fn+start; i=0
while pidof $proc >/dev/null && [ $i -lt 80 ]; do sleep 0.1; i=$((i + 1)); done
echo "quit $t0 -> $(cut -d" " -f1 /proc/uptime)"
sleep 1
tail -n +$((l0 + 1)) $L | grep -a "^muos-\|exit rc=" | cut -c1-160'
for k in "$@"; do
    case $k in s[0-9]*|f[0-9]*|hold:*) continue ;; g*) ;; *) continue ;; esac
    "$dev" run "cat /run/muos/bench-${k#g}.ppm; rm -f /run/muos/bench-${k#g}.ppm" | python3 -c '
import sys, zlib, struct
d = sys.stdin.buffer.read(); h = d.split(b"\n", 3); w, hh = map(int, h[1].split()); p = h[3]
raw = b"".join(b"\0" + p[y * w * 3:(y + 1) * w * 3] for y in range(hh))
c = lambda t, b: struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", w, hh, 8, 2, 0, 0, 0)) + c(b"IDAT", zlib.compress(raw)) + c(b"IEND", b""))' "$out/${k#g}.png"
    echo "$out/${k#g}.png"
done
