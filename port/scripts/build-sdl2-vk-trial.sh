#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M19 developer tool: the image's SDL2 (Buildroot 2025.02's 2.30.12, the
# port's port/patches/phase4-graphics/sdl2 patches, the firmware build's
# configure options) with --enable-video-vulkan, for the 5.10 trial with
# libmali g29p1 (SDL_Vulkan_* on KMSDRM through VK_KHR_display; SDL loads
# libvulkan.so.1 only when an app asks for Vulkan). Built with the
# firmware Buildroot SDK (build/m3a/output/host).
# Output: build/m19/sdl2-vk/stage/usr/lib/libSDL2-2.0.so.0* (p3
# MUOS/kernel/vulkan for the trial) and the SDK's headers stay as they are.
#
#   build-sdl2-vk-trial.sh build   offline, in the rootfs container
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
area=$repo/build/m19/sdl2-vk
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
sdk=$repo/build/m3a/output/host
tarball=$repo/build/phase4/rootfs-downloads/sdl2/SDL2-2.30.12.tar.gz
[ "${1:-}" = build ] || { sed -n '3,12p' "$0" >&2; exit 2; }
rm -rf "$area"; mkdir -p "$area/stage"
tar -C "$area" -xzf "$tarball"
for p in "$repo"/port/patches/phase4-graphics/sdl2/*.patch; do
    (cd "$area/SDL2-2.30.12" && git apply --whitespace=nowarn -p1 "$p") || { echo "patch failed: $p" >&2; exit 1; }
done
podman run --rm --network=none --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --memory=6g --tmpfs /tmp:rw,nosuid,nodev,size=1g \
    -v "$sdk:$sdk:ro,z" -v "$area:/s:rw,z" "$iid" bash -euc '
    unset PKG_CONFIG_LIBDIR PKG_CONFIG_SYSROOT_DIR PKG_CONFIG_PATH
    h='"$sdk"' t=aarch64-buildroot-linux-gnu
    export PATH=$h/bin:$PATH CC=$h/bin/$t-gcc CXX=$h/bin/$t-g++ PKG_CONFIG=$h/bin/pkg-config
    cd /s/SDL2-2.30.12
    ./configure --target=$t --host=$t --build=x86_64-pc-linux-gnu --prefix=/usr --exec-prefix=/usr \
        --disable-static --enable-shared --disable-rpath --disable-arts --disable-esd --disable-dbus \
        --disable-pulseaudio --disable-video-vivante --disable-video-cocoa --disable-video-metal \
        --disable-video-wayland --disable-video-dummy --disable-video-offscreen --enable-video-vulkan \
        --disable-video-directfb --disable-ime --disable-ibus --disable-fcitx --disable-joystick-mfi \
        --disable-directx --disable-xinput --disable-wasapi --disable-hidapi-joystick --disable-hidapi-libusb \
        --disable-joystick-virtual --disable-render-d3d --enable-libudev --disable-sse --disable-3dnow \
        --disable-video-rpi --disable-video-x11 --without-x --disable-video-opengl --enable-video-opengles \
        --enable-video-opengles1 --enable-video-opengles2 --enable-alsa --enable-video-kmsdrm > /s/configure.log 2>&1 ||
        { tail -20 /s/configure.log; exit 1; }
    for d in SDL_VIDEO_VULKAN SDL_VIDEO_DRIVER_KMSDRM; do grep -q "^#define $d 1" include/SDL_config.h || { echo "no $d"; exit 1; }; done
    make -j"$(nproc)" > /s/build.log 2>&1 || { tail -30 /s/build.log; exit 1; }
    make DESTDIR=/s/stage install > /s/install.log 2>&1
    $h/bin/$t-strip /s/stage/usr/lib/libSDL2-2.0.so.0.*
    ls -la /s/stage/usr/lib/ | grep libSDL2-2'
