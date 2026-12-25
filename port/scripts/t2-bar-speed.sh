#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# T2 (v1.3.3): does the volume/brightness bar slow a standalone emulator
# down? Its own speed log without the bar, with the volume and the
# brightness keys in use, and without again; then a picture of the bar.
# Resumes the game's last state and kills the emulator (no state written).
# A still picture is a paused game (the user, 2026-12-24): Start is pressed
# then, and the run fails unless the picture moves before and after.
#   t2-bar-speed.sh CORE SYSTEM DIR FILE PROCESS [BOOT_SECONDS] [LIB]
#   LIB: a muos-levelbar.so to try, mounted over the image's until a reboot;
#   "image": back to the image's
#   KEYS="a a r2:9" in the environment: keys pressed first, 2.5 s apart
#   (KEY:N: N s after it), to get from a menu into the game
# Picture: build/logs/emu-bench/bar-PROCESS.ppm (look at it: in the game?)
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
dev=$repo/port/scripts/device.sh
[ $# -ge 5 ] || { sed -n '4,18p' "$0"; exit 2; }
out=$repo/build/logs/emu-bench; mkdir -p "$out"
"$dev" push "$repo/build/m7/t2-fbgrab" /run > /dev/null
if [ "${7:-}" = image ]; then
    "$dev" run 'umount /usr/lib/muos-levelbar.so 2>/dev/null; ! grep -q levelbar /proc/mounts'
elif [ -n "${7:-}" ]; then
    "$dev" run 'cat > /run/lb.new; umount /usr/lib/muos-levelbar.so 2>/dev/null; mv /run/lb.new /run/lb.so; chmod 755 /run/lb.so; mount --bind /run/lb.so /usr/lib/muos-levelbar.so' < "$7"
fi
q() { printf "'%s'" "${1//\'/\'\\\'\'}"; }
{ printf 'core=%s system=%s dir=%s file=%s proc=%s boot=%s keys=%s\n' "$(q "$1")" "$(q "$2")" "$(q "$3")" "$(q "$4")" "$5" "${6:-15}" "$(q "${KEYS:-}")"
cat <<'D'
L=/opt/muos/log/frontend.log C=/opt/muos/config/settings/general A=/opt/muos/script/device/audio.sh B=/opt/muos/script/device/bright.sh
vol=$(cat $C/volume) br=$(cat $C/brightness); touch /run/muos/perf-capture; chmod 755 /run/t2-fbgrab
$A 10 > /dev/null 2>&1
printf "%s\n" "${file%.*}" "$core" "$system" 0 0 "$core" /mnt/mmc/ROMS "/$dir" "$file" > /run/muos/content
echo performance > /run/muos/governor; echo explore > /run/muos/action; kill -TERM $(pidof muxfrontend)
i=0; until p=$(pidof $proc); do sleep 0.3; i=$((i + 1)); [ $i -lt 40 ] || { echo "FAIL $proc did not start"; exit 1; }; done; sleep $boot
phase() { # LABEL COMMAND: ~4 s of it, ~3 key steps a second
    a=$(wc -l < $L); n=0; while [ $n -lt 13 ]; do $2; sleep 0.25; n=$((n + 1)); done
    echo "$1: $(tail -n +$((a + 1)) $L | grep -a "^\(dav\|davc\|yaba\)fps" | cut -d" " -f2 | tr "\n" " ")"; }
none() { :; }
moves() { # more than 3 % of the bytes change within 0.7 s
    /run/t2-fbgrab /run/m1.ppm > /dev/null; sleep 0.7; /run/t2-fbgrab /run/m2.ppm > /dev/null
    d=$(cmp -l /run/m1.ppm /run/m2.ppm | wc -l); rm -f /run/m1.ppm /run/m2.ppm; echo "picture: $d bytes changed"; [ "$d" -gt 27000 ]; }
for k in $keys; do w=2.5; case $k in *:*) w=${k#*:} k=${k%:*} ;; esac; /usr/libexec/muos-press "$k"; sleep "$w"; done
moves || { echo "still: Start"; /usr/libexec/muos-press start; sleep 1.5; moves || echo "FAIL still paused"; }
sleep 1
step() { if [ $((n % 2)) = 0 ]; then $1 U; else $1 D; fi > /dev/null 2>&1; }
volume() { step $A; }; bright() { step $B; }
phase "no bar" none; phase "volume" volume
sleep 2; phase "brightness" bright; sleep 2; phase "no bar" none
moves || echo "FAIL paused at the end"
$A U > /dev/null 2>&1; sleep 0.4; kill -STOP $p; sleep 0.05; /run/t2-fbgrab /run/bar.ppm > /dev/null; kill -CONT $p
[ "$(pidof $proc)" = "$p" ] && echo "still running" || echo "FAIL $proc ended"
kill -9 $p; rm -f /run/muos/perf-capture; $A "$vol" > /dev/null 2>&1; $B "$br" > /dev/null 2>&1
D
} | "$dev" run sh
"$dev" run 'gzip -1c /run/bar.ppm; rm -f /run/bar.ppm' | gunzip > "$out/bar-$5.ppm"
