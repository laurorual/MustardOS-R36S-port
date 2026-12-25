#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# v1.1.1: build port/utils/muos-levelbar.c (the volume/brightness bar that
# muos-frontend preloads into ports, applications and the official PICO-8)
# with the SDK's cross compiler, offline, into
# build/m12/levelbar/tree/usr/lib/muos-levelbar.so, and since v1.1.3 (T3
# round 6) with the armhf Buildroot's compiler (build-armhf.sh build) into
# .../usr/lib32/muos-levelbar.so for the 32-bit ports. The image takes both as
# pinned inputs (the same for usr/lib32):
#   firmware-inputs.py pin-file port/packaging/firmware-inputs.json \
#       /usr/lib/muos-levelbar.so build/m12/levelbar/tree/usr/lib/muos-levelbar.so
#   firmware-inputs.py store port/packaging/firmware-inputs.json build/m3a/inputs
# Quick test: device.sh push it to /run and bind-mount it over the file.
# M19: the aarch64 build also holds the Vulkan layer (muos-levelbar-vk.c,
# -DLEVELBAR_VULKAN) with the Khronos headers 1.3.262 that
# build-vulkan-trial.sh fetch checks (build/m19/vulkan/src); its manifest
# is the image's /usr/share/vulkan/implicit_layer.d/muos_levelbar.json
# (port/device/rk-r35s-p0/rootfs), an implicit layer since 5.10 is the
# default kernel (decision 79).
#   build-levelbar.sh shaders   first writes port/utils/muos-levelbar-spv.h
#     again from muos-levelbar.{vert,frag} (needs DavStation's libshaderc,
#     build/m8/davstation/deps; only after a change of the shaders)
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
gfx=$repo/build/phase4/graphics-config
out=$repo/build/m12/levelbar/tree/usr/lib
log=$repo/build/logs/levelbar-build.log
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
vkh=$repo/build/m19/vulkan/src/Vulkan-Headers-1.3.262/include
[ -f "$vkh/vulkan/vk_layer.h" ] || { echo "no Vulkan headers: run build-vulkan-trial.sh fetch" >&2; exit 1; }
mkdir -p "$out" "${log%/*}"
if [ "${1:-}" = shaders ]; then
    deps=$repo/build/m8/davstation/deps
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec \
        -v "$gfx/output/host:/work/graphics-config/output/host:ro,z" \
        -v "$repo/port/utils:/src:ro,z" -v "$deps:/deps:ro,z" "$iid" sh -euc '
        h=/work/graphics-config/output/host; sys=$h/aarch64-buildroot-linux-gnu/sysroot
        $h/bin/aarch64-buildroot-linux-gnu-gcc -O1 -Wall -Wextra -Werror -I/deps/include /src/spirv-header.c \
            -o /tmp/spirv-header -L/deps/lib -lshaderc_shared -Wl,--allow-shlib-undefined
        cd /src; qemu-aarch64 -L "$sys" -E LD_LIBRARY_PATH=/deps/lib:/lib:/usr/lib \
            /tmp/spirv-header muos-levelbar.vert muos-levelbar.frag' > "$log.spv"
    mv "$log.spv" "$repo/port/utils/muos-levelbar-spv.h"
fi
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev \
    -v "$gfx/output/host:/work/graphics-config/output/host:ro,z" \
    -v "$repo/port/utils:/src:ro,z" -v "$vkh:/vkh:ro,z" -v "$out:/out:rw,z" "$iid" sh -euc '
    cc=/work/graphics-config/output/host/bin/aarch64-buildroot-linux-gnu-gcc
    $cc -mcpu=cortex-a35 -std=c11 -O2 -pipe -Wall -Wextra -Werror -fstack-protector-strong \
        -D_FORTIFY_SOURCE=2 -fno-ident -shared -fPIC -fvisibility=default -DLEVELBAR_VULKAN -I/vkh \
        /src/muos-levelbar.c -o /out/muos-levelbar.so.tmp -ldl -Wl,-z,relro,-z,now -s
    mv /out/muos-levelbar.so.tmp /out/muos-levelbar.so' > "$log" 2>&1 || { tail -30 "$log" >&2; exit 1; }
out32=${out%/lib}/lib32 armhf=$repo/build/m20/armhf/output/host
mkdir -p "$out32"
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev \
    -v "$armhf:/work/armhf-host:ro,z" \
    -v "$repo/port/utils:/src:ro,z" -v "$out32:/out:rw,z" "$iid" sh -euc '
    cc=/work/armhf-host/bin/arm-buildroot-linux-gnueabihf-gcc
    $cc -mcpu=cortex-a35 -mfpu=neon-fp-armv8 -mfloat-abi=hard -marm -std=c11 -O2 -pipe \
        -Wall -Wextra -Werror -fstack-protector-strong \
        -D_FORTIFY_SOURCE=2 -fno-ident -shared -fPIC -fvisibility=default \
        /src/muos-levelbar.c -o /out/muos-levelbar.so.tmp -ldl -Wl,-z,relro,-z,now -s
    mv /out/muos-levelbar.so.tmp /out/muos-levelbar.so' >> "$log" 2>&1 || { tail -30 "$log" >&2; exit 1; }
for l in "$out/muos-levelbar.so" "$out32/muos-levelbar.so"; do
    echo "${l#"$repo"/}: $(sha256sum "$l" | cut -c1-16) ($(stat -c %s "$l") bytes)"
done
