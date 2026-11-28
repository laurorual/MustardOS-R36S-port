#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# M18: RetroArch as MustardOS builds it (refs/muos/tool/build_retroarch.sh,
# device rk3326): master at a pinned commit (upstream builds master; its
# patches need it; upstream's retroarch-rk reports 1.21.0), the patches of tool/retroarch-patches without a device suffix or with
# _rk3326, upstream's configure flags; built against the port's SDK
# sysroot (upstream's binary needs FFmpeg 7, libass, libusb the port does
# not ship). Port differences: --disable-libshake (no rumble motor),
# --disable-xdelta (no liblzma in the sysroot),
# --disable-hid (no libusb), --disable-bluetooth (no bluez).
#   build-retroarch.sh fetch   network: the pinned tag -> build/m18/retroarch-src
#   build-retroarch.sh build   offline -> build/m18/retroarch/usr/bin/retroarch
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
tag=v1.21.0 rev=baee906ef35b99283f9a1a060a2ce5ac86159b63
gfx=$repo/build/phase4/graphics-config
src=$repo/build/m18/retroarch-src out=$repo/build/m18/retroarch/usr/bin
log=$repo/build/logs/retroarch-build.log
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
mkdir -p "$out" "${log%/*}"
case "${1:-}" in
fetch)
    if [ "$(git -C "$src" rev-parse HEAD 2>/dev/null)" != "$rev" ]; then
        rm -rf "$src"
        git init -q "$src" && git -C "$src" fetch -q --depth 1 https://github.com/libretro/RetroArch.git "$rev" && git -C "$src" -c advice.detachedHead=false checkout -q FETCH_HEAD
    fi
    [ "$(git -C "$src" rev-parse HEAD)" = "$rev" ] || { echo "RetroArch $tag is not $rev" >&2; exit 1; }
    git -C "$src" reset -q --hard && git -C "$src" clean -qfdx
    for p in "$repo"/port/patches/retroarch/*.patch; do
        git -C "$src" apply --whitespace=nowarn "$p" || { echo "$(basename "$p") does not apply" >&2; exit 1; }
        echo "applied $(basename "$p")"
    done ;;
build)
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,size=2g \
        -v "$gfx/output/host:/work/graphics-config/output/host:ro,z" \
        -v "$src:/src:rw,z" -v "$out:/out:rw,z" -w /src "$iid" sh -euc '
        sdk=/work/graphics-config/output/host t=$sdk/bin/aarch64-buildroot-linux-gnu-
        S=$sdk/aarch64-buildroot-linux-gnu/sysroot
        export PATH=$sdk/bin:$PATH CC=${t}gcc CXX=${t}g++ AR=${t}ar STRIP=${t}strip
        export CFLAGS="-mcpu=cortex-a35 -O2 -I$S/usr/include/freetype2 -fno-tree-vectorize"
        export CXXFLAGS="$CFLAGS" CPPFLAGS="-I$S/usr/include/freetype2" LDFLAGS="-L$S/usr/lib"
        export PKG_CONFIG=$sdk/bin/pkg-config PKG_CONF_PATH=$sdk/bin/pkg-config PKG_CONFIG_SYSROOT_DIR=$S
        export PKG_CONFIG_LIBDIR=$S/usr/lib/pkgconfig:$S/usr/share/pkgconfig
        ./configure --host=aarch64-buildroot-linux-gnu \
            --disable-xdelta --enable-sdl2 --enable-udev --enable-egl --enable-kms --enable-opengles \
            --disable-neon --disable-rbmp --disable-translate --disable-opengl --disable-glslang \
            --disable-nvda --disable-materialui --disable-systemd --disable-x11 --disable-xrandr \
            --disable-xinerama --disable-wayland --disable-cdrom --disable-libshake --disable-crtswitchres \
            --disable-hid --disable-vulkan --disable-qt --disable-pulse --disable-oss --enable-alsa \
            --enable-pipewire --enable-command --enable-threads --disable-bluetooth --disable-parport \
            --disable-ffmpeg
        make -j8
        $STRIP retroarch
        cp retroarch /out/retroarch.tmp && mv /out/retroarch.tmp /out/retroarch' > "$log" 2>&1 ||
        { tail -30 "$log" >&2; exit 1; }
    f=$out/retroarch
    echo "retroarch: $(sha256sum "$f" | cut -c1-16) ($(stat -c %s "$f") bytes)" ;;
*) sed -n '3,13p' "$0"; exit 2 ;;
esac
