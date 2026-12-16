#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M19 developer tool: the Khronos Vulkan loader and vulkaninfo
# for the 5.10 trial with libmali g29p1, cross-built
# with the Buildroot SDK at Buildroot 2025.02's versions (1.3.262, the
# tarball hashes from its package/*.hash). No X11/Wayland: the port has
# neither. Output: build/m19/vulkan/stage/usr/{lib,bin} for p3
# MUOS/kernel (see trial-kmods.sh).
#
#   build-vulkan-trial.sh fetch   network
#   build-vulkan-trial.sh build   offline, in the rootfs container
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
area=$repo/build/m19/vulkan br=$repo/build/phase4/buildroot
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
sdk=$repo/build/phase4/graphics-config/output/host
ver=1.3.262
mkdir -p "$area/dl"
case "${1:-}" in
fetch)
    for p in headers:Vulkan-Headers loader:Vulkan-Loader tools:Vulkan-Tools; do
        n=${p%%:*} gh=${p#*:} f=$area/dl/vulkan-${p%%:*}-$ver.tar.gz
        [ -f "$f" ] || curl -sfL -o "$f" "https://github.com/KhronosGroup/$gh/archive/v$ver/vulkan-$n-$ver.tar.gz"
        want=$(awk -v f="vulkan-$n-$ver.tar.gz" '$3 == f {print $2}' "$br/package/vulkan-$n/vulkan-$n.hash")
        echo "$want  $f" | sha256sum -c --quiet || { echo "hash mismatch: $f" >&2; rm -f "$f"; exit 1; }
    done
    echo fetched ;;
build)
    rm -rf "$area/src" "$area/stage"; mkdir -p "$area/src" "$area/stage"
    for n in headers loader tools; do tar -C "$area/src" -xzf "$area/dl/vulkan-$n-$ver.tar.gz"; done
    podman run --rm --network=none --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --memory=6g --tmpfs /tmp:rw,nosuid,nodev,size=1g \
        -v "$sdk:$sdk:ro,z" -v "$area:/v:rw,z" "$iid" bash -euc '
        tc='"$sdk"'/share/buildroot/toolchainfile.cmake cmake='"$sdk"'/bin/cmake
        export PATH='"$sdk"'/bin:$PATH
        cd /v/src
        b() { $cmake -G Ninja -S "$1" -B "$1/b" -DCMAKE_TOOLCHAIN_FILE=$tc -DCMAKE_BUILD_TYPE=Release \
              -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_PREFIX_PATH=/v/stage/usr -DCMAKE_FIND_ROOT_PATH=/v/stage "${@:2}" > "$1.log" 2>&1 &&
              ninja -C "$1/b" >> "$1.log" 2>&1 && DESTDIR=/v/stage ninja -C "$1/b" install >> "$1.log" 2>&1 ||
              { tail -30 "$1.log"; exit 1; }; }
        b Vulkan-Headers-*
        b Vulkan-Loader-* -DVULKAN_HEADERS_INSTALL_DIR=/v/stage/usr -DASSEMBLER_WORKS=FALSE -DLOADER_CODEGEN=OFF \
          -DBUILD_WSI_XCB_SUPPORT=OFF -DBUILD_WSI_XLIB_SUPPORT=OFF -DBUILD_WSI_WAYLAND_SUPPORT=OFF \
          -DBUILD_WSI_DIRECTFB_SUPPORT=OFF -DBUILD_WSI_SCREEN_QNX_SUPPORT=OFF -DBUILD_TESTS=OFF
        b Vulkan-Tools-* -DVULKAN_HEADERS_INSTALL_DIR=/v/stage/usr -DBUILD_ICD=OFF -DBUILD_CUBE=OFF -DBUILD_VULKANINFO=ON \
          -DBUILD_WSI_XCB_SUPPORT=OFF -DBUILD_WSI_XLIB_SUPPORT=OFF \
          -DBUILD_WSI_WAYLAND_SUPPORT=OFF -DBUILD_WSI_DIRECTFB_SUPPORT=OFF -DBUILD_TESTS=OFF
        rm -rf /v/stage/usr/include /v/stage/usr/share/vulkan/registry /v/stage/usr/lib/cmake /v/stage/usr/share/cmake
        '"$sdk"'/bin/aarch64-buildroot-linux-gnu-strip /v/stage/usr/bin/* /v/stage/usr/lib/libvulkan.so.1.*
        ls -la /v/stage/usr/bin /v/stage/usr/lib'
    ;;
*) sed -n '3,12p' "$0" >&2; exit 2 ;;
esac
