#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# M25 T2: the launch loop's 2612 parts that need no game of their own: a user's
# override launcher, "Switch Content" (exit 64), and Chutney with a text file.
# ~50 s. Pictures in build/logs/shots/m25-launch-*.png: look at them.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd); dev=$repo/port/scripts/device.sh
# shellcheck source=port/scripts/t2-game.lib.sh
. "$repo/port/scripts/t2-game.lib.sh"
bad=0; check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: '$2', expected '$3'"; bad=1; fi; }
"$dev" push "$repo/build/m7/t2-fbgrab" /run > /dev/null; r 'chmod 755 /run/t2-fbgrab'
shot() { r "/run/t2-fbgrab /run/s.ppm 2 > /dev/null"; "$dev" pull /run/s.ppm "$repo/build/logs/shots" > /dev/null
    magick "$repo/build/logs/shots/s.ppm" "$repo/build/logs/shots/m25-launch-$1.png"; rm -f "$repo/build/logs/shots/s.ppm"; }
ovr=/userdata/MUOS/info/override
restore() { r "rm -f '$ovr/T2 Override.sh' /userdata/ROMS/NES/'T2 Override.nes' /userdata/ROMS/t2-m25.txt /run/ovr.out"; game_snapshot restore || :; }
trap restore EXIT
rom=$(game_rom)
wait_module muxlaunch 5 || { for _ in 1 2 3; do r '/usr/libexec/muos-press b'; sleep 1; done; wait_module muxlaunch 10; }
game_rom_name=${rom%.*} game_dir=NES; game_snapshot save
go() { # NAME CORE SYSTEM LAUNCH DIR FILE
    r 'printf "%s\n" "'"$1"'" "'"$2"'" "'"$3"'" 0 0 "'"$4"'" /mnt/mmc/ROMS "'"$5"'" "'"$6"'" > /run/muos/content; echo explore > /run/muos/action
       '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'; }
r 'mkdir -p '"$ovr"'; cp "/userdata/ROMS/NES/'"$rom"'" "/userdata/ROMS/NES/T2 Override.nes"
printf "%s\n" "echo \"\$1|\$2|\$PICKLES_SYSTEM\" > /run/ovr.out" "echo \"/mnt/mmc/ROMS/NES/'"$rom"'\" > /run/muos/content_switch" "exit 64" > "'"$ovr"'/T2 Override.sh"
seq 1 400 | sed "s/$/ The quick brown fox jumps over the lazy dog./" > /userdata/ROMS/t2-m25.txt'
go "T2 Override" fceumm_libretro.so "Nintendo NES - Famicom" mu-fceumm /NES "T2 Override.nes"
if wait_module muxretro 20; then sleep 4; shot switch; fi
check override "$(r 'cat /run/ovr.out')" "T2 Override|fceumm_libretro.so|Nintendo NES - Famicom"
check switch "$(r 'p=$('"$(pids_of muxretro)"' | head -n1); tr "\0" "\n" < /proc/$p/cmdline | sed -n 3p')" "/mnt/mmc/ROMS/NES/$rom"
r '/usr/libexec/muos-press fn+start'; wait_module muxplore 15 || :
go t2-m25 ext-reader "Book Reader" ext-reader / t2-m25.txt
sleep 5; shot reader
check reader "$(r "/opt/muos/frontend/tool/muvarctl get system foreground_process")" muxreader
r '/usr/libexec/muos-press b'; sleep 2; shot reader-exit
r '/usr/libexec/muos-press fn+start'; sleep 2
r 'tail -n 22 /opt/muos/log/frontend-loop.log'
exit "$bad"
