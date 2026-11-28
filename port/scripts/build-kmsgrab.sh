#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M15: build port/utils/muos-kmsgrab.c (the KMS screen grab; also
# /opt/muos/frontend/mufbset for upstream's Remote View) with the SDK's
# cross compiler, offline, into build/m15/kmsgrab/tree/usr/bin/muos-kmsgrab.
# The image takes it as a pinned input:
#   firmware-inputs.py pin-file port/packaging/firmware-inputs.json \
#       /usr/bin/muos-kmsgrab build/m15/kmsgrab/tree/usr/bin/muos-kmsgrab
# (and /opt/muos/frontend/mufbset from the same file)
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
gfx=$repo/build/phase4/graphics-config
out=$repo/build/m15/kmsgrab/tree/usr/bin
log=$repo/build/logs/kmsgrab-build.log
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
mkdir -p "$out" "${log%/*}"
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev \
    -v "$gfx/output/host:/work/graphics-config/output/host:ro,z" \
    -v "$repo/port/utils:/src:ro,z" -v "$out:/out:rw,z" "$iid" sh -euc '
    h=/work/graphics-config/output/host
    s=$h/aarch64-buildroot-linux-gnu/sysroot
    $h/bin/aarch64-buildroot-linux-gnu-gcc -mcpu=cortex-a35 -std=c11 -O2 -pipe -Wall -Wextra -Werror \
        -fstack-protector-strong -D_FORTIFY_SOURCE=2 -fno-ident -I$s/usr/include/libdrm \
        /src/muos-kmsgrab.c -o /out/muos-kmsgrab.tmp -ldrm -lpng16 -Wl,-z,relro,-z,now -s
    mv /out/muos-kmsgrab.tmp /out/muos-kmsgrab' > "$log" 2>&1 || { tail -30 "$log" >&2; exit 1; }
f=$out/muos-kmsgrab
echo "muos-kmsgrab: $(sha256sum "$f" | cut -c1-16) ($(stat -c %s "$f") bytes)"
