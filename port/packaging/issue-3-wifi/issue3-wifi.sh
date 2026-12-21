#!/bin/sh
# SPDX-License-Identifier: MIT
# Test fix for GitHub issue #3 (MustardOS R36S port v1.3.1): built-in
# RTL8188EU Wi-Fi that joins a WPA2/WPA3 router and drops 0.1 s later.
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

# Wi-Fi starts in the background at boot: if it already runs the old
# program, start it again. One that starts from now on is the new one.
n=0
while [ "$n" -lt 5 ]; do
    p=$(cat "$net/wpa.pid" 2>/dev/null)
    if [ -n "$p" ] && [ -e "/proc/$p/exe" ] && ! cmp -s "/proc/$p/exe" /usr/sbin/wpa_supplicant; then
        say 'Wi-Fi was already up: started again with the test version'
        /etc/init.d/S41muos-network stop
        /etc/init.d/S41muos-network start
        break
    fi
    sleep 1; n=$((n + 1))
done
