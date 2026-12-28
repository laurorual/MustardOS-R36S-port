#!/bin/sh
# SPDX-License-Identifier: MIT
# T1 (M21 item 3): the USB Wi-Fi driver matrix of a kernel's module tree:
# every module with USB aliases under drivers/net/wireless, the staging
# 8188 drivers or extra/ (the out-of-tree ones), how many USB IDs it
# claims, the firmware files it names (modinfo -F firmware) and which of
# them the image lacks. A module the worker may load (wifi_pref, or any
# under drivers/net/wireless) with missing firmware fails on the device.
#   t1-wifi-matrix.sh [MODULES_DIR] [FIRMWARE_DIR]
# default: the image build's 5.10 tree and /lib/firmware.
set -eu
t=build/m3a/output/target
M=${1:-$t/lib/modules/5.10.252-DavOS2} FW=${2:-$t/lib/firmware}
[ -s "$M/modules.dep" ] || { echo "no modules.dep in $M" >&2; exit 1; }
grep -E "drivers/net/wireless/|drivers/staging/(rtl8188eu|rtl8712)/|^extra/" "$M/modules.dep" | cut -d: -f1 |
while read -r k; do
    n=$(basename "$k"); n=${n%%.ko*}
    u=$(grep " ${n}\$" "$M/modules.alias" | grep -c "^alias usb:" || :)
    [ "$u" -gt 0 ] || continue
    fws=$(modinfo -F firmware "$M/$k" 2>/dev/null | tr '\n' ' ')
    miss=; for f in $fws; do [ -e "$FW/$f" ] || miss="$miss $f"; done
    printf '%-12s usb-ids=%-4s firmware=%s missing=%s\n' "$n" "$u" "${fws:-built-in}" "${miss:-none}"
done
