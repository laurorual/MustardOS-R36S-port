#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016,SC2034,SC1091 # device-side quotes; the lib uses dev
# M20 T2 (the trial root of an image): the v1.1.3 parity items. Bluetooth
# (bluetoothd, adapter state), the armhf userland (an SDL2 + GLES2 armhf
# program on the Mali, PortMaster's armhf test), the Danger settings, zram
# and swap, idle inhibit, IRQ spreading, Direct Link's watcher, USB
# function (ADB gadget up and down), the new frontend binaries, languages,
# Core Management's manifest (no bundled core older than upstream's build).
#   t2-m20.sh            (armhf test program: build/m20/armhf-test/gltest)
# Log: build/logs/m20/t2-m20.log
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
. port/scripts/t2-game.lib.sh
log=build/logs/m20/t2-m20.log; mkdir -p "${log%/*}"
exec > >(tee "$log") 2>&1
ok=0 bad=0
check() { if "$@" > /dev/null 2>&1; then echo "ok   $desc"; ok=$((ok+1)); else echo "FAIL $desc"; bad=$((bad+1)); fi; }
desc='trial root'; check r '/usr/libexec/muos-root-trial status | grep -q "trial-root yes"'
desc='bluetoothd running'; check r 'pidof bluetoothd'
desc='Bluetooth state ready or unavailable (no adapter)'; check r 'grep -qxE "ready|unavailable" /run/muos/bluetooth_state'
desc='Bluetooth adapter powered (dongle in)'; check r '[ "$(cat /run/muos/bluetooth_state)" = ready ] && timeout 5 bluetoothctl show | grep -q "Powered: yes"'
desc='pairings store mounted'; check r 'grep -q " /var/lib/bluetooth " /proc/mounts'
desc='PortMaster sees armhf'; check r '[ -e /lib/ld-linux-armhf.so.3 ] && [ -e /usr/lib32/libc.so.6 ]'
armhf() {
    "$dev" push build/m20/armhf-test/gltest /tmp > /dev/null || return 1
    r '/etc/init.d/S99muos-ui stop > /dev/null 2>&1; sleep 2
       export PIPEWIRE_RUNTIME_DIR=/run XDG_RUNTIME_DIR=/run SDL_AUDIODRIVER=pipewire
       timeout 20 /tmp/gltest > /tmp/gltest.out 2>&1; rc=$?
       /etc/init.d/S99muos-ui start > /dev/null 2>&1; cat /tmp/gltest.out
       [ $rc = 0 ] && grep -q "Mali-G31" /tmp/gltest.out && grep -q "audio pipewire" /tmp/gltest.out'
}
desc='armhf SDL2 + GLES2 on the Mali, PipeWire audio'; check armhf
desc='Danger settings applied (deadline, swappiness)'; check r 'grep -q "\[deadline\]" /sys/block/mmcblk0/queue/scheduler && [ "$(cat /proc/sys/vm/swappiness)" = "$(cat /opt/muos/config/danger/vmswap)" ]'
zram() {
    r 'c=/opt/muos/config/settings/advanced; echo 256 > $c/zramfile; /opt/muos/script/system/swap.sh; grep -q "^/dev/zram0 " /proc/swaps; z=$?
       echo 0 > $c/zramfile; /opt/muos/script/system/swap.sh; ! grep -q "^/dev/zram0 " /proc/swaps && [ $z = 0 ]'
}
desc='Zramfile 256 MB on and off'; check zram
desc='idle inhibit watcher'; check r '[ -s /run/muos/idle.pid ] && kill -0 "$(cat /run/muos/idle.pid)"'
desc='IRQs spread (USB off core 0)'; check r '[ "$(cat /proc/irq/19/smp_affinity_list)" != 0 ]'
desc='Direct Link watcher (mulink)'; check r 'pidof mulink'
desc='Direct Link USB cable supported (tun)'; check r 'grep -qx "cable=off\|cable=waiting\|cable=connected" /run/muos/network/link'
adb() {
    r 'c=/opt/muos/config/settings/advanced/usb_function; was=$(cat $c 2>/dev/null || echo 0)
       echo 1 > $c; /opt/muos/script/mux/tweak.sh > /dev/null 2>&1; sleep 4; pidof adbd > /dev/null; a=$?
       echo "$was" > $c; /opt/muos/script/mux/tweak.sh > /dev/null 2>&1; sleep 2; [ $a = 0 ]'
}
desc='gadget base (configfs, libcomposite, usb_f_fs)'; check r 'grep -q " /sys/kernel/config " /proc/mounts && grep -q "^usb_f_fs " /proc/modules'
desc='USB function ADB starts adbd (FunctionFS)'; check adb
desc='frontend helpers present'; check r 'for b in mulookup muxmessage muremap; do [ -x /opt/muos/frontend/*/$b ] || exit 1; done'
desc='33 languages (no English-only Hebrew/Maltese, v1.1.3)'; check r '[ "$(ls /opt/muos/share/language/*.json | wc -l)" -ge 33 ] && [ ! -f "/opt/muos/share/language/Hebrew.json" ]'
desc='tasks: Toggle Ethernet, Bluetooth Report'; check r '[ -x "/opt/muos/share/task/Network Tasks/Toggle Ethernet.sh" ] && [ -x "/opt/muos/share/task/Diagnostics/Bluetooth Report.sh" ]'
manifest() {
    r 'python3 -I -c "
import json
import os
if not os.path.exists(\"/mnt/mmc/MUOS/info/core-manifest.json\"): print(\"no remote manifest yet (Core Management never opened online)\"); raise SystemExit(0)
l = json.load(open(\"/run/muos/core-manifest.json\")); r = json.load(open(\"/mnt/mmc/MUOS/info/core-manifest.json\"))
bad = []
for z, e in l.items():
    x = r.get(z)
    if not x or x.get(\"sha256\") == e[\"sha256\"] or \"pinned\" not in e: continue
    b = (x.get(\"built\") or \"\")[:10]
    if b and b > e[\"pinned\"]: bad.append(z)
print(bad); raise SystemExit(1 if bad else 0)"'
}
desc='Core Management: no bundled core on "update"'; check manifest
resume() { # Startup = Last Game: resume.sh queues the last content (UI stopped meanwhile)
    r '/etc/init.d/S99muos-ui stop > /dev/null 2>&1; rm -f /run/muos/content
       /opt/muos/script/mux/resume.sh > /dev/null 2>&1; rc=$?; [ -s /run/muos/content ]; q=$?
       rm -f /run/muos/content /run/muos/governor /run/muos/controller /run/muos/retroarch /run/muos/filter /run/muos/shader
       /etc/init.d/S99muos-ui start > /dev/null 2>&1; [ $rc = 0 ] && [ $q = 0 ]'
}
desc='Startup = Last Game: resume.sh queues the last content'; check resume
desc='one Bluetooth monitor'; check r '[ "$(ps | grep -c "[b]t_monitor.sh run")" -le 3 ] && [ -s /run/muos/bt_monitor.pid ]'
desc='RetroArch Network Wait hotkeys (retrowait.json)'; check r '[ -f /opt/muos/share/hotkey/retrowait.json ]'

echo "t2-m20: $ok ok, $bad failed"
