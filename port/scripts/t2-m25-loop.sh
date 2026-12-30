#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# M25 T2: what muos-frontend does around a game since 2612: the user's hook
# scripts, the launch splash, the performance level, Pickles' system name,
# and back to the menu's own level. ~40 s. The picture of the splash goes to
# build/logs/shots/m25-splash.png: look at it.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd); dev=$repo/port/scripts/device.sh
# shellcheck source=port/scripts/t2-game.lib.sh
. "$repo/port/scripts/t2-game.lib.sh"
bad=0; check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: '$2', expected '$3'"; bad=1; fi; }
"$dev" push "$repo/build/m7/t2-fbgrab" /run > /dev/null
r 'chmod 755 /run/t2-fbgrab; rm -f /run/hook.out; cat /opt/muos/config/settings/advanced/user_init > /run/user_init.keep
for e in content_start content_finish; do d=/userdata/MUOS/hook/$e; mkdir -p $d
printf "%s\n" "echo \$MUOS_HOOK_EVENT \"\$1\" \$4 >> /run/hook.out" > $d/t2-m25.sh; done; echo 1 > /opt/muos/config/settings/advanced/user_init'
restore() { r 'rm -f /userdata/MUOS/hook/content_*/t2-m25.sh /run/hook.out; cat /run/user_init.keep > /opt/muos/config/settings/advanced/user_init'; }
trap restore EXIT
rom=$(game_rom)
r 'img=/opt/muos/share/theme/MustardOS/640x480/preview.png; printf "%s\n1\n4\n" $img > /run/splash.want
( n=0; while [ $n -lt 300 ]; do [ -s /run/muos/content ] && { cp /run/splash.want /run/muos/splash; break; }; n=$((n+1)); usleep 100000; done
  sleep 2; /run/t2-fbgrab /run/splash.ppm 2 ) > /dev/null 2>&1 &'
game_gov=balanced game_start "$rom" NES
sleep 6
"$dev" pull /run/splash.ppm "$repo/build/logs/shots" > /dev/null && magick "$repo/build/logs/shots/splash.ppm" "$repo/build/logs/shots/m25-splash.png" && rm -f "$repo/build/logs/shots/splash.ppm"
check 'game level' "$(r 'cat /run/muos/governor.request')" balanced
echo "     $(r 'cd /sys/devices/system/cpu/cpu0/cpufreq; cat scaling_governor scaling_min_freq scaling_max_freq | tr "\n" " "')"
check 'Pickles system' "$(r 'p=$('"$(pids_of muxretro)"' | head -n1); tr "\0" "\n" < /proc/$p/environ | sed -n "s/^PICKLES_SYSTEM=//p"')" 'Nintendo NES - Famicom'
game_stop > /dev/null; sleep 2
check 'hooks' "$(r 'cat /run/hook.out' | tr '\n' '|')" "content_start ${rom%.*}|content_finish ${rom%.*} 0|"
check 'menu level' "$(r 'cat /run/muos/governor.request /run/muos/governor.active' | tr '\n' ' ')" "default $(r 'cat /run/muos/menu-governor') "
r 'tail -n 12 /opt/muos/log/frontend-loop.log'
exit "$bad"
