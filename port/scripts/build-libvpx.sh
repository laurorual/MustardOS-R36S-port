#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# M17: libvpx 1.13.1 (soname libvpx.so.8, BSD-3-Clause) for upstream's
# OpenBOR builds (MustardOS/internal share/emulator/openbor links
# libvpx.so.8; Buildroot's libvpx 1.16 is libvpx.so.11, another ABI).
# Decoders only (OpenBOR plays WebM intros), no tools or examples.
#   build-libvpx.sh fetch   network: the pinned tag -> build/m17/libvpx-src
#   build-libvpx.sh build   offline -> build/m17/libvpx/usr/lib/libvpx.so.8
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
tag=v1.13.1 rev=10b9492dcf05b652e2e4b370e205bd605d421972
gfx=$repo/build/phase4/graphics-config
src=$repo/build/m17/libvpx-src out=$repo/build/m17/libvpx/usr/lib
log=$repo/build/logs/libvpx-build.log
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
mkdir -p "$out" "${log%/*}"
case "${1:-}" in
fetch)
    if [ "$(git -C "$src" rev-parse HEAD 2>/dev/null)" != "$rev" ]; then
        rm -rf "$src"
        git init -q "$src" && git -C "$src" fetch -q --depth 1 https://github.com/webmproject/libvpx.git "$rev" &&
            git -C "$src" -c advice.detachedHead=false checkout -q FETCH_HEAD
    fi
    [ "$(git -C "$src" rev-parse HEAD)" = "$rev" ] || { echo "libvpx $tag is not $rev" >&2; exit 1; }
    git -C "$src" clean -qfdx ;;
build)
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,size=1g \
        -v "$gfx/output/host:/work/graphics-config/output/host:ro,z" \
        -v "$src:/src:ro,z" -v "$out:/out:rw,z" "$iid" sh -euc '
        sdk=/work/graphics-config/output/host
        export PATH=$sdk/bin:$PATH CROSS=aarch64-buildroot-linux-gnu-
        export CFLAGS="-mcpu=cortex-a35 -O2" CXXFLAGS="-mcpu=cortex-a35 -O2"
        mkdir -p /tmp/b && cd /tmp/b
        /src/configure --target=armv8-linux-gcc --prefix=/usr --enable-shared --disable-static \
            --enable-pic --disable-examples --disable-tools --disable-docs --disable-unit-tests \
            --disable-vp8-encoder --disable-vp9-encoder --enable-vp8-decoder --enable-vp9-decoder
        make -j8
        f=libvpx.so.8.0.1
        ${CROSS}strip "$f"
        cp "$f" /out/libvpx.so.8.tmp && mv /out/libvpx.so.8.tmp /out/libvpx.so.8' > "$log" 2>&1 ||
        { tail -30 "$log" >&2; exit 1; }
    f=$out/libvpx.so.8
    echo "libvpx.so.8: $(sha256sum "$f" | cut -c1-16) ($(stat -c %s "$f") bytes)" ;;
*) sed -n '3,9p' "$0"; exit 2 ;;
esac
