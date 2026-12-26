#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016
# T2 (M8, M8 T3 3: PSP slow): presented frames/s of the standalone PPSSPP
# from a fixed save state, per settings variant. Launches through the
# frontend content handoff (as t2-game.lib.sh), boots the state
# (/run/muos/ppsspp-state -> muos-ppsspp --state=), frame timing by
# swapstat.so (t2-swapstat.sh build/arm), quits with SIGTERM. The user's
# ppsspp.ini is copied before and put back afterwards; KEY=VALUE arguments
# are set in the copy the run uses (keys are unique in ppsspp.ini). With
# FrameSkip = 0 presented frames = emulated frames (God of War: 30 = full
# speed); CPU MHz and SoC temperature are sampled.
#   t2-psp-fps.sh LABEL [SECS] [KEY=VALUE...]
#   env: T2_PSP_CORE (default ext-ppsspp, the PSP default: PPSSPP 2.0.2;
#        ext-ppsspp-2021 = v1.12.3), T2_CAP (CPU cap kHz), T2_PSP_ROM (default God of War), T2_PSP_STATE (PPSSPP_STATE file),
#        T2_PSP_EMU (the PPSSPPSDL directory, default the image's),
#        T2_PSP_BYKEY=1: v1.12.3 dies (SIGBUS) loading a state from the
#        command line: the state goes to slot 0 for the run (the user's
#        slot 0 kept in /run and put back), the game boots and L3 (Load
#        State) loads it after 30 s
#        T2_PSP_GRAB=1: a screenshot every 5 s (t2-swapstat.sh grab) into
#        build/logs/m8/psp-LABEL-N.png (T2_PSP_FBGRAB=1: fbgrab, Vulkan too)
#        P3: T2_PSP_CORE=ext-davpsp: DavPSP (its memory stick MUOS/port/
#        davpsp: davpsp.ini, DAVPSP_STATE); on an image without it, the
#        ext-ppsspp handoff with T2_PSP_EMU (default /userdata/MUOS/t2/
#        davpsp: davpsp, assets/ and a PPSSPPSDL link to davpsp)
#        M19: T2_PSP_STATE=none (no state: the game's own boot, e.g. the
#        title screen), T2_PSP_BACKEND ("3 (VULKAN)"), T2_PSP_ENV (a device
#        file muos-ppsspp sources: the trial's LD_LIBRARY_PATH and
#        VK_ICD_FILENAMES), T2_FLIPS=1 (count KMS page flips instead of GL
#        swaps: the same measure for GLES and Vulkan)
#        T2_PSP_MASH="y y b": muos-press keys pressed over and over in the
#        window, so that the character acts (a fight, not a standing scene)
#        T2_COOL=65: start below this temperature. "cut" = samples where the
#        thermal governor held the CPU below its cap: not a result then
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
label=${1:?label}; secs=${2:-40}; shift; [ $# -gt 0 ] && shift
logs=$repo/build/logs/m8; mkdir -p "$logs"
rom=${T2_PSP_ROM:-God of War - Chains of Olympus (USA).iso}
state=${T2_PSP_STATE:-/userdata/MUOS/port/ppsspp/PSP/PPSSPP_STATE/UCUS98653_1.00_0.ppst}
# shellcheck disable=SC2034 # t2-game.lib.sh uses it
dev=$(dirname "$0")/device.sh
# shellcheck source=port/scripts/t2-game.lib.sh
. "$(dirname "$0")/t2-game.lib.sh"
ini=/userdata/MUOS/port/ppsspp/PSP/SYSTEM/ppsspp.ini
case ${T2_PSP_CORE:-ext-ppsspp} in
ext-ppsspp) ;;
ext-davpsp) ini=/userdata/MUOS/port/davpsp/PSP/SYSTEM/davpsp.ini
    native=; r 'test -d /opt/muos/share/emulator/davpsp' && native=1
    [ -n "$native" ] || T2_PSP_EMU=${T2_PSP_EMU:-/userdata/MUOS/t2/davpsp}
    # a first run has no ini yet: the keys the runs set, in their sections
    r "[ -s $ini ] || { mkdir -p ${ini%/*} && printf '%s\n' '[Graphics]' 'GraphicsBackend = 3 (VULKAN)' 'FrameSkip = 0' 'AutoFrameSkip = True' > $ini; }" ;;
*) ini=/userdata/MUOS/port/ppsspp-2021/ppsspp/PSP/SYSTEM/ppsspp.ini ;;
esac
[ "$state" = none ] && state=
r "{ [ -z '$state' ] || test -f '$state'; } && test -f '/userdata/ROMS/PSP/$rom'" || fail "missing state or ROM"
# volume 10 for the run (T2 rule); T2_CAP: CPU cap in kHz for the run
env_pw='export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run'
vol=$(r 'cat /opt/muos/config/settings/general/volume') capwas=$(r 'cat /opt/muos/config/danger/cpu_max')
r "$env_pw; /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1" || :
[ -z "${T2_CAP:-}" ] || r "echo $T2_CAP > /opt/muos/config/danger/cpu_max"
trap 'r "${trap_slot:-} cp -a /run/t2-ppsspp.ini.user $ini 2>/dev/null; rm -f /run/muos/ppsspp-state /run/muos/ppsspp-emu /run/muos/ppsspp-2021-emu /run/muos/ppsspp-backend /run/muos/ppsspp-env /run/swapstat-flips /run/muos/perf-capture; echo $capwas > /opt/muos/config/danger/cpu_max; $env_pw; /opt/muos/script/device/audio.sh $vol >/dev/null 2>&1" || :' EXIT
for kv in "$@"; do printf 's|^%s = .*|%s = %s|\n' "${kv%%=*}" "${kv%%=*}" "${kv#*=}"; done |
    r "cat > /run/t2-ppsspp.sed; cp -a $ini /run/t2-ppsspp.ini.user; sed -i -f /run/t2-ppsspp.sed $ini"
stick=/userdata/MUOS/port/ppsspp sdir=PPSSPP_STATE
case ${T2_PSP_CORE:-ext-ppsspp} in ext-ppsspp) ;; ext-davpsp) stick=/userdata/MUOS/port/davpsp sdir=DAVPSP_STATE ;;
*) stick=/userdata/MUOS/port/ppsspp-2021/ppsspp ;; esac
slot=$stick/PSP/$sdir/UCUS98653_1.00_0.ppst
if [ -n "${T2_PSP_BYKEY:-}" ]; then
    r "cp -a '$slot' /run/t2-slot0.ppst && cp '$state' '$slot'" || fail "slot 0 swap"
    trap_slot="cp -a /run/t2-slot0.ppst '$slot';"
elif [ -n "$state" ]; then
    r "printf '%s\n' '$state' > /run/muos/ppsspp-state"
fi
r " rm -f /run/muos/ppsspp-2021-emu; ${T2_PSP_EMU:+echo '$T2_PSP_EMU' > /run/muos/ppsspp-emu;} ${T2_PSP_BACKEND:+echo '$T2_PSP_BACKEND' > /run/muos/ppsspp-backend;} ${T2_PSP_ENV:+cp '$T2_PSP_ENV' /run/muos/ppsspp-env;} rm -f /run/swapstat-flips; ${T2_FLIPS:+touch /run/swapstat-flips;} echo 1 > /dev/null"
"$(dirname "$0")/t2-swapstat.sh" arm
[ -z "${T2_COOL:-}" ] || r "i=0; while [ \$(cat /sys/class/thermal/thermal_zone0/temp) -gt ${T2_COOL}000 ] && [ \$i -lt 60 ]; do sleep 1; i=\$((i+1)); done"
wait_module muxlaunch 5 || { for _ in 1 2 3; do r "/usr/libexec/muos-press b"; sleep 2; done; wait_module muxlaunch 10 || fail "not at launcher"; }
core=${T2_PSP_CORE:-ext-ppsspp}; [ "$core" != ext-davpsp ] || [ -n "${native:-}" ] || core=ext-ppsspp
r 'printf "%s\n" "t2" '"$core"' "Sony PlayStation Portable" 0 0 '"$core"' /mnt/mmc/ROMS /PSP "'"$rom"'" > /run/muos/content
   echo performance > /run/muos/governor; echo explore > /run/muos/action
   '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
for _ in $(seq 1 20); do r 'pidof PPSSPPSDL >/dev/null' && break; sleep 1; done
r 'pidof PPSSPPSDL >/dev/null' || fail "PPSSPP did not start"
if [ -n "${T2_PSP_BYKEY:-}" ]; then sleep 30; r '/usr/libexec/muos-press l3'; fi
sleep 15  # boot + state load (the report skips the first 15 s of swaps)
: > "$logs/psp-$label.samples"
[ -z "${T2_PSP_MASH:-}" ] || r "( e=\$((\$(cut -d. -f1 /proc/uptime) + $secs + 4)); while [ \$(cut -d. -f1 /proc/uptime) -lt \$e ] && pidof PPSSPPSDL >/dev/null; do /usr/libexec/muos-press $T2_PSP_MASH; done ) > /dev/null 2>&1 < /dev/null &"
for i in $(seq 1 $((secs / 5))); do
    sleep 5
    [ -z "${T2_PSP_GRAB:-}" ] || "$(dirname "$0")/t2-swapstat.sh" grab "$logs/psp-$label-$i.png" >/dev/null || :
    [ -z "${T2_PSP_FBGRAB:-}" ] || "$(dirname "$0")/t2-swapstat.sh" fbgrab "$logs/psp-$label-$i.png" >/dev/null 2>&1 || :
    r 'echo "$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq) $(cat /sys/class/thermal/thermal_zone0/temp) $(cat /sys/class/devfreq/dmc/cur_freq) $(cat /sys/class/devfreq/ff400000.gpu/cur_freq) $(( $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq) < $(cat /opt/muos/config/danger/cpu_max) ))"' >> "$logs/psp-$label.samples"
done
rep=$("$(dirname "$0")/t2-swapstat.sh" report $(( ${T2_PSP_BYKEY:+30} + 15 )))
r 'cp /run/swapstat.log /run/t2-psp-swap.log; kill -TERM $(pidof PPSSPPSDL) 2>/dev/null; rm -f /run/muos/ppsspp-state /run/muos/ppsspp-emu /run/muos/ppsspp-2021-emu /run/muos/ppsspp-backend /run/muos/ppsspp-env /run/swapstat-flips /run/muos/perf-capture'
sleep 4
wait_module muxplore 20 || :
for _ in 1 2 3; do [ "$(module)" = muxlaunch ] && break; r '/usr/libexec/muos-press b'; sleep 2; done
hw=$(awk '{m+=$1; if ($2>t) t=$2; d=$3; g=$4; c+=$5; n++} END {if (n) printf "cpu %.0f MHz, max %.1f C, ddr %d MHz, gpu %d MHz, cut %d/%d", m/n/1000, t/1000, d/1e6, g/1e6, c, n}' "$logs/psp-$label.samples")
line="$(date -u +%FT%TZ) psp $label [$*]: $rep; $hw"
echo "$line" | tee -a "$logs/psp-fps.log"
