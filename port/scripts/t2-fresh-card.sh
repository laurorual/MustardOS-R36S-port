#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # device-side commands in single quotes
# T2 (M25): a new user's first start on the bench without flashing: p3 is
# emptied and p2 says "first boot" (boot/factory_reset 1), as on the public
# image; then MustardOS's installer formats p3 through its own screens.
# Needs the firmware under test on p2 (muos-update), not a trial root (that
# lives on p3), and a backup first. The Wi-Fi and SSH identity is on p2.
#   t2-fresh-card.sh backup FILE.tar.zst    p3 without games and p2 copies
#   t2-fresh-card.sh wipe    empty p3, first boot on, restart into the installer
#   t2-fresh-card.sh done    first boot off again on p2 (after the Install)
#   t2-fresh-card.sh restore FILE.tar.zst   the backup over p3 (ext4), restart
# Games come back with rom-push.sh (host port/roms).
set -euo pipefail
cd "$(dirname "$0")/../.."
dev=port/scripts/device.sh
on() { "$dev" run "$@" < /dev/null; }
main_root() { on '/usr/libexec/muos-root-trial status' | grep -q '^trial-root no' || { echo 'the console runs a trial root' >&2; exit 1; }; }
p2_factory() { # VALUE into the rootfs' own copy, under p3's bind
    on 'set -e; m=/run/p2w; mkdir -p $m; mount -o remount,rw /; mount --bind / $m
        echo '"$1"' > $m/opt/muos/config/boot/factory_reset; cat $m/opt/muos/config/boot/factory_reset
        umount $m; sync; mount -o remount,ro / || :'
}
case "${1:-}" in
backup)
    f=${2:?FILE.tar.zst}
    on 'cd /userdata; tar -cf - --exclude=./MUOS/trial --exclude=./ROMS --exclude=./lost+found .' | zstd -q -T0 -3 -o "$f"
    on 'cd /userdata; find . -type f ! -path "./MUOS/trial/*" ! -path "./ROMS/*" | wc -l'
    zstd -dc "$f" | tar -tf - | grep -vc '/$'; ls -la "$f" ;;
wipe)
    main_root; p2_factory 1
    on '/etc/init.d/S99muos-ui stop > /dev/null 2>&1; sleep 2
        find /userdata -mindepth 1 -maxdepth 1 ! -name lost+found -exec rm -rf {} + 2>/dev/null
        ls -A /userdata; df -h /userdata | tail -n 1; sync; (sleep 1; echo b > /proc/sysrq-trigger) > /dev/null 2>&1 &' ;;
done) main_root; p2_factory 0 ;;
restore)
    f=${2:?FILE.tar.zst}; main_root
    on '/etc/init.d/S99muos-ui stop > /dev/null 2>&1; :'
    zstd -dc "$f" | "$dev" run 'tar -C /userdata -xpf - && sync && echo restored'
    "$dev" reboot ;;
*) sed -n '9,14p' "$0"; exit 2 ;;
esac
