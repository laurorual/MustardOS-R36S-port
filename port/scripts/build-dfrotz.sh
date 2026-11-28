#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M14: build dfrotz (Frotz's dumb-terminal interpreter, GPL-2.0+) for
# upstream's "Frotz" external core (ext-frotz: Z-machine text adventures in
# Mustard Terminal) from the pinned tag with the SDK's cross compiler,
# offline, into build/m15/frotz/out/dfrotz. The image takes it as a pinned
# input:
#   firmware-inputs.py pin-file port/packaging/firmware-inputs.json \
#       /opt/muos/bin/dfrotz build/m15/frotz/out/dfrotz
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
tag=2.55 rev=acf205585a9472d27c07c0fe62da4b8bc89d1ec7
url=https://gitlab.com/DavidGriffith/frotz.git
gfx=$repo/build/phase4/graphics-config
area=$repo/build/m15/frotz src=$repo/build/m15/frotz/src out=$repo/build/m15/frotz/out
log=$repo/build/logs/dfrotz-build.log
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
mkdir -p "$area" "$out" "${log%/*}"
if [ "$(git -C "$src" rev-parse HEAD 2>/dev/null)" != "$rev" ]; then
    rm -rf "$src"
    git -c advice.detachedHead=false clone -q --depth 1 --branch "$tag" "$url" "$src"
    [ "$(git -C "$src" rev-parse HEAD)" = "$rev" ] || { echo "frotz $tag is not $rev" >&2; exit 1; }
fi
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev \
    -v "$gfx/output/host:/work/graphics-config/output/host:ro,z" \
    -v "$src:/src:rw,z" -v "$out:/out:rw,z" -w /src "$iid" sh -euc '
    h=/work/graphics-config/output/host/bin
    make clean > /dev/null 2>&1 || :
    make -j8 dumb CC="$h/aarch64-buildroot-linux-gnu-gcc" AR="$h/aarch64-buildroot-linux-gnu-ar" \
        RANLIB="$h/aarch64-buildroot-linux-gnu-ranlib" \
        CFLAGS="-mcpu=cortex-a35 -O2 -pipe -fstack-protector-strong -D_FORTIFY_SOURCE=2 -fno-ident" \
        LDFLAGS="-Wl,-z,relro,-z,now -s"
    cp dfrotz /out/dfrotz.tmp && mv /out/dfrotz.tmp /out/dfrotz' > "$log" 2>&1 || { tail -30 "$log" >&2; exit 1; }
f=$out/dfrotz
echo "dfrotz $tag: $(sha256sum "$f" | cut -c1-16) ($(stat -c %s "$f") bytes)"
