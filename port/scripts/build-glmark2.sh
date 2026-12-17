#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M24 (decision 80) developer tool: glmark2 2023.01 (Buildroot 2025.02's
# version and hash), flavor drm-glesv2 (GBM + EGL + GLES2 on KMS), a GPU
# benchmark that runs the same on libmali (g29p1, 5.10 kbase) and on Mesa
# Panfrost (the -pf trial kernel). Cross-built with the firmware Buildroot
# SDK in the rootfs container; never in the image.
# Output: build/m24/glmark2/stage/usr/{bin,share/glmark2}; on the device
# run with --data-path <p3 copy>/share/glmark2.
#
#   build-glmark2.sh fetch   network
#   build-glmark2.sh build   offline
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
area=$repo/build/m24/glmark2
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
sdk=$repo/build/m3a/output
tgz=$area/glmark2-2023.01.tar.gz want=8fece3fc323b643644a525be163dc4931a4189971eda1de8ad4c1712c5db3d67
mkdir -p "$area"
case ${1:-} in
fetch)
    [ -s "$tgz" ] || curl -sfL -o "$tgz" https://github.com/glmark2/glmark2/archive/2023.01/glmark2-2023.01.tar.gz
    [ "$(sha256sum < "$tgz" | cut -d' ' -f1)" = $want ] || { echo "glmark2 tarball sha256 differs" >&2; exit 1; }
    echo fetched ;;
build)
    [ "$(sha256sum < "$tgz" | cut -d' ' -f1)" = $want ]
    rm -rf "$area/src" "$area/b" "$area/stage"; mkdir -p "$area/src" "$area/stage"
    tar -C "$area/src" -xzf "$tgz" --strip-components=1
    podman run --rm --network=none --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --memory=4g --tmpfs /tmp:rw,nosuid,nodev,size=1g \
        -v "$sdk:/m3a/output:ro,z" -v "$area:/s:rw,z" "$iid" bash -euc '
        h=/m3a/output/host; export PATH=$h/bin:$PATH
        cd /s/src
        meson setup /s/b --cross-file $h/etc/meson/cross-compilation.conf --prefix=/usr \
            --buildtype=release -Dflavors=drm-glesv2 > /s/setup.log 2>&1 || { tail -30 /s/setup.log; exit 1; }
        ninja -C /s/b > /s/build.log 2>&1 || { tail -40 /s/build.log; exit 1; }
        DESTDIR=/s/stage ninja -C /s/b install > /s/install.log 2>&1
        $h/bin/aarch64-buildroot-linux-gnu-strip /s/stage/usr/bin/glmark2-es2-drm'
    du -sh "$area/stage" ;;
*) sed -n '3,12p' "$0" >&2; exit 2 ;;
esac
