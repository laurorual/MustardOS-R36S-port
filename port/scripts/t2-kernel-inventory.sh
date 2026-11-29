#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M19 (P2 measurement): what the running kernel gives the port, for a
# side-by-side of 4.4 and a trial kernel: release and boot slot, boot time
# to the menu, dmesg errors, display mode, GPU (kbase version, devfreq),
# CPU OPPs, audio cards, input devices, battery/charger nodes, Wi-Fi,
# memory, the frontend's state.
#   t2-kernel-inventory.sh NAME   -> build/logs/m19/inventory-NAME.txt
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
out=build/logs/m19; mkdir -p "$out"
f=$out/inventory-${1:?name}.txt
port/scripts/device.sh run '
sec() { echo; echo "== $1"; }
sec kernel; uname -r; uname -v; grep -o "muos_slot=[a-z]*" /proc/cmdline
sec uptime; cut -d" " -f1 /proc/uptime; cat /run/muos/first_paint 2>/dev/null
sec dmesg-errors; dmesg | grep -ciE "error|fail|timeout"; dmesg | grep -iE "error|fail|timeout" | grep -v "loglevel" | head -n 25
sec display; for c in /sys/class/drm/card*-*; do echo "${c##*/} $(cat $c/status 2>/dev/null) $(head -n1 $c/modes 2>/dev/null)"; done
sec gpu; dmesg | grep -iE "mali|kbase|bifrost" | head -n 8; d=$(ls -d /sys/class/devfreq/*gpu* 2>/dev/null | head -n1); [ -n "$d" ] && echo "$d: $(cat $d/available_frequencies 2>/dev/null) gov=$(cat $d/governor 2>/dev/null) cur=$(cat $d/cur_freq 2>/dev/null)"
sec dmc; for d in /sys/class/devfreq/*; do echo "${d##*/} $(cat $d/governor 2>/dev/null) $(cat $d/cur_freq 2>/dev/null)"; done
sec cpu; cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_frequencies 2>/dev/null; cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null; cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null
sec audio; cat /proc/asound/cards 2>/dev/null
sec input; for n in /sys/class/input/event*; do echo "${n##*/} $(cat $n/device/name)"; done
sec power; for p in /sys/class/power_supply/*; do echo "${p##*/}: $(ls $p | tr "\n" " ")"; done; b=/sys/class/power_supply/battery; echo "cap=$(cat $b/capacity 2>/dev/null) mv=$(( $(cat $b/voltage_now 2>/dev/null || echo 0) / 1000 )) ma=$(( $(cat $b/current_now 2>/dev/null || echo 0) / 1000 )) status=$(cat $b/status 2>/dev/null) full=$(cat $b/charge_full 2>/dev/null)"
sec wifi; lsmod 2>/dev/null | head -n 12; ip -4 addr show wlan0 2>/dev/null | grep inet
sec memory; grep -E "MemTotal|MemAvailable" /proc/meminfo
sec frontend; for p in muxfrontend muxlaunch muinput mubattery pipewire; do printf "%s=%s " $p "$(pidof $p | wc -w)"; done; echo; tail -n 5 /opt/muos/log/frontend.log 2>/dev/null
sec zram-swap; cat /proc/swaps
' > "$f" 2>&1
echo "wrote $f ($(wc -l < "$f") lines)"
