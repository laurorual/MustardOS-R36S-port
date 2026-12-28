#!/bin/sh
# SPDX-License-Identifier: MIT
# Test fix 3 for GitHub issues #11 and #13 (MustardOS R36S port v1.3.4.1):
# volume buttons and sticks of the clone models on the 5.10 kernel.
#
# User Init Script: copy it and the issue13-clone-input-3 folder to MUOS/init (a name
# of its own: over the folder of an earlier test, a program could stay the old one).
# At each start it puts a corrected muinput (the controls' program) over the
# system's one, in memory only (a bind mount: gone at power-off, nothing in
# the system is written), and starts it with the clones' profile. Then it
# writes what the sticks and volume buttons send to MUOS/log/clone-input.log
# for five minutes.
# To remove: delete both (or turn User Init Scripts off) and restart.
export PATH=/opt/muos/frontend:/opt/muos/bin:/usr/sbin:/usr/bin:/sbin:/bin
src=$(dirname "$0")/issue13-clone-input-3
run=/run/muos/issue13-clone-input
bin=/opt/muos/frontend/muinput
core=/run/muos/core
log=/userdata/MUOS/log/clone-input.log
old=@OLD@ new=@NEW@
say() { echo "$(cut -d' ' -f1 /proc/uptime) $*" >> "$log"; }
sum() { sha256sum "$1" 2>/dev/null | cut -d' ' -f1; }
have() { grep -q "^N: Name=\"$1\"\$" /proc/bus/input/devices; }
running() { p=$(cat "$core/input.pid" 2>/dev/null) && [ -n "$p" ] && kill -0 "$p" 2>/dev/null; }
stop_input() {
    start-stop-daemon -K -p "$core/input.pid" > /dev/null 2>&1
    n=0; while running && [ "$n" -lt 30 ]; do sleep 0.1; n=$((n + 1)); done
    ! running || kill -9 "$p"
    rm -f "$core/input.pid"
}
# muinput keeps the physical pad under its profile's name in /dev/muinput:
# hand it over to the other profile, or the new one finds no pad at all.
hand_over() { # FROM TO
    for k in source joystick; do
        [ ! -e "/dev/muinput/$1-$k" ] || mv "/dev/muinput/$1-$k" "/dev/muinput/$2-$k"
    done
}
opened() { # the physical pad and an event device (the volume keys) are open
    l=$(for f in "/proc/$p/fd"/*; do readlink "$f"; done 2>/dev/null)
    case $l in *"/dev/muinput/$1-source"*) ;; *) return 1 ;; esac
    case $l in */dev/input/event*) ;; *) [ "$1" = rk-r35s-p0 ] ;; esac
}
start_input() { # PROFILE: as S95muos-core does
    start-stop-daemon -S -b -m -p "$core/input.pid" -x "$bin" -- --device "$1" --foreground --rumble-strength 0
    n=0; while [ "$n" -lt 50 ]; do ! have muOS-Keys || ! running || ! opened "$1" || return 0; sleep 0.1; n=$((n + 1)); done
    return 1
}
# G2_B4 enables the sticks on the "Variant 2 Panel 1" models, but starts as
# the debug port's output (UART2 TX, high = sticks off): give it back
hex() { od -An -tx1 "$1" 2>/dev/null | tr -d ' \n'; }
stick_pin() {
    dt=${T2_DT:-/proc/device-tree}
    [ "$(hex "$dt/odroidgo3-joypad/amux-en-gpios")" = "$(hex "$dt/pinctrl/gpio2@ff260000/phandle")0000000c00000001" ] || return 0
    m=$(($(devmem 0xff14002c 32) & 15))
    [ "$m" = 0 ] || devmem 0xff14002c 32 0x000f0000
    say "stick enable pin: function $m, now $(($(devmem 0xff14002c 32) & 15))"
    # the driver took the sticks' centres while they were off: take them again
    cal=$(ls /sys/devices/platform/odroidgo3-joypad/adc_cal /sys/devices/platform/*/odroidgo3-joypad/adc_cal 2>/dev/null | head -n 1)
    [ -n "$cal" ] || { say 'no adc_cal'; return 0; }
    say "centres before: $(tr '\n' ' ' < "$cal")"
    sleep 0.1; echo 1 > "$cal"
    say "centres now: $(tr '\n' ' ' < "$cal")"
}
mkdir -p "$run" "${log%/*}" || exit 1
: > "$log"
say "kernel $(uname -r), model $(tr '\000' ' ' < /proc/device-tree/model 2>/dev/null)"
sed -n 's/^N: Name=/  input /p' /proc/bus/input/devices >> "$log"
if have odroidgo3-keys || ! have muos-adc-keys; then
    say 'not a clone on the 5.10 kernel: nothing changed'
elif [ "$(sum "$bin")" = "$new" ]; then
    say 'already active'
elif [ "$(sum "$bin")" != "$old" ]; then
    say 'not v1.3.4.1: nothing changed'; exit 0
elif ! cp "$src/muinput" "$run/muinput" 2>/dev/null || [ "$(sum "$run/muinput")" != "$new" ]; then
    say "muinput is missing or incomplete: nothing changed ($(wc -c < "$src/muinput" 2>/dev/null) bytes, $(sum "$src/muinput" | cut -c1-12))"
    ls -la "$src" >> "$log" 2>&1; exit 1
else
    chmod 755 "$run/muinput"
    stop_input
    stick_pin
    hand_over rk-r35s-p0 rk-r35s-clone510
    if mount --bind "$run/muinput" "$bin" && start_input rk-r35s-clone510; then
        say 'test version active'
    else
        say 'the test version did not start: back to the original'
        stop_input; umount "$bin" 2>/dev/null
        hand_over rk-r35s-clone510 rk-r35s-p0
        start_input rk-r35s-p0 || say 'the original did not start'
    fi
    /etc/init.d/S96muos-input-ready stop > /dev/null 2>&1
    /etc/init.d/S96muos-input-ready start > /dev/null 2>&1 || say 'input-ready failed'
fi
# what the controls send (numbers only), from a copy outside the card
if cp "$src/monitor.py" "$run/monitor.py" 2>/dev/null; then
    cd / && exec python3 -I "$run/monitor.py" "$log"
fi
