#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # expanded in the container and on the device
# T2 (v1.3.3): the 8821cu driver's oops at shutdown. rtw_dev_shutdown clears
# the BT coexistence adapter while the command thread's periodic work may
# still use it (every 2 s, a few ms: about one shutdown in four crashed).
#   t2-wifi-shutdown.sh build        debug modules whose periodic work can go on
#                                    reading for 1.8 s, so that a shutdown hits
#                                    the window almost always: old (without the port's
#                                    patch) and new, build/m19/dbg
#   t2-wifi-shutdown.sh try old|new  load that module, reboot, count the
#                                    new crash records (old: expect one)
#   t2-wifi-shutdown.sh reboots N    N plain reboots of the installed driver
# A crash record lands in p3 MUOS/log/pstore at the next start.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
dev=$repo/port/scripts/device.sh dbg=$repo/build/m19/dbg
recs() { "$dev" run 'ls /userdata/MUOS/log/pstore 2>/dev/null | wc -l'; }
again() { # LABEL: reboot and report; up = seconds until SSH answers
    local a b t; a=$(recs); t=$(date +%s)
    "$dev" reboot > /dev/null; "$dev" wait 240 > /dev/null || { echo "FAIL $1: no SSH after the reboot"; exit 1; }
    sleep 3; b=$(recs); echo "$1: $((b - a)) new crash record(s), SSH back after $(($(date +%s) - t)) s, $("$dev" run 'sed -n "s/.*muos_slot=\([a-z]*\).*/\1/p" /proc/cmdline')"
}
case ${1:-} in
build)
    mkdir -p "$dbg"
    for v in old new; do
        rm -rf "${dbg:?}/$v"; cp -a --reflink=always "$repo/build/m19/wbuild/8821cu" "$dbg/$v"
        [ $v = new ] || cp "$repo/build/m19/wifi/8821cu/os_dep/linux/usb_intf.c" "$dbg/$v/os_dep/linux/"
        # muos_ms: a module parameter, set just before the reboot (a thread
        # kept busy all the time can't join a network)
        sed -i -e '/^void EXhalbtcoutsrc_periodical(/,/^}/s/^\tpBtCoexist->statistics.cnt_periodical++;/&\n\t{ int i; for (i = 0; i < muos_ms; i += 10) { pBtCoexist->btc_read_1byte(pBtCoexist, 0x455); msleep(10); } }/' \
            -e 's/^void EXhalbtcoutsrc_periodical(/static int muos_ms; module_param(muos_ms, int, 0644);\n&/' "$dbg/$v/hal/hal_btcoex.c"
        [ "$(grep -c muos_ms "$dbg/$v/hal/hal_btcoex.c")" = 2 ]
    done
    podman run --rm --network=none --cap-drop=all --security-opt=no-new-privileges --userns=keep-id --memory=8g \
        -v "$repo/build/phase4/graphics-config/output/host:/sdk:ro,z" -v "$repo/build/m19/linux-5.10:/src:ro,z" \
        -v "$repo/build/m19/kbuild:/kbuild:rw,z" -v "$dbg:/wbuild:rw,z" "$(cat "$repo/build/phase4/rootfs-container.iid")" bash -euc '
        export ARCH=arm64 CROSS_COMPILE=/sdk/bin/aarch64-buildroot-linux-gnu-
        for v in old new; do
            make -C /wbuild/$v KSRC=/kbuild KVER="$(cat /kbuild/include/config/kernel.release)" CC=${CROSS_COMPILE}gcc -j"$(nproc)" modules > /wbuild/$v.log 2>&1 || { tail -30 /wbuild/$v.log; exit 1; }
            ${CROSS_COMPILE}strip --strip-debug -o /wbuild/$v.ko /wbuild/$v/8821cu.ko
        done'
    rm -rf "${dbg:?}/old" "${dbg:?}/new"; (cd "$dbg" && sha256sum old.ko new.ko) ;;
try)
    "$dev" run 'cat > /run/dbg.ko' < "$dbg/${2:?old or new}.ko"
    # detached (SSH goes away); restarts by itself if the network stays away
    "$dev" run 'printf "%s\n" "sleep 1; W=/usr/libexec/muos-network/worker; \$W down; rmmod 8821cu; sleep 1" \
        "insmod /run/dbg.ko rtw_power_mgnt=0 rtw_ips_mode=0; \$W up & sleep 60; [ -e /run/muos/network/ready ] && [ -e /run/dbg.ok ] || reboot" > /run/dbg.sh
        rm -f /run/dbg.ok; setsid sh /run/dbg.sh > /run/dbg.log 2>&1 < /dev/null & :'
    sleep 15; "$dev" wait 60 > /dev/null; "$dev" run ': > /run/dbg.ok; cat /run/dbg.log'
    "$dev" run 'test -e /sys/module/8821cu/parameters/muos_ms' || { echo "FAIL not loaded"; exit 1; }
    "$dev" run 'echo 1800 > /sys/module/8821cu/parameters/muos_ms'
    again "$2 module with the wide window" ;;
reboots) for ((i = 1; i <= ${2:-5}; i++)); do again "reboot $i"; done ;;
*) sed -n '4,17p' "$0"; exit 2 ;;
esac
