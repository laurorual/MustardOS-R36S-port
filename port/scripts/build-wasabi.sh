#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# M17: Wasabi, upstream's media player (frontend/video -> muxmedia), as
# upstream builds it: its own static FFmpeg 9 (external/ffmpeg-video.sh,
# libavfilter included) and the static tracker/chiptune decoders (libopenmpt,
# libgme, libsidplayfp, libvgmstream) and OpenSSL, from upstream's
# external/*.sh at the pinned frontend commit (versions and SHA256 in those
# scripts), linked into one executable with --exclude-libs,ALL, so the
# root's shared FFmpeg (libmuxcom) is untouched.
#   build-wasabi.sh deps    copy external/ to build/m17/external and build the
#                           static libraries (network: the scripts fetch
#                           their pinned tarballs)
#   build-wasabi.sh build   compile muxmedia against the release frontend
#                           libraries -> build/m17/wasabi/opt/muos/frontend/muxmedia
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
gfx=$repo/build/phase4/graphics-config
area=$repo/build/m17 ext=$repo/build/m17/external
src=$repo/build/m4c/frontend-libs/src/frontend
rel=$repo/build/m4c/frontend-libs/release/opt/muos/frontend
out=$area/wasabi/opt/muos/frontend
log=$repo/build/logs/wasabi-build.log
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
mkdir -p "$area" "$out" "${log%/*}"
run() { # NET SCRIPT
    podman run --rm --network="$1" --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,size=2g \
        -v "$gfx/output/host:/work/graphics-config/output/host:ro,z" \
        -v "$area:/m17:rw,z" -v "$src:/frontend:ro,z" -v "$rel:/rel:ro,z" "$iid" sh -euc '
        sdk=/work/graphics-config/output/host
        export PATH=$sdk/bin:$PATH CROSS_COMPILE=$sdk/bin/aarch64-buildroot-linux-gnu-
        export SYSROOT=$sdk/aarch64-buildroot-linux-gnu/sysroot DEVICE=R35S EXT_JOBS=8
        export EXT_ARCH_FLAGS="-mcpu=cortex-a35 -O2"
        export PKG_CONFIG_LIBDIR=$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig PKG_CONFIG_SYSROOT_DIR=$SYSROOT
        '"$2" >> "$log" 2>&1 || { tail -30 "$log" >&2; exit 1; }
}
case "${1:-}" in
deps)
    : > "$log"
    if [ ! -d "$ext" ]; then cp -a --reflink=auto "$repo/refs/muos/frontend/external" "$ext"; fi
    run pasta 'cd /m17/external && sh ./build.sh openssl libopenmpt libgme libsidplayfp libvgmstream ffmpeg-video'
    du -sh "$ext/prefix" ;;
build)
    run none '
        p=/m17/external/prefix/R35S v=$p/video
        cc=${CROSS_COMPILE}gcc
        mkdir -p /tmp/o
        cd /frontend/video
        objs=
        for f in $(sed -n "/^SRC := /,/^OBJ/p" Makefile | sed "s/^SRC := //; /^OBJ/d; s/\\\\//g"); do
            o=/tmp/o/$(echo "$f" | tr / _).o
            $cc --sysroot=$SYSROOT -mcpu=cortex-a35 -std=c11 -O2 -pipe -D_GNU_SOURCE -DTEST_IMAGE=0 -DMUOS_RELEASE \
                -fPIE -ffunction-sections -fdata-sections -fstack-protector-strong -Wall -Wno-unused-function \
                -Wno-format-zero-length -Wno-format-truncation -ffile-prefix-map=/frontend=. \
                -isystem $v/include -isystem $p/include -I. -I.. -I../module -I../module/ui -I../vendor \
                -I../vendor/plutosvg/source -I../vendor/plutosvg/plutovg/include \
                -Icore -Icontent -Isettings -Istate -Iui -Ivideo \
                $(pkg-config --cflags sdl2 SDL2_mixer SDL2_image libcurl) -c "$f" -o "$o"
            objs="$objs $o"
        done
        $cc --sysroot=$SYSROOT -mcpu=cortex-a35 $objs -o /m17/wasabi/opt/muos/frontend/muxmedia \
            -L/rel/lib -lui -lmuxcom -lmuxmod -lplutosvg \
            $(pkg-config --libs sdl2 SDL2_mixer SDL2_image SDL2_ttf libcurl) -lGLESv2 -lEGL \
            -Wl,--start-group $v/lib/libavfilter.a $v/lib/libavformat.a $v/lib/libavcodec.a $v/lib/libswscale.a \
            $v/lib/libswresample.a $v/lib/libavutil.a $p/lib/libopenmpt.a $p/lib/libgme.a $p/lib/libsidplayfp.a \
            $p/lib/libvgmstream.a $p/lib/libssl.a $p/lib/libcrypto.a -Wl,--end-group \
            -Wl,-Bstatic -lstdc++ -Wl,-Bdynamic -lz -ldl -lm -lpthread -latomic \
            -Wl,--exclude-libs,ALL -pie -Wl,--gc-sections -Wl,-z,relro,-z,now \
            -Wl,--enable-new-dtags,-rpath,\$ORIGIN/lib -s'
    f=$out/muxmedia
    echo "muxmedia: $(sha256sum "$f" | cut -c1-16) ($(stat -c %s "$f") bytes)" ;;
*) sed -n '3,16p' "$0"; exit 2 ;;
esac
