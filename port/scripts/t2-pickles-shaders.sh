#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016,SC2034,SC1091
# M14 T2: upstream's Pickles colour shaders and colour filters
# (opt/muos/share/{shader,filter}) on the bench. Each shader (and then each
# filter) is set in the NES core's Pickles settings file
# (MUOS/pickles/settings/core/fceumm.ini: colour_shader_name /
# colour_filter_name), the game runs SECS seconds with muxretro's frame-time
# capture, and the run reports the presented rate, mean/p95 frame time, the
# hitches and any shader error from muxretro's log. The user's core
# settings file is restored at the end.
#   t2-pickles-shaders.sh [SECS] [shader|filter] [NAME...]
# M16 T3: EXTRA="colour_filter_name = warm_tone" adds a line to every run's
# settings (a shader and a filter together).
# Volume 10 for the run (night rule). Logs in build/logs/m14/pickles/.
set -uo pipefail
dev=port/scripts/device.sh
cd "$(dirname "$0")/../.." || exit 1
# shellcheck source=port/scripts/t2-game.lib.sh
. port/scripts/t2-game.lib.sh
secs=${1:-20}; kind=${2:-shader}; shift 2 || :
out=build/logs/m14/pickles; mkdir -p "$out"
ini=/userdata/MUOS/pickles/settings/core/fceumm.ini
env_pw='export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run'
vol=$(r 'cat /opt/muos/config/settings/general/volume')
r "$env_pw; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1" || :
r "mkdir -p ${ini%/*}; rm -f /run/t2-fceumm.ini; [ ! -e $ini ] || cp -a $ini /run/t2-fceumm.ini"
cleanup() {
    r "rm -f $ini; [ ! -e /run/t2-fceumm.ini ] || mv /run/t2-fceumm.ini $ini" || :
    r "$env_pw; /opt/muos/script/device/audio.sh $vol >/dev/null 2>&1" || :
}
trap cleanup EXIT
case $kind in
    shader) key=colour_shader_name dir=/opt/muos/share/shader ext=frag ;;
    filter) key=colour_filter_name dir=/opt/muos/share/filter ext=ini ;;
    *) echo "kind: shader|filter" >&2; exit 2 ;;
esac
names=("$@")
[ ${#names[@]} -gt 0 ] || mapfile -t names < <(r "cd $dir && ls *.$ext | sed 's/\\.$ext\$//'")
rom=$(game_rom)
printf '%-22s %6s %6s %6s %5s %5s %5s  %s\n' "$kind" hz mean p95 18-25 25-50 50+ errors
for n in "${names[@]}"; do
    r "printf '[settings]\n$key = %s\n%s\n' '$n' '${EXTRA:-}' > $ini"
    log0=$(r 'ls -t /opt/muos/log/*muxretro*.log 2>/dev/null | head -n1; true')
    lines0=$( [ -n "$log0" ] && r "wc -l < '$log0'" || echo 0)
    game_start "$rom" > /dev/null || { echo "$n: start failed"; continue; }
    sleep "$secs"
    r 'cat /run/muos/storage/pickles/performance.csv' > "$out/$kind-$n.csv" 2>/dev/null || :
    logf=$(r 'ls -t /opt/muos/log/*muxretro*.log 2>/dev/null | head -n1; true')
    if [ -n "$logf" ] && [ "$logf" = "$log0" ]; then
        r "tail -n +$((lines0 + 1)) '$logf'" > "$out/$kind-$n.log" 2>/dev/null || :
    elif [ -n "$logf" ]; then
        r "cat '$logf'" > "$out/$kind-$n.log" 2>/dev/null || :
    fi
    game_stop > /dev/null 2>&1
    err=$(grep -i -c -E 'shader.*(fail|error)|compile.*(fail|error)|link.*fail' "$out/$kind-$n.log" 2>/dev/null)
    awk -F, -v n="$n" -v e="${err:-0}" '
        /^frame,/{mean=$4; p95=$7}
        /^observed_present_hz,/{hz=$2}
        /^frame_histogram_18_5_to_25_ms,/{a=$2}
        /^frame_histogram_25_to_50_ms,/{b=$2}
        /^frame_histogram_50_to_250_ms,/{c=$2}
        END{printf "%-22s %6.2f %6.2f %6.2f %5d %5d %5d  %s\n", n, hz, mean, p95, a, b, c, e}' "$out/$kind-$n.csv" 2>/dev/null || echo "$n: no capture"
done
