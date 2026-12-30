#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# T2 (v1.3.3): WirePlumber ends by itself now and then; muos-headphone must
# start it again, in the menu and in a muxretro game, at the same volume; in
# a standalone it must wait for the menu (an ALSA client relinks without end,
# SDL3 drops its stream). Also a normal S80 restart, which must be left
# alone. About 1 minute.
#   t2-wireplumber.sh CORE SYSTEM DIR FILE PROCESS [BOOT_SECONDS]
set -euo pipefail
dev=$(dirname "$0")/device.sh
[ $# -ge 5 ] || { sed -n '4,10p' "$0"; exit 2; }
q() { printf "'%s'" "${1//\'/\'\\\'\'}"; }
{ printf 'core=%s system=%s dir=%s file=%s proc=%s boot=%s\n' "$(q "$1")" "$(q "$2")" "$(q "$3")" "$(q "$4")" "$5" "${6:-15}"
cat <<'D'
export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run
H=/opt/muos/log/headphone.log s=/proc/asound/card0/pcm0p/sub0/status bad=0
fe() { for p in /proc/[0-9]*; do [ "$(readlink $p/exe)" = /opt/muos/frontend/module/muxfrontend ] && echo ${p#/proc/}; done; }
pcm() { awk '/^hw_ptr/ {print $3}' $s; }
gone() { grep -c "is gone" $H; }
ok() { if [ "$2" = 1 ]; then echo "PASS $1"; else echo "FAIL $1"; bad=1; fi; }
reg() { i2cget -f -y 0 0x20 "$1" b; }
sound() { # LABEL: a sink at the set level, open path, samples moving, and the
    # codec really playing: 0x15 its clocks, 0x39/0x3a the gain in effect
    # (ff = silent; PipeWire and hw_ptr look healthy then too)
    v=$(timeout 2 wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>&1 | head -n 1); path=$(amixer -c0 cget name="Playback Path" | sed -n "s/.*: values=//p")
    a=$(pcm); sleep 2; b=$(pcm); r=$(( (${b:-0} - ${a:-0}) / 2 )); c="$(reg 0x15) $(reg 0x39) $(reg 0x3a)"
    echo "$1: $v path=$path $r frames/s codec $c"; [ "$v" = "Volume: 0.10" ] && [ "$path" = 3 ] && [ $r -gt 40000 ] && case "$c" in 0x?f\ 0x0a\ 0x0a) ;; *) false ;; esac && ok "$1" 1 || ok "$1" 0
}
vol=$(cat /opt/muos/config/settings/general/volume); /opt/muos/script/device/audio.sh 10 > /dev/null 2>&1
sound "menu before"
g=$(gone); kill -KILL $(pidof wireplumber); sleep 7; sound "menu after"; ok "one restart" $(( $(gone) == g + 1 ))
g=$(gone); setsid -w /opt/muos/script/init/S80pipewire.sh restart > /dev/null 2>&1 < /dev/null
amixer -q -c 0 cset name="DAC Playback Volume" 245,245 # as muos-frontend's pw_restart
sleep 5
ok "S80 restart left alone" $(( $(gone) == g )); set -- $(pidof wireplumber); ok "one WirePlumber" $(( $# == 1 ))
/opt/muos/script/device/audio.sh 10 > /dev/null 2>&1
printf "%s\n" "${file%.*}" "$core" "$system" 0 0 "$core" /mnt/mmc/ROMS "/$dir" "$file" > /run/muos/content
echo performance > /run/muos/governor; echo explore > /run/muos/action; kill -TERM $(fe)
i=0; until pid=$(pidof $proc); do sleep 0.3; i=$((i + 1)); [ $i -lt 60 ] || break; done; sleep $boot
sound "game before"; g=$(gone); kill -KILL $(pidof wireplumber); sleep 7
if [ "$proc" = muxretro ]; then sound "game after"; ok "one restart in the game" $(( $(gone) == g + 1 ))
else ok "left alone in the standalone" $(( $(gone) == g )); ok "output open" $([ "$(amixer -c0 cget name="Playback Path" | sed -n "s/.*: values=//p")" = 3 ] && echo 1 || echo 0); fi
ok "game still running" $([ -n "$pid" ] && [ "$(pidof $proc)" = "$pid" ] && echo 1 || echo 0)
/usr/libexec/muos-press fn+start; i=0; while pidof $proc > /dev/null && [ $i -lt 100 ]; do sleep 0.1; i=$((i + 1)); done; sleep 9
sound "menu at the end"; ok "restarts in all" $(( $(gone) == g + 1 )); /opt/muos/script/device/audio.sh "$vol" > /dev/null 2>&1
echo "volume back: $(wpctl get-volume @DEFAULT_AUDIO_SINK@)"; tail -n 4 $H; exit $bad
D
} | "$dev" run sh
