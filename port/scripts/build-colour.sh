#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M22: muos-colour (port/utils/muos-colour.c, the colour temperature node on
# the VOP gamma LUT) for the rootfs: build/m22/colour/tree/usr/bin/muos-colour,
# then pin it: firmware-inputs.py pin-file port/packaging/firmware-inputs.json
#   /usr/bin/muos-colour build/m22/colour/tree/usr/bin/muos-colour
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
gfx=$repo/build/phase4/graphics-config
out=$repo/build/m22/colour/tree/usr/bin
log=$repo/build/logs/colour-build.log
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
mkdir -p "$out" "${log%/*}"
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev \
    -v "$gfx/output/host:/work/graphics-config/output/host:ro,z" \
    -v "$repo/port/utils:/src:ro,z" -v "$out:/out:rw,z" "$iid" sh -euc '
    cc=/work/graphics-config/output/host/bin/aarch64-buildroot-linux-gnu-gcc
    $cc -mcpu=cortex-a35 -std=gnu11 -O2 -pipe -Wall -Wextra -Werror -fstack-protector-strong \
        -D_FORTIFY_SOURCE=2 -fno-ident /src/muos-colour.c -o /out/muos-colour.tmp \
        -Wl,-z,relro,-z,now -s
    mv /out/muos-colour.tmp /out/muos-colour' > "$log" 2>&1 || { tail -30 "$log" >&2; exit 1; }
echo "${out#"$repo"/}/muos-colour: $(sha256sum "$out/muos-colour" | cut -c1-16) ($(stat -c %s "$out/muos-colour") bytes)"
