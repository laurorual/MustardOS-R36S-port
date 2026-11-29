#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016,SC2034,SC1091 # device-side quotes; the lib uses dev
# T3 round 3 fixes (m17a findings) on the bench, best on the trial root of
# an image: the USB storage mount point on the read-only root, and the
# Doom sticks on prboom's default layout (right stick turns: a KMS grab of
# the view after injected right-stick input differs from an idle one far
# more than two idle grabs do).
#   t2-t3r3.sh [PRBOOM.so]   with a core file: link it in for this boot
#                            (/opt/muos/share/core is a tmpfs)
# Needs ROMS/DOOM/Freedoom.doom/freedoom1.wad. Volume 0 (night rule).
# Log: build/logs/t3r3/t2-t3r3.log
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
. port/scripts/t2-game.lib.sh
out=build/logs/t3r3; mkdir -p "$out"
exec > >(tee "$out/t2-t3r3.log") 2>&1
pass=0 failn=0
check() { if "${@:2}"; then echo "ok   $1"; pass=$((pass + 1)); else echo "FAIL $1"; failn=$((failn + 1)); fi; }
r 'export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run; /opt/muos/script/device/audio.sh 0 >/dev/null 2>&1' || :

check "mount point /mnt/usb on the root" r '[ -d /mnt/usb ]'
check "storage.sh usb without a disk: no_device" r '/opt/muos/script/device/storage.sh usb mount 2>&1 | grep -q "No USB storage"'

if [ -n "${1:-}" ]; then
    "$dev" push "$1" /mnt/mmc/MUOS/t2 > /dev/null
    r 'ln -sfn /mnt/mmc/MUOS/t2/prboom_libretro.so /opt/muos/share/core/prboom_libretro.so'
fi
wait_module muxlaunch 20 || { r '/usr/libexec/muos-press b b b'; wait_module muxlaunch 10; }
r 'printf "%s\n" Freedoom prboom_libretro.so Doom 0 0 mu-prboom /mnt/mmc/ROMS /DOOM/Freedoom.doom Freedoom.doom > /run/muos/content; echo explore > /run/muos/action; '"$(pids_of muxfrontend)"' | while read -r q; do kill -TERM "$q"; done'
check "Freedoom runs (muxretro)" wait_module muxretro 20
sleep 8
# title -> menu -> New Game -> episode 1 -> default skill: E1M1
r '/usr/libexec/muos-press start wait a wait a wait a'; sleep 4
# muinput's virtual pad (what Pickles reads; the physical pad's sticks go
# through muinput's calibration filter, which smooths a lone injected
# sample away). struct input_event (aarch64), one write() per event (evdev
# rejects a short write): 16-byte timeval, u16 type, u16 code, s32 value
abs='o() { printf "\\%03o" $(( ($1 >> $2) & 255 )); }
ev() { v=$(( $3 & 0xffffffff )); printf "\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0$(o $1 0)\0$(o $2 0)\0$(o $v 0)$(o $v 8)$(o $v 16)$(o $v 24)"; }
d=$(grep -l "^muOS-Keys\$" /sys/class/input/event*/device/name | head -n1); d=${d%/device/name}; d=/dev/input/${d##*/}
stick() { { ev 3 $1 $2; ev 0 0 0; } > $d; sleep $3; { ev 3 $1 0; ev 0 0 0; } > $d; }'
grab() { r "muos-kmsgrab /run/t2-doom-$1.png" > /dev/null && "$dev" pull "/run/t2-doom-$1.png" "$out" > /dev/null; }
grab idle1; sleep 1; grab idle2
r "$abs"'; stick 3 32000 1'; sleep 0.5; grab turn
r "$abs"'; stick 1 -32000 1'; sleep 0.5; grab move
diff_view() { # A B: share of the view (above the status bar) that changed
    python3 -I - "$out/t2-doom-$1.png" "$out/t2-doom-$2.png" <<'EOF'
import sys
from PIL import Image, ImageChops
a, b = (Image.open(p).convert("L") for p in sys.argv[1:3])
w, h = a.size
d = ImageChops.difference(a.crop((0, 0, w, h * 80 // 100)), b.crop((0, 0, w, h * 80 // 100)))
n = sum(1 for v in d.get_flattened_data() if v > 24)
print(f"{n / (w * h * 0.8):.3f}")
EOF
}
idle=$(diff_view idle1 idle2) turn=$(diff_view idle2 turn) move=$(diff_view turn move)
echo "view changed: idle $idle, right stick $turn, left stick $move"
check "right stick turns the view" awk -v i="$idle" -v t="$turn" 'BEGIN { exit !(t > 0.25 && t > 4 * i) }'
check "left stick moves" awk -v i="$idle" -v t="$move" 'BEGIN { exit !(t > 0.10 && t > 4 * i) }'
r '/usr/libexec/muos-press fn+start'; wait_module muxplore 15 || :
[ -z "${1:-}" ] || r 'ln -sfn /run/muos/core-image/prboom_libretro.so /opt/muos/share/core/prboom_libretro.so'
echo "t2-t3r3: $pass ok, $failn failed"
[ "$failn" = 0 ]
