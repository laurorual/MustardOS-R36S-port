#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M3b: build the boot chain (kernel Image, DTB, U-Boot) from pinned sources.
#
#   build-boot.sh kernel-ref   from scratch: must reproduce the M2 card's Image
#                              and DTB byte for byte (once; ~15 min)
#   build-boot.sh kernel       + m3b-kernel.fragment, port/patches/kernel and the port DTS
#                              (incremental); Module.symvers must equal the
#                              reference, so the pinned modules stay valid
#   build-boot.sh uboot-ref    must reproduce the M2 card's uboot.img
#   build-boot.sh uboot        the M3b boot-records U-Boot
#   build-boot.sh all          kernel + uboot
#   build-boot.sh extra-modules  M20: modules the pinned kernel config lacks
#                              (m20-kernel-modules.fragment, e.g. FunctionFS
#                              for Direct Link) built in a reflinked copy of
#                              the m3b kernel output -> build/m20/kmods/ (also
#                              pinned modules a kernel patch changes); only
#                              the embedded config (kernel/configs.o) may differ
#                              in the Image (the pinned one stays) and
#                              Module.symvers may only gain symbols
#   build-boot.sh modules-check  M6: the modules of the last kernel build
#                              against the pinned ones (firmware inputs):
#                              identical after --strip-debug, except the
#                              __DATE__/__TIME__ strings of the Realtek
#                              drivers (Linaro 6.3 ignores SOURCE_DATE_EPOCH)
#
# Outputs in build/m3b/boot: Image, rk3326-muos-r35s-panel0.dtb, uboot.img,
# kernel.config, SHA256SUMS. Containers: the Phase 4 kernel container with
# the pinned Linaro 6.3.1; build/phase4 (sources) is mounted read-only.
# shellcheck disable=SC2016 # the container scripts expand inside the container
set -euo pipefail
export LC_ALL=C
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
work=$repo/build/phase4 m3b=$repo/build/m3b out=$repo/build/m3b/boot
dev=$repo/port/device/rk-r35s-p0
# The M2 card's boot assets (identical to the Phase 4 outputs).
ref_image=780935823cb8c86e4330c8c8157ebb4005fb5580e68e72c4b0c4e480bab42d2f
ref_dtb=496bbe3591f8619f059ebc384277ecdd17fd41f956aef40de20afb46b92d5b49
ref_uboot=$work/uboot-sd/probe.3utahq01/package.ou1j44x6/uboot.img
mkdir -p "$m3b/logs" "$m3b/kernel-output" "$out"
iid=$(cat "$work/kernel-container.iid")
[ "$iid" = "$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["container_image_id"])' "$dev/phase4-uboot-sources.json")" ]
[ -z "$(git -C "$work/linux-base" status --porcelain --untracked-files=no)" ]
kepoch=$(git -C "$work/linux-base" show -s --format=%ct HEAD)

ctr() { # the common sandbox; extra -v/-e options, then the script
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --memory=8g --pids-limit=2048 --tmpfs /tmp:rw,nosuid,nodev,size=2g "$@"
}

# The m3b kernel builds from build/m3b/linux-src: a reflinked copy of the
# pinned linux-base (mtimes kept, so the incremental output only rebuilds
# what the patches touch) with port/patches/kernel/*.patch applied. The
# copy is redone when the patch set changes; files a dropped patch
# restored are touched so make rebuilds them too. kernel-ref keeps the
# pristine tree.
kernel_src() {
    local src=$m3b/linux-src stamp=$m3b/linux-src.patches want old new p
    want=$(cat /dev/null "$repo"/port/patches/kernel/*.patch 2>/dev/null | sha256sum | cut -d' ' -f1)
    [ -d "$src" ] && [ "$(head -n1 "$stamp" 2>/dev/null)" = "$want" ] && return 0
    old=$(tail -n +2 "$stamp" 2>/dev/null || :)
    rm -rf "$src" "$stamp"
    cp -a --reflink=always "$work/linux-base" "$src"
    for p in "$repo"/port/patches/kernel/*.patch; do
        [ -e "$p" ] || continue
        git -C "$src" apply --whitespace=nowarn "$p" || { echo "kernel patch failed: $p" >&2; rm -rf "$src"; exit 1; }
    done
    new=$(git -C "$src" diff --name-only)
    (cd "$src" && for p in $old $new; do [ ! -e "$p" ] || touch "$p"; done)
    printf '%s\n%s\n' "$want" "$new" > "$stamp"
    echo "kernel: source = linux-base + $(printf '%s\n' "$new" | grep -c .) patched file(s)"
}

kernel() { # MODE=ref|m3b
    local mode=$1 srcmnt=()
    [ "$mode" = ref ] || { kernel_src; srcmnt=(-v "$m3b/linux-src:/work/linux-base:ro,z"); }
    ctr -v "$work:/work:ro,z" "${srcmnt[@]}" -v "$m3b/kernel-output:/work/kernel-output:rw,z" -v "$out:/out:rw,z" \
        -v "$repo/port:/port:ro,z" -e SOURCE_DATE_EPOCH="$kepoch" -e MODE="$mode" -e JOBS="${JOBS:-$(nproc)}" \
        -w /work/linux-base "$iid" sh -euc '
        export ARCH=arm64 CROSS_COMPILE=/work/linaro6/bin/aarch64-linux-gnu-
        export KBUILD=/work/kernel-output  # the in-tree esp8089 Makefile needs it
        export KBUILD_BUILD_USER=muos KBUILD_BUILD_HOST=r35s-port KBUILD_BUILD_VERSION=1
        export KBUILD_BUILD_TIMESTAMP="$(date -u --date="@$SOURCE_DATE_EPOCH" "+%a %b %d %T UTC %Y")"
        mk() { make O=/work/kernel-output HOSTCFLAGS="-O2 -fcommon" "$@"; }
        dtb() { # the kernel cmd_dtc, outside the read-only tree
            L=/work/linux-base
            ${CROSS_COMPILE}gcc -E -nostdinc -I$L/arch/arm64/boot/dts -I$L/scripts/dtc/include-prefixes \
                -I$L/drivers/of/testcase-data -I$L/arch/arm64/boot/dts/rockchip -undef -D__DTS__ \
                -x assembler-with-cpp -o /tmp/dt.tmp "$1"
            /work/kernel-output/scripts/dtc/dtc -O dtb -o "$2" -b 0 -i $L/arch/arm64/boot/dts/rockchip/ -@ \
                -Wno-unit_address_vs_reg -Wno-simple_bus_reg -Wno-unit_address_format -Wno-pci_bridge \
                -Wno-pci_device_bus_num -Wno-pci_device_reg /tmp/dt.tmp
        }
        cd /work/linux-base
        mk rg351p_tweaked_defconfig
        frags=/port/device/rk-r35s-p0/phase4-bsp.fragment
        [ "$MODE" = ref ] || frags="$frags /port/device/rk-r35s-p0/m3b-kernel.fragment"
        (cd /work/kernel-output && /work/linux-base/scripts/kconfig/merge_config.sh -m .config $frags)
        mk olddefconfig
        mk -j"$JOBS" Image modules
        [ "$(mk -s kernelrelease)" = 4.4.189-muos-r35s-p4 ]
        if [ "$MODE" = ref ]; then
            cp /work/kernel-output/Module.symvers /out/ref.Module.symvers
            cp /work/kernel-output/arch/arm64/boot/Image /out/ref.Image
            dtb /work/linux-base/arch/arm64/boot/dts/rockchip/rk3326-muos-r35s-panel0.dts /out/ref.dtb
        else
            cmp /work/kernel-output/Module.symvers /out/ref.Module.symvers
            cp /work/kernel-output/arch/arm64/boot/Image /out/Image
            cp /work/kernel-output/.config /out/kernel.config
            dtb /port/device/rk-r35s-p0/rk3326-muos-r35s-panel0.dts /out/rk3326-muos-r35s-panel0.dtb
        fi' > "$m3b/logs/kernel-$mode.log" 2>&1 || { tail -20 "$m3b/logs/kernel-$mode.log"; exit 1; }
    if [ "$mode" = ref ]; then
        [ "$(sha256sum < "$out/ref.Image" | cut -d' ' -f1)" = "$ref_image" ] || { echo 'kernel-ref: Image differs from the card' >&2; exit 1; }
        [ "$(sha256sum < "$out/ref.dtb" | cut -d' ' -f1)" = "$ref_dtb" ] || { echo 'kernel-ref: DTB differs from the card' >&2; exit 1; }
        echo 'kernel-ref: Image and DTB identical to the M2 card'
    else
        python3 "$repo/port/scripts/bootrec.py" image-fits "$out/Image"
        echo "kernel: Image $(sha256sum < "$out/Image" | cut -c1-16) DTB $(sha256sum < "$out/rk3326-muos-r35s-panel0.dtb" | cut -c1-16); Module.symvers = reference"
    fi
}

uboot() { # PROFILE=ref|boot
    local profile=$1 dir=$m3b/uboot-$1
    python3 "$repo/port/scripts/uboot-tree.py" "$profile" "$dir" > "$m3b/logs/uboot-$profile.log"
    # Same in-container path as the Phase 4 probe that built the card's U-Boot.
    ctr -v "$work/linaro6:/work/linaro6:ro,z" -v "$dir:/work/uboot-sd/probe.3utahq01:rw,z" \
        -e SOURCE_DATE_EPOCH="$(cat "$dir/source_date_epoch")" "$iid" sh -euc '
        export KBUILD_BUILD_USER=muos KBUILD_BUILD_HOST=r35s-port
        export CROSS_COMPILE=/work/linaro6/bin/aarch64-linux-gnu-
        s=/work/uboot-sd/probe.3utahq01
        cd $s/source
        make O=$s/output HOSTCFLAGS="-O2 -fcommon" muos_r35s_panel0_sd_defconfig
        make O=$s/output HOSTCFLAGS="-O2 -fcommon" -j6 u-boot.bin u-boot.dtb System.map u-boot.cfg
        cd $s && output/tools/loaderimage --pack --uboot output/u-boot.bin uboot.img 0x00200000 --size 1024 4
        ' >> "$m3b/logs/uboot-$profile.log" 2>&1 || { tail -20 "$m3b/logs/uboot-$profile.log"; exit 1; }
    if [ "$profile" = ref ]; then
        cmp "$dir/uboot.img" "$ref_uboot" || { echo 'uboot-ref: uboot.img differs from the card' >&2; exit 1; }
        echo 'uboot-ref: uboot.img identical to the M2 card'
    else
        grep -q ' do_muos_boot$' "$dir/output/System.map" || { echo 'uboot: muos_boot missing' >&2; exit 1; }
        cp "$dir/uboot.img" "$out/uboot.img"
        echo "uboot: uboot.img $(sha256sum < "$out/uboot.img" | cut -c1-16)"
    fi
}

case "${1:-}" in
kernel-ref) kernel ref ;;
kernel) [ -f "$out/ref.Module.symvers" ] || { echo 'run kernel-ref first' >&2; exit 1; }; kernel m3b ;;
uboot-ref) uboot ref ;;
uboot) uboot boot ;;
all) "$0" kernel; "$0" uboot ;;
extra-modules)
    kernel_src
    x=$repo/build/m20/kernel-extra kout=$repo/build/m20/kmods
    rm -rf "$x" "$kout"; mkdir -p "$kout"
    cp -a --reflink=always "$m3b/kernel-output" "$x"
    ctr -v "$work:/work:ro,z" -v "$m3b/linux-src:/work/linux-base:ro,z" -v "$x:/work/kernel-output:rw,z" \
        -v "$repo/port:/port:ro,z" -e SOURCE_DATE_EPOCH="$kepoch" -e JOBS="${JOBS:-$(nproc)}" \
        -w /work/linux-base "$iid" sh -euc '
        export ARCH=arm64 CROSS_COMPILE=/work/linaro6/bin/aarch64-linux-gnu-
        export KBUILD=/work/kernel-output
        export KBUILD_BUILD_USER=muos KBUILD_BUILD_HOST=r35s-port KBUILD_BUILD_VERSION=1
        export KBUILD_BUILD_TIMESTAMP="$(date -u --date="@$SOURCE_DATE_EPOCH" "+%a %b %d %T UTC %Y")"
        mk() { make O=/work/kernel-output HOSTCFLAGS="-O2 -fcommon" "$@"; }
        (cd /work/kernel-output && /work/linux-base/scripts/kconfig/merge_config.sh -m .config /port/device/rk-r35s-p0/m20-kernel-modules.fragment)
        mk olddefconfig
        mk -j"$JOBS" Image modules
        [ "$(mk -s kernelrelease)" = 4.4.189-muos-r35s-p4 ]' > "$m3b/logs/kernel-extra.log" 2>&1 || { tail -20 "$m3b/logs/kernel-extra.log"; exit 1; }
    # The Image embeds its .config (IKCONFIG, /proc/config.gz): it may only
    # differ by that; no other built-in object may be rebuilt
    if ! cmp -s "$x/arch/arm64/boot/Image" "$out/Image"; then
        # objects of the listed modules (a patched module source) may rebuild
        # too, and built-in ones the source copy touched if they come out the same
        mods=$(sed -n 's/^# module: \(.*\)\.ko$/\1.o/p' "$dev/m20-kernel-modules.fragment" | tr '\n' '|')
        built=$(grep -E '^  CC  ' "$m3b/logs/kernel-extra.log" | awk '{print $2}' | grep -v '\.mod\.o$' |
            grep -vxE "${mods%|}" | sort -u |
            while read -r o; do cmp -s "$x/$o" "$m3b/kernel-output/$o" || echo "$o"; done | tr '\n' ' ')
        [ "$built" = "kernel/configs.o " ] || { echo "extra-modules: built-in code rebuilt: $built" >&2; exit 1; }
        echo "extra-modules: Image differs only by the embedded config (not used: the pinned Image stays)"
    fi
    if diff <(sort "$out/../kernel-output/Module.symvers") <(sort "$x/Module.symvers") | grep -q '^<'; then
        echo 'extra-modules: Module.symvers lost or changed symbols' >&2; exit 1
    fi
    for m in $(sed -n 's/^# module: //p' "$dev/m20-kernel-modules.fragment"); do
        install -D -m 0644 "$x/$m" "$kout/lib/modules/4.4.189-muos-r35s-p4/kernel/$m"
        "$work/linaro6/bin/aarch64-linux-gnu-strip" --strip-debug "$kout/lib/modules/4.4.189-muos-r35s-p4/kernel/$m"
        echo "module: $m $(sha256sum < "$kout/lib/modules/4.4.189-muos-r35s-p4/kernel/$m" | cut -c1-16)"
    done
    rm -rf "$x" ;;
modules-check)
    pin=$repo/build/phase4/probe-modules/lib/modules/4.4.189-muos-r35s-p4/kernel
    strip=$work/linaro6/bin/aarch64-linux-gnu-strip tmp=$(mktemp -d)
    same=0 dated=0 bad=0
    while IFS= read -r f; do
        b=$m3b/kernel-output/$f
        if cmp -s "$pin/$f" "$b"; then same=$((same + 1)); continue; fi
        "$strip" --strip-debug -o "$tmp/a.ko" "$b" 2>/dev/null || { echo "missing: $f"; bad=$((bad + 1)); continue; }
        if cmp -s "$pin/$f" "$tmp/a.ko"; then same=$((same + 1)); continue; fi
        # Same size and only date/time strings apart: a __DATE__/__TIME__ build.
        if [ "$(stat -c %s "$pin/$f")" = "$(stat -c %s "$tmp/a.ko")" ] &&
            ! diff <(strings "$pin/$f") <(strings "$tmp/a.ko") | grep '^[<>]' |
                grep -q -v -E '^[<>] ([0-9]{2}:[0-9]{2}:[0-9]{2}|[A-Z][a-z]{2} [ 0-9][0-9] [0-9]{4})$'; then
            dated=$((dated + 1)); echo "build date only: $f"
        else
            bad=$((bad + 1)); echo "DIFFERS: $f"
        fi
    done < <(cd "$pin" && find . -name '*.ko' | sort)
    rm -rf "$tmp"
    echo "modules-check: $same identical, $dated differ in the build date only, $bad other"
    [ "$bad" = 0 ] ;;
*) sed -n '3,18p' "$0"; exit 2 ;;
esac
if [ -f "$out/Image" ] && [ -f "$out/uboot.img" ]; then
    (cd "$out" && sha256sum Image rk3326-muos-r35s-panel0.dtb uboot.img kernel.config > SHA256SUMS)
fi
