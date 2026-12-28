#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M19 (P2 measurement): the dArkOSen 5.10 BSP kernel (djparentx
# dArkOSen-BSP-kernel, branch DavOS-5.10) as a trial-kernel candidate.
# Its config notes say it boots with the 4.4 DTBs (the port's own Panel 0
# DTB), as dArkOSen's 5.10 builds do.
#
#   build-kernel-510.sh fetch   network: shallow clones at the pins below
#                               (an existing clone is moved to the pin)
#   build-kernel-510.sh build   offline, in the rootfs container with the
#                               Buildroot SDK's cross gcc: Image, modules,
#                               the out-of-tree USB Wi-Fi drivers below
#
# Same configuration as DavOS's CI (.github/workflows/build.yml):
# rockchip_linux_defconfig + rk3326_linux.config + davos.config.
# port/patches/kernel-5.10/*.patch are applied in place in the clone
# (reset to the pin first when the patch set or the pin changes); a new
# pin also regenerates the .config.
# On top of it our own options (kernel_opts): CONFIG_COMPACTION, without
# which a request for 32 KB in one piece ends the largest program when free
# memory is in small pieces (2026-12-28). It changes struct task_struct and
# struct zone, so modules of a build without it must never load: a release
# name of its own (-DavOS2, was -DavOS). Any later option that changes such
# structures needs a new name too.
# M24 (decision 80): K510_VARIANT=panfrost builds the same tree with the
# Mali kbase off and DRM Panfrost on (release suffix -pf; build/m24/kbuild,
# build/m24/out), a trial kernel for the GPU driver evaluation only.
# Outputs: build/m19/out/{Image,config,modules-<krel>.tar.gz} with the
# modules under lib/modules/<krel> (the out-of-tree ones in extra/),
# SHA256SUMS.
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
area=$repo/build/m19 out=$repo/build/m19/out kb=$repo/build/m19/kbuild variant=${K510_VARIANT:-}
case $variant in
'') ;;
panfrost) out=$repo/build/m24/out kb=$repo/build/m24/kbuild ;;
*) echo "K510_VARIANT=$variant?" >&2; exit 2 ;;
esac
kernel_pin=fec2d9be5a199a98f0297063ebad8041851e083e # DavOS-5.10, 2026-12-05
kernel_opts='-e COMPACTION --set-str LOCALVERSION -DavOS2'
# Out-of-tree USB Wi-Fi drivers (GPL-2.0), the vendor drivers the 4.4
# image builds in its tree (hardware-findings "USB Wi-Fi drivers"):
# folder, repository, pin, module. 8821cu is the bench dongle (SSH) and
# DavOS CI's; 88x2bu (RTL8822BU, user-tested on 4.4), 8812au and 8188fu
# (built in on 4.4) for parity. 8188eu and 8192cu are in-tree here
# (r8188eu, rtl8192cu). M21: 8821au (RTL8821AU, which 8812au doesn't
# claim) and 8723bu (RTL8723BU: this tree's rtl8xxxu has no 0bda:b720)
# for the chips the README lists; RTL8192SU has no 5.10 driver (4.4 only).
# Issue #3 (2026-12-20): 8188eu, Realtek's vendor RTL8188EUS driver
# (cfg80211; 4.4's 8188eu is wext-only) beside the staging r8188eu (wext
# only: it hides the RSNXE of a WPA2/WPA3 router from wpa_supplicant, which
# then dropped it 0.1 s after every association; also patched there);
# the worker's wifi_pref already names 8188eu first.
# Issue #7 (2026-12-21): 8723du (RTL8723DU 0bda:d723, a Wi-Fi + Bluetooth
# combo; this tree's rtw88 has the 8723D only as PCI).
wifi_drivers='8821cu morrownr/8821cu-20210916 bda65aac150d2cde0df9603206eec23a6f3b77c4 8821cu
88x2bu morrownr/88x2bu-20210702 418d71cc00cd18b4a671f8c49ecce9b19cbfd3c9 88x2bu
8812au morrownr/8812au-20210820 4722250273e4316daf9d8688e9916ea94c36a5ff 8812au
8188fu kelebek333/rtl8188fu cefa9185df3e56d7208a8c147d0cf57b2440908f rtl8188fu
8821au morrownr/8821au-20210708 1a819991f5b75e64dfcf922b96a6681f367cbba0 8821au
8723bu lwfinger/rtl8723bu af3a408d6399655b0db23c2c8720436ca725ca47 8723bu
8188eu aircrack-ng/rtl8188eus af3bf004458f76b7aec33e9ba552cd382ed1f5c3 8188eu
8723du lwfinger/rtl8723du ae03b0861351f72808405ddda80e8aab105bcfce 8723du'
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
sdk=$repo/build/phase4/graphics-config/output/host
mkdir -p "$area" "$out" "$repo/build/logs"
case "${1:-}" in
fetch)
    [ -d "$area/linux-5.10/.git" ] || git clone -q --depth=1 --single-branch -b DavOS-5.10 \
        https://github.com/djparentx/dArkOSen-BSP-kernel "$area/linux-5.10"
    if [ "$(git -C "$area/linux-5.10" rev-parse HEAD)" != "$kernel_pin" ]; then
        git -C "$area/linux-5.10" fetch -q --depth=8 origin DavOS-5.10
        git -C "$area/linux-5.10" checkout -q -f --detach "$kernel_pin"
        rm -f "$area/linux-5.10.patches"
    fi
    [ "$(git -C "$area/linux-5.10" rev-parse HEAD)" = "$kernel_pin" ] || { echo "kernel: not at $kernel_pin" >&2; exit 1; }
    echo "$wifi_drivers" | while read -r d url pin _; do
        w=$area/wifi/$d
        if [ "$(git -C "$w" rev-parse HEAD 2>/dev/null)" != "$pin" ]; then
            rm -rf "$w"; git init -q "$w"
            git -C "$w" fetch -q --depth 1 "https://github.com/$url.git" "$pin"
            git -C "$w" checkout -q FETCH_HEAD
        fi
        [ "$(git -C "$w" rev-parse HEAD)" = "$pin" ] || { echo "$d: not at $pin" >&2; exit 1; }
    done
    echo "fetched" ;;
build)
    mkdir -p "$kb" "$area/wbuild" "$out"
    echo "$wifi_drivers" | while read -r d _ pin _; do
        [ "$(git -C "$area/wifi/$d" rev-parse HEAD 2>/dev/null)" = "$pin" ] || { echo "$d: not at $pin (run fetch)" >&2; exit 1; }
    done
    tree=$area/linux-5.10 stamp=$area/linux-5.10.patches
    [ "$(git -C "$tree" rev-parse HEAD)" = "$kernel_pin" ] || { echo "kernel: not at $kernel_pin (run fetch)" >&2; exit 1; }
    want=$( { echo "$kernel_pin"; cat /dev/null "$repo"/port/patches/kernel-5.10/*.patch; } | sha256sum | cut -d' ' -f1)
    if [ "$(cat "$stamp" 2>/dev/null)" != "$want" ]; then
        git -C "$tree" checkout -q -f HEAD -- .
        for p in "$repo"/port/patches/kernel-5.10/*.patch; do
            [ -e "$p" ] || continue
            git -C "$tree" apply --whitespace=nowarn "$p" || { echo "kernel patch failed: $p" >&2; exit 1; }
        done
        echo "$want" > "$stamp"
        echo "kernel: $kernel_pin + $(git -C "$tree" diff --name-only | grep -c .) patched file(s)"
    fi
    [ "$(cat "$kb/.pin" 2>/dev/null)" = "$kernel_pin $kernel_opts" ] || rm -f "$kb/.config"
    podman run --rm --network=none --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --memory=8g --pids-limit=4096 --tmpfs /tmp:rw,nosuid,nodev,size=2g \
        -v "$sdk:/sdk:ro,z" -v "$area/linux-5.10:/src:ro,z" -v "$kb:/kbuild:rw,z" \
        -v "$area/wifi:/wifi-src:ro,z" -v "$repo/port/patches:/patches:ro,z" -v "$area/wbuild:/wbuild:rw,z" -v "$out:/out:rw,z" \
        -e VARIANT="$variant" -e PIN="$kernel_pin $kernel_opts" -e OPTS="$kernel_opts" -e WIFI="$(echo "$wifi_drivers" | awk '{print $1 ":" $4}')" \
        "$iid" bash -euc '
        export ARCH=arm64 CROSS_COMPILE=/sdk/bin/aarch64-buildroot-linux-gnu- KBUILD_BUILD_USER=muos KBUILD_BUILD_HOST=r35s-port
        export KBUILD_BUILD_TIMESTAMP="2026-12-28"
        cd /src
        if [ ! -f /kbuild/.config ]; then
            make O=/kbuild rockchip_linux_defconfig rk3326_linux.config davos.config > /kbuild/config.log
            # shellcheck disable=SC2086 # words
            ./scripts/config --file /kbuild/.config $OPTS
            make O=/kbuild olddefconfig >> /kbuild/config.log
            grep -q "^CONFIG_COMPACTION=y" /kbuild/.config
            if [ "$VARIANT" = panfrost ]; then
                ./scripts/config --file /kbuild/.config -d MALI_BIFROST -e DRM_PANFROST -d DRM_PANFROST_DEBUGFS --set-str LOCALVERSION -DavOS2-pf
                make O=/kbuild olddefconfig >> /kbuild/config.log
                grep -q "^CONFIG_DRM_PANFROST=y" /kbuild/.config && ! grep -q "^CONFIG_MALI_BIFROST=y" /kbuild/.config
            fi
            echo "$PIN" > /kbuild/.pin
        fi
        make O=/kbuild -j"$(nproc)" Image modules > /kbuild/build.log 2>&1 || { tail -40 /kbuild/build.log; exit 1; }
        krel=$(cat /kbuild/include/config/kernel.release)
        stage=/tmp/stage; rm -rf $stage
        make -C /src O=/kbuild INSTALL_MOD_PATH=$stage INSTALL_MOD_STRIP=1 modules_install > /dev/null
        mkdir -p $stage/lib/modules/$krel/extra
        for w in $WIFI; do
            d=${w%%:*} ko=${w#*:}
            rm -rf /wbuild/$d && cp -a /wifi-src/$d /wbuild/$d
            for p in /patches/wifi-$d/*.patch; do # M21: per-driver fixes
                [ -e "$p" ] || continue
                patch -s -d /wbuild/$d -p1 < "$p" || { echo "$d: patch failed: $p"; exit 1; }
            done
            make -C /wbuild/$d KSRC=/kbuild KVER="$krel" CC=${CROSS_COMPILE}gcc -j"$(nproc)" modules > /wbuild/$d.log 2>&1 || { echo "$d failed"; tail -40 /wbuild/$d.log; exit 1; }
            ${CROSS_COMPILE}strip --strip-debug -o $stage/lib/modules/$krel/extra/$ko.ko /wbuild/$d/$ko.ko
        done
        rm -f $stage/lib/modules/$krel/build $stage/lib/modules/$krel/source
        depmod -b $stage $krel
        cp /kbuild/arch/arm64/boot/Image /out/Image; cp /kbuild/.config /out/config
        tar -C $stage --owner=0 --group=0 --sort=name --mtime=2026-12-28 -czf /out/modules-$krel.tar.gz lib
        echo "$krel" > /out/krel
        cd /out && sha256sum Image config modules-$krel.tar.gz > SHA256SUMS
        echo "built $krel Image $(stat -c %s Image) bytes, $(tar -tzf modules-$krel.tar.gz | grep -c "\.ko$") modules"'
    ;;
*) sed -n '6,14p' "$0" >&2; exit 2 ;;
esac
