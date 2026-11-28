#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016,SC2015 # device-side commands in single quotes
# M15 T2 with the console's single USB port (no OTG hub: it draws too much),
# the user swapping devices by hand while this runs on the host:
#   1. Wi-Fi dongle out, USB Ethernet adapter (with cable) in: the console
#      gets a lease on it (muos-network/ether) and starts SSH (developer key
#      included) and the web services; this script finds it on the wire
#      and checks the address, SSH, the Dashboard and Local DNS.
#   2. Ethernet out, pendrive in for ~15 s, out (91-muos-usb-storage.rules:
#      /mnt/usb mounted, listed and unmounted in /run/muos/usb.log).
#   3. USB headphones in, a game for a few seconds, out (91-muos-usb-audio:
#      /run/muos/usbaudio.log switches to the USB sink and back).
#   4. Wi-Fi dongle back: the script finds the console again and collects
#      the logs of steps 2-3 (/run survives: no reboot).
# Log: build/logs/m15/t2-usb-single-port.log
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
dev=port/scripts/device.sh
log=build/logs/m15/t2-usb-single-port.log; mkdir -p "${log%/*}"
exec > >(tee -a "$log") 2>&1
say() { echo "$(date +%H:%M:%S) $*"; }
r() { timeout 20 "$dev" run "$@" < /dev/null; }
wifi_ip=$(timeout 60 "$dev" find 2>/dev/null) || { say "console not reachable at the start"; exit 1; }
say "start: console at $wifi_ip (Wi-Fi). Swap the dongle for the Ethernet adapter now."
# wait until the Wi-Fi address is gone
while timeout 8 "$dev" run true < /dev/null > /dev/null 2>&1; do sleep 5; done
say "Wi-Fi gone; waiting for the console on Ethernet"
ip=
for _ in $(seq 120); do
    ip=$(timeout 60 "$dev" find 2>/dev/null) && [ -n "$ip" ] || { sleep 5; continue; }
    # a reboot brings it back on Wi-Fi: only the wire counts here
    r 'test -s /run/muos/network/ether-address' > /dev/null 2>&1 && break
    say "back at $ip but not on Ethernet (a reboot?): waiting again"; ip=
    while timeout 8 "$dev" run true < /dev/null > /dev/null 2>&1; do sleep 5; done
done
[ -n "${ip:-}" ] || { say "FAIL: not found on Ethernet within ~10 min"; exit 1; }
say "found at $ip"
r 'cat /run/muos/network/ether-interface /run/muos/network/ether-address 2>&1; tail -5 /run/muos/ether.log'
r 'for p in /run/muos/network/*.pid; do printf "%s " "${p##*/}"; done; echo; ls /run/muos/process 2>/dev/null | tr "\n" " "; echo'
curl -s -o /dev/null -w "dashboard http://$ip/ -> %{http_code}\n" --max-time 10 "http://$ip/" || say "dashboard: no answer"
getent hosts muos.local || say "muos.local: no answer"
say "Ethernet checks done. Now: Ethernet out, pendrive in (15 s), out; USB headphones in, a game, out; then the Wi-Fi dongle back."
while timeout 8 "$dev" run true < /dev/null > /dev/null 2>&1; do sleep 5; done
say "Ethernet gone; waiting for the console on Wi-Fi again"
ip=
for _ in $(seq 240); do
    ip=$(timeout 60 "$dev" find 2>/dev/null) && [ -n "$ip" ] && break; sleep 5
done
[ -n "$ip" ] || { say "FAIL: not back on Wi-Fi within ~20 min"; exit 1; }
say "back at $ip"
echo "--- usb.log"; r 'cat /run/muos/usb.log 2>&1'
echo "--- usbaudio.log"; r 'cat /run/muos/usbaudio.log 2>&1'
echo "--- ether.log"; r 'cat /run/muos/ether.log 2>&1'
echo "--- hotplug"; r 'tail -12 /run/muos-hotplug.log 2>&1'
say "done"
