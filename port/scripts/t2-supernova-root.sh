#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the device expands the device-side script
# M25 T2: run a staged 2612 tree (stage-supernova.sh) on the bench card as
# the trial root. p2 is only read; a normal reboot goes back to it.
#   t2-supernova-root.sh make 2|3    copy p2 to p3 MUOS/trial/rootfs.img and
#                                    apply build/m25/stage-sdlN.tar.zst to it
#   t2-supernova-root.sh image NAME  put build/m3a/NAME.p2.img (build-image.sh
#                                    image) there instead: the real p2
#   t2-supernova-root.sh patch 2     apply a newer stage to the trial root that is
#                                    there (frontend, scripts, tasks, languages)
#   t2-supernova-root.sh boot        arm the one-shot marker and reboot
#   t2-supernova-root.sh back        put the settings of before the first
#                                    trial back (from main), for a clean A/B
# The user's settings (p3 MUOS/port: config, volume, info) are saved once to
# MUOS/t2/pre-m25.tar before the first trial boot.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd); dev=$repo/port/scripts/device.sh
main_root() { "$dev" run '/usr/libexec/muos-root-trial status' | grep -q '^trial-root no' || { echo 'the console runs the trial root: reboot it first' >&2; exit 1; }; }
case "${1:-}" in
make | patch)
    how=$1 sdl=${2:?2 or 3}; tar=$repo/build/m25/stage-sdl$sdl.tar.zst; main_root
    "$dev" push "$tar" /userdata/MUOS/t2
    want=$(sha256sum < "$tar" | cut -d' ' -f1)
    "$dev" run "how=$how want=$want tar=/userdata/MUOS/t2/${tar##*/}"'
set -e; p=/userdata/MUOS/port img=/userdata/MUOS/trial/rootfs.img d=/run/m25-root
[ "$(sha256sum < $tar | cut -d" " -f1)" = "$want" ]
[ -e /userdata/MUOS/t2/pre-m25.tar ] || tar -C $p -cf /userdata/MUOS/t2/pre-m25.tar config volume info-content info-config
[ $how = patch ] || dd if="$(/usr/libexec/muos-boot-disk)p2" of=$img bs=4M 2>/dev/null
mkdir -p $d; mount -o loop,rw $img $d; trap "umount $d 2>/dev/null || :" EXIT
# not in the stage (firmware-inputs.json): the button map tool, the PortMaster cursor
k=/run/m25-keep; rm -rf $k; mkdir $k; (cd $d/opt/muos/frontend; tar -cf $k/k.tar muos-sdl-map lib/libmucursor.so)
rm -rf $d/opt/muos/frontend $d/opt/muos/script $d/opt/muos/share/info/manifest/core.json $d/opt/muos/share/theme $d/opt/muos/share/language $d/opt/muos/share/task
zstd -dc $tar | tar -xpof - -C $d; rm -f $tar; tar -C $d/opt/muos/frontend -xf $k/k.tar; rm -rf $k
rm -f $d/etc/muos-root-trial; cat $d/opt/muos/supernova; df -h $d | tail -n1; sync' ;;
image)
    p2=$repo/build/m3a/${2:?NAME}.p2.img; main_root; want=$(sha256sum < "$p2" | cut -d' ' -f1)
    z=$repo/build/m25/rootfs.img.zst; zstd -q -T0 -3 -f -o "$z" "$p2"; "$dev" push "$z" /userdata/MUOS/t2; rm -f "$z"
    "$dev" run "want=$want"'
set -e; t=/userdata/MUOS/t2/rootfs.img.zst p=/userdata/MUOS/port
[ -e /userdata/MUOS/t2/pre-m25.tar ] || tar -C $p -cf /userdata/MUOS/t2/pre-m25.tar config volume info-content info-config
zstd -dc $t > /userdata/MUOS/trial/rootfs.img; rm -f $t; sync
[ "$(sha256sum < /userdata/MUOS/trial/rootfs.img | cut -d" " -f1)" = "$want" ]; echo "trial root $want"' ;;
boot)
    main_root
    "$dev" run 'mount -o remount,rw / && touch /etc/muos-root-trial && mount -o remount,ro /'
    "$dev" reboot; "$dev" run '/usr/libexec/muos-root-trial status; cat /etc/muos-port-release' ;;
back)
    main_root
    "$dev" run 'set -e; b=/userdata/MUOS/t2/pre-m25.tar; [ -e $b ]; /etc/init.d/S99muos-ui stop
cd /userdata/MUOS/port; tar -tf $b | grep -v "/$" | sort > /run/keep
find config volume info-content info-config -type f | sort | grep -vxFf /run/keep | while read -r f; do rm -f "$f"; done
tar -xpf $b; sed -i "/^m25-/d" .migrations; o=/userdata/MUOS/port/theme-old; [ ! -d $o ] || for t in $o/*/; do n=$(basename "$t"); rm -rf "/userdata/MUOS/theme/$n"; mv "$t" "/userdata/MUOS/theme/$n"; done; sync'; "$dev" reboot ;;
*) sed -n '6,14p' "$0"; exit 2 ;;
esac
