#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M19 (P2 measurement): the dArkOSen 5.10 BSP kernel (djparentx
# dArkOSen-BSP-kernel, branch DavOS-5.10) as a trial-kernel candidate.
# Its config notes say it boots with the 4.4 DTBs (the port's own Panel 0
# DTB), as dArkOSen's 5.10 builds do.
#
#   build-kernel-510.sh fetch   network: shallow clones at the pins below
#   build-kernel-510.sh build   offline, in the rootfs container with the
#                               Buildroot SDK's cross gcc: Image, modules,
#                               the out-of-tree 8821cu (the bench Wi-Fi
#                               dongle; SSH depends on it)
#
# Same configuration as DavOS's CI (.github/workflows/build.yml):
# rockchip_linux_defconfig + rk3326_linux.config + darkosen.config.
# Outputs: build/m19/out/{Image,config,modules-<krel>.tar.gz} with the
# modules under lib/modules/<krel> (8821cu in extra/), SHA256SUMS.
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
area=$repo/build/m19 out=$repo/build/m19/out
kernel_pin=5f929b8162d0d7a6ab683faadd396dbbc5c22f3c # DavOS-5.10, 2026-11
wifi_pin=bda65aac150d2cde0df9603206eec23a6f3b77c4   # morrownr/8821cu-20210916 (DavOS CI)
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
sdk=$repo/build/phase4/graphics-config/output/host
mkdir -p "$area" "$out" "$repo/build/logs"
case "${1:-}" in
fetch)
    [ -d "$area/linux-5.10/.git" ] || git clone -q --depth=1 --single-branch -b DavOS-5.10 \
        https://github.com/djparentx/dArkOSen-BSP-kernel "$area/linux-5.10"
    [ "$(git -C "$area/linux-5.10" rev-parse HEAD)" = "$kernel_pin" ] || { echo "kernel: not at $kernel_pin" >&2; exit 1; }
    if [ ! -d "$area/8821cu/.git" ]; then
        git init -q "$area/8821cu"
        git -C "$area/8821cu" fetch -q --depth 1 https://github.com/morrownr/8821cu-20210916.git "$wifi_pin"
        git -C "$area/8821cu" checkout -q FETCH_HEAD
    fi
    [ "$(git -C "$area/8821cu" rev-parse HEAD)" = "$wifi_pin" ] || { echo "8821cu: not at $wifi_pin" >&2; exit 1; }
    echo "fetched" ;;
build)
    mkdir -p "$area/kbuild" "$area/wbuild"
    podman run --rm --network=none --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --memory=8g --pids-limit=4096 --tmpfs /tmp:rw,nosuid,nodev,size=2g \
        -v "$sdk:/sdk:ro,z" -v "$area/linux-5.10:/src:ro,z" -v "$area/kbuild:/kbuild:rw,z" \
        -v "$area/8821cu:/wifi-src:ro,z" -v "$area/wbuild:/wbuild:rw,z" -v "$out:/out:rw,z" \
        "$iid" bash -euc '
        export ARCH=arm64 CROSS_COMPILE=/sdk/bin/aarch64-buildroot-linux-gnu- KBUILD_BUILD_USER=muos KBUILD_BUILD_HOST=r35s-port
        export KBUILD_BUILD_TIMESTAMP="2026-11-29"
        cd /src
        [ -f /kbuild/.config ] || make O=/kbuild rockchip_linux_defconfig rk3326_linux.config darkosen.config > /kbuild/config.log
        make O=/kbuild -j"$(nproc)" Image modules > /kbuild/build.log 2>&1 || { tail -40 /kbuild/build.log; exit 1; }
        krel=$(cat /kbuild/include/config/kernel.release)
        rm -rf /wbuild/src && cp -a /wifi-src /wbuild/src
        make -C /wbuild/src KSRC=/kbuild KVER="$krel" CC=${CROSS_COMPILE}gcc -j"$(nproc)" modules > /wbuild/build.log 2>&1 || { tail -40 /wbuild/build.log; exit 1; }
        stage=/tmp/stage; rm -rf $stage
        make -C /src O=/kbuild INSTALL_MOD_PATH=$stage INSTALL_MOD_STRIP=1 modules_install > /dev/null
        mkdir -p $stage/lib/modules/$krel/extra
        ${CROSS_COMPILE}strip --strip-debug -o $stage/lib/modules/$krel/extra/8821cu.ko /wbuild/src/8821cu.ko
        rm -f $stage/lib/modules/$krel/build $stage/lib/modules/$krel/source
        depmod -b $stage $krel
        cp /kbuild/arch/arm64/boot/Image /out/Image; cp /kbuild/.config /out/config
        tar -C $stage --owner=0 --group=0 --sort=name --mtime=2026-11-29 -czf /out/modules-$krel.tar.gz lib
        echo "$krel" > /out/krel
        cd /out && sha256sum Image config modules-$krel.tar.gz > SHA256SUMS
        echo "built $krel Image $(stat -c %s Image) bytes, $(tar -tzf modules-$krel.tar.gz | grep -c "\.ko$") modules"'
    ;;
*) sed -n '6,14p' "$0" >&2; exit 2 ;;
esac
