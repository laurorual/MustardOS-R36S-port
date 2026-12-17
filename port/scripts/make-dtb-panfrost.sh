#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M24 (decision 80) developer tool: a copy of a port DTB whose GPU node
# DRM Panfrost binds (the 5.10 Panfrost trial kernel, build-kernel-510.sh
# K510_VARIANT=panfrost): compatible "rockchip,px30-mali", "arm,mali-bifrost"
# (the kbase BSP DTB says arm,malit602 ... mali-midgard) and the interrupt
# names in lower case (job, mmu, gpu; kbase reads JOB, MMU, GPU). Clock,
# power domain, mali-supply and the OPP table stay as they are. The GPU
# leaves soc-thermal's cooling map (map1): Panfrost registers a devfreq
# cooling device without a power model and the power_allocator governor
# oopses on it (devfreq_cooling_power2state NULL dereference at the first
# passive trip, then a panic; seen on the first trial boot).
#   make-dtb-panfrost.sh IN.dtb OUT.dtb
set -euo pipefail
[ $# -eq 2 ] || { sed -n '3,9p' "$0" >&2; exit 2; }
in=$(realpath "$1") out=$(realpath -m "$2")
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cp "$in" "$work/in.dtb"
podman run --rm --network=none -v "$work:/d:z" localhost/muos-r35s-phase4-kernel:20261024 sh -euc '
cd /d; cp in.dtb out.dtb; g=/gpu@ff400000
[ "$(fdtget -t s out.dtb $g interrupt-names)" = "GPU MMU JOB" ] || { echo "unexpected interrupt-names" >&2; exit 1; }
fdtput -t s out.dtb $g compatible rockchip,px30-mali arm,mali-bifrost
fdtput -t s out.dtb $g interrupt-names gpu mmu job
m=/thermal-zones/soc-thermal/cooling-maps/map1
[ "$(fdtget -t x out.dtb $m cooling-device | cut -d" " -f1)" = "$(fdtget -t x out.dtb $g phandle)" ] ||
    { echo "soc-thermal map1 is not the GPU" >&2; exit 1; }
fdtput -r out.dtb $m
fdtget -t s out.dtb $g compatible'
cp "$work/out.dtb" "$out"
