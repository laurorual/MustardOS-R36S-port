#!/bin/sh
# SPDX-License-Identifier: MIT
# Test fix for GitHub issue #3 (MustardOS R36S port v1.3.1): built-in
# RTL8188EU Wi-Fi: joins a WPA2/WPA3 router and drops 0.1 s later; slow.
#
# User Init Script: copy it and the issue3-wifi folder to MUOS/init. At each
# boot it puts a corrected wpa_supplicant over the system's one, in memory
# only (a bind mount: gone at power-off, nothing in the system is written),
# and the next version's S89muos-data, which adds the Wi-Fi connection
# events (no passwords, names masked) to MUOS/log/network-last.log.
# To remove: delete both (or turn User Init Scripts off) and restart.
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
src=$(dirname "$0")/issue3-wifi
run=/run/muos/issue3-wifi
net=/run/muos/network
say() { echo "$(cut -d' ' -f1 /proc/uptime) issue3-wifi: $*" >> "$net/worker.log"; }
sum() { sha256sum "$1" 2>/dev/null | cut -d' ' -f1; }

# over FILE DEST SHA-NEW SHA-V1.3.1: only a complete copy, and only over the
# file v1.3.1 ships (any other version already has its own: left alone).
over() {
    [ "$(sum "$2")" != "$3" ] || { say "$1: already active"; return 0; }
    [ "$(sum "$2")" = "$4" ] || { say "$1: not the v1.3.1 file, left alone"; return 1; }
    cp "$src/$1" "$run/$1" 2>/dev/null && [ "$(sum "$run/$1")" = "$3" ] ||
        { say "$1: missing or incomplete copy, nothing changed"; return 1; }
    chmod 755 "$run/$1"
    mount --bind "$run/$1" "$2" || { say "$1: mount failed"; return 1; }
    say "$1: test version active"
}
mkdir -p "$run" "$net" || exit 1
over S89muos-data /etc/init.d/S89muos-data @S89_NEW@ @S89_OLD@
over wpa_supplicant /usr/sbin/wpa_supplicant @WPA_NEW@ @WPA_OLD@ || exit 0

# Test 2 (2026-12-21): the console connects, but the address takes over a
# minute and downloads are slow, with power save off too. Realtek's own
# driver (8188eu, cfg80211) takes the place of the kernel's r8188eu file, so
# the Wi-Fi worker loads it without knowing.
old=/lib/modules/5.10.252-DavOS/kernel/drivers/staging/rtl8188eu/r8188eu.ko
driver=
[ "$(uname -r)" != 5.10.252-DavOS ] || ! over 8188eu.ko "$old" @KO_NEW@ @KO_OLD@ || driver=1
chip() { grep -qsx 8179 /sys/bus/usb/devices/*/idProduct; }
wlan() { for w in /sys/class/net/wlan*; do [ ! -e "$w" ] || return 0; done; return 1; }

# Wi-Fi starts in the background at boot: if it already runs the old
# program or the old driver, start it again. One that starts from now on
# takes the new ones.
n=0 again=
while [ "$n" -lt 5 ]; do
    p=$(cat "$net/wpa.pid" 2>/dev/null)
    [ -z "$p" ] || [ ! -e "/proc/$p/exe" ] || cmp -s "/proc/$p/exe" /usr/sbin/wpa_supplicant || again=1
    [ -z "$driver" ] || [ ! -e /sys/module/r8188eu ] || again=1
    [ -z "$again" ] || break
    sleep 1; n=$((n + 1))
done
if [ -n "$again" ]; then
    say 'Wi-Fi was already up: started again with the test version'
    /etc/init.d/S41muos-network stop
    if [ -n "$driver" ] && [ -e /sys/module/r8188eu ]; then
        n=0; while [ "$n" -lt 10 ] && ! rmmod r8188eu 2>/dev/null; do sleep 1; n=$((n + 1)); done
        [ ! -e /sys/module/r8188eu ] || say 'old driver still loaded'
    fi
    /etc/init.d/S41muos-network start
fi

# In the background: back to the old driver if the new one brings up no
# Wi-Fi interface, then measurements for the log (signal, packets lost to
# the router, speed). No names, addresses or passwords.
back() {
    say 'new driver: no Wi-Fi interface after 40 s, back to the old one'
    /etc/init.d/S41muos-network stop
    rmmod 8188eu 2>/dev/null
    umount "$old"
    /etc/init.d/S41muos-network start
}
signal() { awk '/^ *wlan/ { print "link " $3 " signal " $4; exit }' /proc/net/wireless; }
bytes() { cat /sys/class/net/wlan0/statistics/"$1"_bytes 2>/dev/null || echo 0; }
measure() {
    if [ -n "$driver" ] && chip && [ -e "$net/worker.pid" ] && [ ! -e "$net/idle" ]; then
        n=0; while [ "$n" -lt 40 ] && ! wlan; do sleep 1; n=$((n + 1)); done
        wlan || [ -e "$net/idle" ] || back
    fi
    n=0; while [ "$n" -lt 300 ] && [ ! -s "$net/address" ]; do
        [ $((n % 10)) != 0 ] || say "waiting for an address: $(signal)"
        sleep 1; n=$((n + 1))
    done
    [ -s "$net/address" ] || return 0
    say "address after $n s, driver $(basename "$(readlink -f /sys/class/net/wlan0/device/driver)"), $(signal)"
    gw=$(route -n | awk '$1 == "0.0.0.0" { print $2; exit }')
    [ -z "$gw" ] || say "router: $(ping -c 20 "$gw" 2>&1 | awk '/packets transmitted|round-trip/' | tr '\n' ' ')"
    # the speed of any download, 10 s apart (at most 60 lines)
    r=$(bytes rx) t=$(bytes tx) lines=0
    while [ "$lines" -lt 60 ]; do
        sleep 10
        r2=$(bytes rx) t2=$(bytes tx)
        d=$(((r2 - r) / 10240)) u=$(((t2 - t) / 10240)); r=$r2 t=$t2
        [ "$d" -ge 10 ] || [ "$u" -ge 10 ] || continue
        say "down $d KB/s, up $u KB/s, $(signal)"; lines=$((lines + 1))
    done
}
measure < /dev/null > /dev/null 2>&1 &
