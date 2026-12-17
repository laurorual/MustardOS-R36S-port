#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2 (M24, decision 80): glmark2-es2-drm on the bench at fixed clocks, the
# same run for libmali (5.10 kbase) and Mesa Panfrost (the -pf trial
# kernel; t2-panfrost-init.sh puts Mesa's environment in /run/muos/
# muos-frontend.pf, sourced here). Stops the UI (it holds the display),
# pins the CPU at 1296 MHz and the GPU at 520 MHz, runs the benchmark
# (p3 MUOS/kernel/glmark2, build-glmark2.sh) off-screen (FBO, no vsync cap) at 640x480, puts the
# clocks back and starts the UI again. Log: build/logs/m24/glmark2-LABEL.log
#   t2-glmark2.sh LABEL [glmark2 options, e.g. -b build:use-vbo=true]
set -euo pipefail
dev=$(dirname "$0")/device.sh
repo=$(cd "$(dirname "$0")/../.." && pwd)
label=${1:?label}; shift
logs=$repo/build/logs/m24; mkdir -p "$logs"
args=$(printf ' %q' "$@")
"$dev" run '
g=/userdata/MUOS/kernel/glmark2/usr
c=/sys/devices/system/cpu/cpu0/cpufreq d=/sys/class/devfreq/ff400000.gpu
/etc/init.d/S99muos-ui stop > /dev/null 2>&1; sleep 2
cmin=$(cat $c/scaling_min_freq) cmax=$(cat $c/scaling_max_freq) gmin=$(cat $d/min_freq)
echo 1296000 > $c/scaling_max_freq; echo 1296000 > $c/scaling_min_freq; echo 520000000 > $d/min_freq
[ ! -f /run/muos/muos-frontend.pf ] || eval "$(sed -n "2,3p" /run/muos/muos-frontend.pf)"
echo "kernel $(uname -r) gpu $(cat $d/cur_freq) cpu $(cat $c/scaling_cur_freq)"
$g/bin/glmark2-es2-drm --data-path $g/share/glmark2 --off-screen'"$args"' 2>&1 | grep -vE "^\s*$" | tail -n 60
echo "$gmin" > $d/min_freq; echo "$cmin" > $c/scaling_min_freq; echo "$cmax" > $c/scaling_max_freq
/etc/init.d/S99muos-ui start > /dev/null 2>&1; echo ui-restarted' > "$logs/glmark2-$label.log" 2>&1
grep -E "^kernel|GL_RENDERER|GL_VERSION|glmark2 Score" "$logs/glmark2-$label.log"
