#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M10 item 5: the model DTBs (port/packaging/models.txt): each pinned
# dArkOSen DTB plus the port's DT deltas, nothing else:
#   - /aliases mmc0 = slot 1 (dwmmc@ff370000), mmc1 = slot 2
#     (dwmmc@ff380000): kernel patch 0009 numbers the cards by them, the
#     root is /dev/mmcblk0p2 (hardware-findings "Linux mmc numbering")
#   - no GPU 600 MHz OPP (dArkOSen's overclock; the port's GPU tops out at
#     520 MHz on every model, as on Panel 0)
# A derived line "ID +BASE NODE:PROP=N NAME..." (BASE listed above it) is
# BASE's DTB with one more delta, the u32 PROP of NODE set to N, shown as
# NAME (2026-11-27: Panel 4 with vfront-porch 16, a user's dArkOSen DTB).
# M22: the clone models (dArkOSen's clone/ folders, rg351v board) also pin
# their U-Boot control DTB, a line "ID@uboot SHA256 PATH" below the model's
# own (every clone/ model needs one; copied unchanged). Their names end in
# " (clone)". Their RK817 codec loses use-ext-amplifier (3 of 13 set it):
# the port's SPK_HP path then drives the class-D speaker output and the
# HP/line output that an external amp takes, so both wirings play (a
# Variant 1 Panel 3 A whose stock DTB has no such flag was silent with it).
# M19 (decision 79): 13 models read their volume keys through 4.4's
# rk_keys ("rockchip,key": SAR-ADC values); 5.10 has no such driver, so the
# same keys go into a /muos-adc-keys node for 5.10's adc-keys (10-bit ADC
# over 1.8 V; idle reads 1.8 V). 4.4 has no adc-keys driver: no double keys.
# Issue #3 (2026-12-18): a board whose PMIC has a "vcc_wifi" regulator has a
# built-in Wi-Fi chip (the R36S-V30: RTL8188EUS, 1 of 35 models). dArkOSen
# keeps the host controllers (usb@ff340000 EHCI, usb@ff350000 OHCI) off on
# every model; there they are turned on, so a chip wired to the PHY's
# host-port (okay on every model) enumerates. A chip on the OTG bus instead
# is handled at run time (muos-network worker: old_scheme_first, as
# dArkOSen's Wi-Fi manager does).
#   make-dtb-model.sh OUTDIR   writes OUTDIR/ID.dtb, its source OUTDIR/ID.dts
#                              and OUTDIR/ID.dts.diff (dts-delta.py lines),
#                              OUTDIR/ID.uboot.dtb for a clone model,
#                              prints "ID SHA256 NAME" per model
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
list=$repo/port/packaging/models.txt src=$repo/refs/darkosen/boot/dtb
out=$(realpath -m "$1"); mkdir -p "$out"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
# pinned inputs, copied so the container sees plain names
while read -r id want path; do
    case "$id" in ''|'#'*) continue ;; esac
    if [ "${id%@uboot}" != "$id" ]; then
        m=${id%@uboot}
        [ -f "$work/$m.in.dtb" ] || { echo "make-dtb-model: $id: model $m not above it" >&2; exit 1; }
        [ "$(sha256sum < "$src/$path" | cut -d' ' -f1)" = "$want" ] ||
            { echo "make-dtb-model: $path does not match its pin" >&2; exit 1; }
        cp "$src/$path" "$work/$m.uboot"
        continue
    fi
    if [ "${want#+}" != "$want" ]; then
        base=${want#+} delta=${path%% *}
        [ -f "$work/$base.in.dtb" ] || { echo "make-dtb-model: $id: base $base not above it" >&2; exit 1; }
        case "$delta" in /*:*=*) ;; *) echo "make-dtb-model: $id: bad delta $delta" >&2; exit 1 ;; esac
        cp "$work/$base.in.dtb" "$work/$id.in.dtb"; printf '%s\n' "$delta" > "$work/$id.delta"
        printf '%s\t%s\n' "$id" "${path#* }" >> "$work/names"
        continue
    fi
    [ "$(sha256sum < "$src/$path" | cut -d' ' -f1)" = "$want" ] ||
        { echo "make-dtb-model: $path does not match its pin" >&2; exit 1; }
    cp "$src/$path" "$work/$id.in.dtb"
    n=${path%/*}; c=; case $path in clone/*) c=' (clone)'; : > "$work/$id.clone" ;; esac
    printf '%s\t%s%s\n' "$id" "${n#*/}" "$c" >> "$work/names"
done < "$list"
for f in "$work"/*.clone; do
    [ -e "$f" ] || continue
    m=$(basename "$f" .clone)
    [ -f "$work/$m.uboot" ] || { echo "make-dtb-model: clone model $m has no @uboot line" >&2; exit 1; }
done
podman run --rm --network=none -v "$work:/d:z" localhost/muos-r35s-phase4-kernel:20261024 sh -euc '
cd /d
for in in *.in.dtb; do
    id=${in%.in.dtb}; o=$id.dtb
    cp "$in" "$o"
    for n in /dwmmc@ff370000 /dwmmc@ff380000; do
        fdtget -l "$o" "$n" > /dev/null 2>&1 || fdtget "$o" "$n" compatible > /dev/null ||
            { echo "$id: no $n" >&2; exit 1; }
    done
    fdtget -p "$o" /aliases > /dev/null 2>&1 || fdtput -c "$o" /aliases
    fdtput -t s "$o" /aliases mmc0 /dwmmc@ff370000
    fdtput -t s "$o" /aliases mmc1 /dwmmc@ff380000
    ! fdtget -l "$o" /gpu-opp-table/opp-600000000 > /dev/null 2>&1 &&
        ! fdtget "$o" /gpu-opp-table/opp-600000000 opp-hz > /dev/null 2>&1 ||
        fdtput -r "$o" /gpu-opp-table/opp-600000000
    if [ -f "$id.delta" ]; then
        d=$(cat "$id.delta"); np=${d%%=*}
        fdtput -t u "$o" "${np%:*}" "${np##*:}" "${d#*=}"
    fi
    # M22: clones drop use-ext-amplifier (see the header)
    c=/i2c@ff180000/pmic@20/codec
    if [ -f "$id.uboot" ] && fdtget "$o" $c use-ext-amplifier > /dev/null 2>&1; then
        fdtput -d "$o" $c use-ext-amplifier
    fi
    # issue #3: built-in Wi-Fi (a vcc_wifi regulator) -> host controllers on
    r=/i2c@ff180000/pmic@20/regulators
    for n in $(fdtget -l "$o" $r 2>/dev/null); do
        [ "$(fdtget "$o" "$r/$n" regulator-name 2>/dev/null)" = vcc_wifi ] || continue
        for u in /usb@ff340000 /usb@ff350000; do
            [ "$(fdtget "$o" $u status)" = okay ] || fdtput -t s "$o" $u status okay
        done
        : > "$id.wifi"; break
    done
    for n in $(fdtget -l "$o" /); do
        [ "$(fdtget "$o" "/$n" compatible 2>/dev/null)" = rockchip,key ] || continue
        [ "$(fdtget "$o" "/$n" status 2>/dev/null || echo okay)" = okay ] || continue
        k=/muos-adc-keys
        fdtput -c "$o" $k
        fdtput -t s "$o" $k compatible adc-keys
        fdtput -t u "$o" $k io-channels $(fdtget -t u "$o" "/$n" io-channels)
        fdtput -t s "$o" $k io-channel-names buttons
        fdtput -t u "$o" $k keyup-threshold-microvolt 1800000
        fdtput -t u "$o" $k poll-interval "$(fdtget -t u "$o" "/$n" poll-interval 2>/dev/null || echo 50)"
        ! fdtget "$o" "/$n" autorepeat > /dev/null 2>&1 || fdtput -t s "$o" $k autorepeat ""
        for c in $(fdtget -l "$o" "/$n"); do
            v=$(fdtget -t u "$o" "/$n/$c" rockchip,adc_value 2>/dev/null) || continue
            fdtput -c "$o" $k/$c
            fdtput -t s "$o" $k/$c label "$(fdtget "$o" "/$n/$c" label)"
            fdtput -t u "$o" $k/$c linux,code "$(fdtget -t u "$o" "/$n/$c" linux,code)"
            fdtput -t u "$o" $k/$c press-threshold-microvolt $((v * 1800000 / 1024))
        done
    done
    dtc -q -I dtb -O dts -o "$id.in.dts" "$in"; dtc -q -I dtb -O dts -o "$id.dts" "$o"
done'
# Only the aliases and the removed OPP (its node and a __symbols__ entry
# naming it) may differ (dts-delta.py: structural, exact).
while IFS=$'\t' read -r id name; do
    d=$work/$id.dts.diff
    python3 "$repo/port/scripts/dts-delta.py" "$work/$id.in.dts" "$work/$id.dts" > "$d"
    extra='^$'
    if [ -f "$work/$id.delta" ]; then # exactly its one extra property
        dl=$(cat "$work/$id.delta"); np=${dl%%=*}
        extra="^prop ${np%:*} ${np##*:}: <0x[0-9a-f]+> => <$(printf '0x%x' "${dl#*=}")>\$"
        grep -qE "$extra" "$d" || { echo "make-dtb-model: $id: delta $dl not applied" >&2; exit 1; }
    fi
    usb='^$' # issue #3: the two host controllers, only on a vcc_wifi board
    if [ -f "$work/$id.wifi" ]; then
        usb='^prop /usb@ff3[45]0000 status: "disabled" => "okay"$'
        [ "$(grep -cE "$usb" "$d")" = 2 ] || { echo "make-dtb-model: $id: host controllers not enabled" >&2; exit 1; }
    fi
    bad=$(grep -vE -e "$extra" -e "$usb" -e '^\+node /muos-adc-keys(/[a-z0-9-]+)?$' -e '^prop /muos-adc-keys(/[a-z0-9-]+)? [a-z,-]+: <none> => ' -e '^prop /i2c@ff180000/pmic@20/codec use-ext-amplifier: .* => <none>$' -e '^prop /aliases mmc0: <none> => "/dwmmc@ff370000"$|^prop /aliases mmc1: <none> => "/dwmmc@ff380000"$|^-node /gpu-opp-table/opp-600000000$|^prop /__symbols__ [a-z0-9_]+: "/gpu-opp-table/opp-600000000" => <none>$' "$d" || :)
    [ -z "$bad" ] || { echo "make-dtb-model: $id: unexpected DTB diff:" >&2; echo "$bad" | head >&2; exit 1; }
    # added, or already the same (the clone DTBs carry them)
    [ "$(grep -c '^prop /aliases mmc[01]: ' "$d")" = 2 ] || {
        awk '/^\taliases \{/,/^\t\};/' "$work/$id.dts" | grep -q 'mmc0 = "/dwmmc@ff370000";' &&
            awk '/^\taliases \{/,/^\t\};/' "$work/$id.dts" | grep -q 'mmc1 = "/dwmmc@ff380000";'
    } || { echo "make-dtb-model: $id: aliases not added" >&2; exit 1; }
    cp "$work/$id.dtb" "$out/$id.dtb"; cp "$work/$id.dts" "$out/$id.dts"; cp "$d" "$out/$id.dts.diff"
    if [ -f "$work/$id.uboot" ]; then cp "$work/$id.uboot" "$out/$id.uboot.dtb"; else rm -f "$out/$id.uboot.dtb"; fi
    printf '%s %s %s\n' "$id" "$(sha256sum < "$out/$id.dtb" | cut -d' ' -f1)" "$name"
done < "$work/names"
