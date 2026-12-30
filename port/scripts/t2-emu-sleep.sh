#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# T2 (P3): a standalone emulator's round trip through the menu: launch, speed,
# volume bar, one sleep (RTC wake), speed after it, sound running, Fn+Start,
# then launch again and look for the resumed state. Runs detached on the
# device (Wi-Fi goes away in the sleep); the menu's own state files are used,
# so give it a test game.
#   t2-emu-sleep.sh CORE SYSTEM DIR FILE PROCESS [BOOT_SECONDS]
#   e.g. t2-emu-sleep.sh ext-davcast "Sega Dreamcast" DC \
#        "Crazy Taxi (USA) (En,Ja).cue" davcast 25
# Pictures: build/logs/emu-bench/sleep-PROCESS-{bar,wakebar,wake,again}.ppm
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
dev=$repo/port/scripts/device.sh
[ $# -ge 5 ] || { sed -n '3,13p' "$0"; exit 2; }
out=$repo/build/logs/emu-bench; mkdir -p "$out"
"$dev" push "$repo/build/m7/t2-fbgrab" /run >/dev/null
q() { printf "'%s'" "${1//\'/\'\\\'\'}"; }
{ printf 'core=%s system=%s dir=%s file=%s proc=%s boot=%s\n' "$(q "$1")" "$(q "$2")" "$(q "$3")" "$(q "$4")" "$5" "${6:-25}"
cat <<'D'
export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run
taskset -p f $$ > /dev/null; chmod 755 /run/t2-fbgrab
P=/usr/libexec/muos-press L=/opt/muos/log/frontend.log S=/opt/muos/log/suspend.log
fe() { for p in /proc/[0-9]*; do [ "$(readlink $p/exe)" = /opt/muos/frontend/module/muxfrontend ] && echo ${p#/proc/}; done; }
vol=$(cat /opt/muos/config/settings/general/volume); /opt/muos/script/device/audio.sh 10 >/dev/null 2>&1
end() { rm -f /run/muos/perf-capture /run/muos/suspend-test-wake /run/muos/wifi-wake-in-game; /opt/muos/script/device/audio.sh "$vol" >/dev/null 2>&1; echo "$1" > /run/emu-sleep.done; exit; }
start() {
    n=0 up=0; while [ $up -lt 5 ]; do [ $n -lt 90 ] || { echo "FAIL menu not up"; end 1; }
        if [ -n "$(fe)" ] && [ ! -e /run/muos/content ]; then up=$((up + 1)); else up=0; fi; sleep 0.3; n=$((n + 1)); done
    l0=$(wc -l < $L); printf "%s\n" "${file%.*}" "$core" "$system" 0 0 "$core" /mnt/mmc/ROMS "/$dir" "$file" > /run/muos/content
    echo performance > /run/muos/governor; echo explore > /run/muos/action; kill -TERM $(fe)
    i=0; until pid=$(pidof $proc); do sleep 0.3; i=$((i + 1)); [ $i -lt 60 ] || { echo "FAIL $proc did not start"; end 1; }; done
}
speed() { a=$(wc -l < $L); sleep 8; tail -n +$((a + 1)) $L | grep -a "^\(dav\|davc\|yaba\)fps" | cut -d" " -f2 | tr "\n" " "; }
quit() { t0=$(cut -d" " -f1 /proc/uptime); $P fn+start; i=0; while pidof $proc >/dev/null && [ $i -lt 120 ]; do sleep 0.1; i=$((i + 1)); done; echo "quit: $t0 -> $(cut -d" " -f1 /proc/uptime)"; pidof $proc > /dev/null && { echo "FAIL still running"; end 1; }; }
pcm() { awk "/^hw_ptr/ {print \$3}" /proc/asound/card0/pcm0p/sub0/status; }
rm -f /run/muos/swapstat.so # preloaded it hangs Flycast on Vulkan
touch /run/muos/perf-capture; echo 15 > /run/muos/suspend-test-wake; : > /run/muos/wifi-wake-in-game
start; sleep $boot; echo "speed: $(speed)"
$P volup; sleep 0.4; kill -STOP $pid; sleep 0.05; /run/t2-fbgrab /run/muos/sl-bar.ppm >/dev/null; kill -CONT $pid; $P voldown
touch $S; b=$(grep -c "suspend to" $S); w=$(grep -c " resumed" $S); $P power
i=0; while [ "$(grep -c " resumed" $S)" -le "$w" ] && [ $i -lt 90 ]; do sleep 0.3; i=$((i + 1)); done
# the bar must be back right after the wake (round 29)
sleep 2; $P volup; sleep 0.4; kill -STOP $pid; sleep 0.05; /run/t2-fbgrab /run/muos/sl-wakebar.ppm >/dev/null; kill -CONT $pid; $P voldown; sleep 5
[ "$(grep -c "suspend to" $S)" -gt "$b" ] && echo "slept: $(tail -n 1 $S)" || echo "FAIL no sleep"
[ "$(pidof $proc)" = "$pid" ] || { echo "FAIL $proc gone after the sleep"; end 1; }
echo "speed after wake: $(speed)"; h=$(pcm); sleep 1; echo "sound: $(($(pcm) - h)) frames/s"
kill -STOP $pid; sleep 0.05; /run/t2-fbgrab /run/muos/sl-wake.ppm >/dev/null; kill -CONT $pid
quit; start; sleep 12; kill -STOP $pid; sleep 0.05; /run/t2-fbgrab /run/muos/sl-again.ppm >/dev/null; kill -CONT $pid
tail -n +$((l0 + 1)) $L | grep -a -i "resume\|loaded state\|memory card copied"; quit; sleep 2
tail -n 200 $L | grep -a "exit rc=" | tail -n 2; [ -n "$(fe)" ] && echo "menu back"; end 0
D
} | "$dev" run 'cat > /run/emu-sleep.sh; rm -f /run/emu-sleep.done; setsid sh /run/emu-sleep.sh > /run/emu-sleep.log 2>&1 < /dev/null &'
n=0; until "$dev" run '[ -e /run/emu-sleep.done ]' 2>/dev/null; do sleep 5; n=$((n + 1)); [ $n -lt 40 ] || { echo 'FAIL no result'; break; }; done
"$dev" run 'cat /run/emu-sleep.log'
for k in bar wakebar wake again; do "$dev" run "gzip -1c /run/muos/sl-$k.ppm; rm -f /run/muos/sl-$k.ppm" | gunzip > "$out/sleep-$5-$k.ppm" || :; done
