#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2: CPU per thread of the running emulator over 10 s (100 % = one core),
# next to a t2-core-ab.sh run (it starts the game; this waits for it).
#   t2-core-threads.sh [DELAY]   DELAY s after the program shows up (default 50)
set -uo pipefail
dev=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/device.sh
"$dev" run "d=${1:-50}"'
exe() { for x in /proc/[0-9]*; do case "$(readlink $x/exe)" in */muxretro) echo ${x#/proc/} ;; esac; done; }
i=0; until p=$(exe); [ -n "$p" ]; do sleep 0.5; i=$((i + 1)); [ $i -lt 200 ] || exit 1; done; p=${p%%[!0-9]*}; sleep $d
s() { for t in /proc/$p/task/*; do awk -v t=${t##*/} "{n = \$0; sub(/^[^(]*\(/, \"\", n); sub(/\).*/, \"\", n); r = \$0; sub(/.*\) /, \"\", r); split(r, f, \" \"); print t, f[12] + f[13], n}" $t/stat; done 2>/dev/null; }
s > /tmp/th0; for i in 1 2 3 4 5; do cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq; sleep 2; done | tr "\n" " "; cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor /sys/class/devfreq/*/cur_freq | tr "\n" " "; echo; s > /tmp/th1
awk "NR == FNR {a[\$1] = \$2; next} {d = (\$2 - a[\$1]) / 10; if (d >= 0.5) {t = \$1; \$1 = \$2 = \"\"; printf \"%5.1f %s\n\", d, \$0; s += d}} END {printf \"%5.1f total\n\", s}" /tmp/th0 /tmp/th1 | sort -rn'
