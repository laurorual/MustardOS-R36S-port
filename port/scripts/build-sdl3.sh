#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M25: SDL3 and its image/mixer/ttf libraries for the Supernova frontend, at
# the versions and with the patches of upstream's roux recipes. Without its
# g350 button order (volume keys first): the port's one board/sdl_map has the
# order of plain SDL 2 and 3, and with the patch START reached no game.
#
#   build-sdl3.sh fetch   network: tarballs, checked by sha256
#   build-sdl3.sh build   -> build/m25/sdl3/prefix
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
area=$repo/build/m25/sdl3 dl=$repo/build/m25/sdl3/dl log=$repo/build/logs/sdl3.log
roux=$repo/build/m25/upstream/roux/packages/patches
own=$repo/port/patches/sdl3
gh=https://github.com/libsdl-org
inputs="60311d7eb782ba4db8dcf29c01c25e04071973a464a31dd96016dcdbe3ec9427 SDL3-3.4.22 $gh/SDL/releases/download/release-3.4.22
081f583c499b34e0b573d84b7e13cdb6f74328eb35510e1a38504f22a20f7ebb SDL3_image-3.4.10 $gh/SDL_image/releases/download/release-3.4.10
21ae2d101350e0aae075383c01a51aa5a66f18bf87181fd83df1707926b50569 SDL3_mixer-3.2.6 $gh/SDL_mixer/releases/download/release-3.2.6
63547d58d0185c833213885b635a2c0548201cc8f301e6587c0be1a67e1e045d SDL3_ttf-3.2.2 $gh/SDL_ttf/releases/download/release-3.2.2"
mkdir -p "$dl"
# git apply outside any repository (the host has no patch command)
pa() { (cd "$1" && GIT_CEILING_DIRECTORIES=$(dirname "$1") git apply --whitespace=nowarn "$2"); }

case ${1:-} in
fetch)
    while read -r sha n url; do
        [ -s "$dl/$n.tar.gz" ] || curl -sSfL --retry 2 -o "$dl/$n.tar.gz" "$url/$n.tar.gz"
        echo "$sha  $dl/$n.tar.gz" | sha256sum -c --quiet
    done <<< "$inputs"
    echo fetched ;;
build)
    s=$area/src; rm -rf "$s" "$area/prefix"; mkdir -p "$s" "$area/prefix"
    while read -r sha n _; do
        echo "$sha  $dl/$n.tar.gz" | sha256sum -c --quiet
        tar -C "$s" -xzf "$dl/$n.tar.gz"
    done <<< "$inputs"
    for p in "$roux"/sdl3/*.patch "$own"/*.patch; do
        [ ! -e "$p" ] || pa "$s/SDL3-3.4.22" "$p"
    done
    for p in "$roux"/sdl3-image/*.patch; do pa "$s/SDL3_image-3.4.10" "$p"; done
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --memory=8g --tmpfs /tmp:rw,nosuid,nodev,exec \
        -v "$repo/build/m3a/output/host:$repo/build/m3a/output/host:ro,z" \
        -v "$s:/s:rw,z" -v "$area/prefix:/sdl3:rw,z" -e H="$repo/build/m3a/output/host" \
        "$(cat "$repo/build/phase4/rootfs-container.iid")" bash -euc '
unset PKG_CONFIG_LIBDIR PKG_CONFIG_SYSROOT_DIR PKG_CONFIG_PATH
export PATH=$H/bin:$PATH CCACHE_DISABLE=1 X=aarch64-buildroot-linux-gnu
O="-O3 -mcpu=cortex-a35 -ffile-prefix-map=/s=."
b() { local d=$1; shift
    cmake -G Ninja -S /s/$d -B /s/$d/b -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_TOOLCHAIN_FILE=$H/share/buildroot/toolchainfile.cmake \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_FLAGS="$O" -DCMAKE_CXX_FLAGS="$O" -DCMAKE_PREFIX_PATH=/sdl3 \
        -DCMAKE_FIND_ROOT_PATH="$H/$X/sysroot;/sdl3" -DCMAKE_INSTALL_PREFIX=/sdl3 -DCMAKE_INSTALL_LIBDIR=lib "$@"
    ninja -C /s/$d/b install; }
cd /s/SDL3-3.4.22
# dlopened GBM: the Mali file name of the SDK is not the one of the firmware
sed -i "/DYNAMIC_GBM /s/[$][{]GBM_LIB_SONAME[}]/libgbm.so.1/" cmake/sdlchecks.cmake
grep -qF libgbm.so.1 cmake/sdlchecks.cmake
# the GBM 10.4 header has no LINEAR flag; CURSOR buffers take gbm_bo_write
sed -i "s/ | GBM_BO_USE_LINEAR);/);/" src/video/kmsdrm/SDL_kmsdrmmouse.c
b SDL3-3.4.22 -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF -DSDL_RPATH=OFF \
    -DSDL_KMSDRM=ON -DSDL_KMSDRM_SHARED=ON -DSDL_OPENGL=OFF -DSDL_OPENGLES=ON -DSDL_VULKAN=ON -DSDL_RENDER_VULKAN=OFF \
    -DSDL_RENDER_GPU=OFF -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_RPI=OFF -DSDL_VIVANTE=OFF \
    -DSDL_OPENVR=OFF -DSDL_OFFSCREEN=ON -DSDL_ALSA=ON -DSDL_PIPEWIRE=ON -DSDL_PULSEAUDIO=ON -DSDL_JACK=OFF -DSDL_SNDIO=OFF \
    -DSDL_OSS=OFF -DSDL_LIBURING=OFF -DSDL_FRIBIDI=OFF -DSDL_LIBTHAI=OFF -DSDL_IBUS=OFF -DSDL_DBUS=OFF -DSDL_LIBUDEV=ON \
    -DSDL_HIDAPI_LIBUSB=OFF
b SDL3_image-3.4.10 -DSDLIMAGE_SAMPLES=OFF -DSDLIMAGE_TESTS=OFF -DSDLIMAGE_VENDORED=OFF -DSDLIMAGE_DEPS_SHARED=OFF \
    -DSDLIMAGE_BACKEND_STB=OFF -DSDLIMAGE_PNG=ON -DSDLIMAGE_PNG_LIBPNG=ON -DSDLIMAGE_JPG=ON -DSDLIMAGE_WEBP=OFF \
    -DSDLIMAGE_AVIF=OFF -DSDLIMAGE_JXL=OFF -DSDLIMAGE_TIF=OFF -DSDLIMAGE_SVG=OFF
# no FluidSynth in the SDK: MIDI menu music stays off, as with our SDL2_mixer
b SDL3_mixer-3.2.6 -DSDLMIXER_EXAMPLES=OFF -DSDLMIXER_TESTS=OFF -DSDLMIXER_VENDORED=OFF -DSDLMIXER_DEPS_SHARED=OFF \
    -DSDLMIXER_OPUS=OFF -DSDLMIXER_MOD=OFF -DSDLMIXER_MIDI=OFF -DSDLMIXER_WAVPACK=OFF -DSDLMIXER_GME=OFF \
    -DSDLMIXER_VORBIS_STB=ON -DSDLMIXER_VORBIS_VORBISFILE=OFF -DSDLMIXER_VORBIS_TREMOR=OFF -DSDLMIXER_FLAC_LIBFLAC=OFF \
    -DSDLMIXER_FLAC_DRFLAC=ON -DSDLMIXER_MP3_DRMP3=ON -DSDLMIXER_MP3_MPG123=OFF
b SDL3_ttf-3.2.2 -DSDLTTF_SAMPLES=OFF -DSDLTTF_VENDORED=OFF -DSDLTTF_HARFBUZZ=ON -DSDLTTF_PLUTOSVG=OFF
cd /sdl3/lib && $X-strip --strip-unneeded libSDL3*.so.0.*
' > "$log" 2>&1 || { tail -40 "$log"; echo "failed (log $log)" >&2; exit 1; }
    grep -hE "define SDL_(VIDEO_DRIVER|AUDIO_DRIVER|VIDEO_RENDER|VIDEO_VULKAN)" "$s"/SDL3-3.4.22/b/include-config-*/build_config/SDL_build_config.h
    rm -rf "$s"
    ls -lL "$area"/prefix/lib/libSDL3*.so.0 ;;
*) sed -n '3,8p' "$0"; exit 2 ;;
esac
