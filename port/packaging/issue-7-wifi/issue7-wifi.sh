#!/bin/sh
# SPDX-License-Identifier: MIT
# Test for GitHub issue #7 (MustardOS R36S port v1.3.1): Wi-Fi of the
# RTL8723DU Wi-Fi + Bluetooth dongle (0bda:d723), which v1.3.1 has no
# driver for.
#
# User Init Script: copy it and the issue7-wifi folder to MUOS/init. At each
# boot, in memory only (bind mounts: gone at power-off, nothing in the
# system is written): Realtek's 8723du driver takes the place of the 8723bu
# file (a different chip's), the module index says that file drives
# 0bda:d723, and the next version's S89muos-data adds the Wi-Fi connection
# events (no passwords, names masked) to MUOS/log/network-last.log.
# To remove: delete both (or turn User Init Scripts off) and restart.
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
src=$(dirname "$0")/issue7-wifi
run=/run/muos/issue7-wifi
net=/run/muos/network
mods=/lib/modules/5.10.252-DavOS
say() { echo "$(cut -d' ' -f1 /proc/uptime) issue7-wifi: $*" >> "$net/worker.log"; }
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
[ "$(uname -r)" = 5.10.252-DavOS ] || { say 'needs kernel 5.10 (Task Toolkit: Switch Kernel)'; exit 0; }
over S89muos-data /etc/init.d/S89muos-data @S89_NEW@ @S89_OLD@
over 8723du.ko "$mods/extra/8723bu.ko" @KO_NEW@ @KO_OLD@ || exit 0
over modules.alias.bin "$mods/modules.alias.bin" @IDX_NEW@ @IDX_OLD@ || exit 0

# The dongle was there at boot, without a driver: look for it again. One
# plugged in later is found by the system itself.
chip() { grep -qsix d723 /sys/bus/usb/devices/*/idProduct; }
if chip; then
    say 'RTL8723DU found: Wi-Fi started again with the driver'
    /etc/init.d/S41muos-network stop
    /etc/init.d/S41muos-network start
else
    say 'no RTL8723DU plugged in yet'
fi

# In the background, measurements for the log (signal, packets lost to the
# router, speed). No names, addresses or passwords.
signal() { awk '/^ *wlan/ { print "link " $3 " signal " $4; exit }' /proc/net/wireless; }
bytes() { cat /sys/class/net/wlan0/statistics/"$1"_bytes 2>/dev/null || echo 0; }
measure() {
    n=0; while [ "$n" -lt 1800 ] && [ ! -s "$net/address" ]; do sleep 1; n=$((n + 1)); done
    [ -s "$net/address" ] || { say 'no address in 30 minutes'; return 0; }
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
