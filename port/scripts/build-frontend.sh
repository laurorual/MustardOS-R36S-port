#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M25: build upstream's frontend (2612 Supernova: menu, Pickles, Wasabi,
# Chutney, muinput, daemons and tools) with upstream's own Makefile, the
# port's toolchain/sysroot (build/m3a) and port/patches/supernova.
#
#   build-frontend.sh fetch          external sources (network), checked by
#                                    upstream's sha256
#   build-frontend.sh build [2|3]    release build with SDL2 (default) or SDL3
#                                    -> build/m25/out-sdlN/opt/muos/frontend
#   build-frontend.sh clean [2|3]    drop the patched tree of that build
#   build-frontend.sh mkpatch NAME FILE...   write port/patches/supernova/NAME
#                                    from the edits in src-sdl2 (FILE relative
#                                    to it; a file belongs to one patch only)
#
# Source: build/m25/upstream/frontend at the pin. SDL3 and its satellites:
# build-sdl3.sh (build/m25/sdl3/prefix).
set -euo pipefail
shopt -s nullglob
repo=$(cd "$(dirname "$0")/../.." && pwd)
pin=$(awk '$1 == "muos-2612/frontend" {print $2}' "$repo/docs/upstream-revisions.txt")
up=$repo/build/m25/upstream/frontend area=$repo/build/m25
patches=$repo/port/patches/supernova
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
cmd=${1:-build}; sdl=${2:-2}; [ "$cmd" != mkpatch ] || sdl=2
src=$area/src-sdl$sdl stamp=$area/src-sdl$sdl.patches
mkdir -p "$area/ext" "$area/ccache" "$repo/build/logs"

want() { echo "$(cat /dev/null "$patches"/upstream/*.patch "$patches"/*.patch | sha256sum | cut -d' ' -f1)-$pin"; }
prepare() {
    local want p
    want=$(want)
    [ -d "$src" ] && [ "$(cat "$stamp" 2>/dev/null)" = "$want" ] && return 0
    [ "$(git -C "$up" rev-parse HEAD)" = "$pin" ] || { echo "$up is not at $pin" >&2; exit 1; }
    # keep the built external libraries (ffmpeg, mupdf...; the same for both SDLs)
    mkdir -p "$area/ext/prefix" "$area/ext/dist" "$area/ext/work" "$area/ext/src"
    rm -rf "$src" "$stamp"
    mkdir -p "$src"
    git -C "$up" archive HEAD | tar -x -C "$src"
    git -C "$src" init -q
    # upstream's later fixes, until a release has them: part of the base, so
    # the port's patches and mkpatch are written against them
    for p in "$patches"/upstream/*.patch; do
        git -C "$src" apply --whitespace=nowarn "$p" || { echo "patch failed: $p" >&2; rm -rf "$src"; exit 1; }
    done
    git -C "$src" add -A && git -C "$src" -c user.name=port -c user.email=port@localhost commit -qm pin
    for p in "$patches"/*.patch; do
        git -C "$src" apply --whitespace=nowarn "$p" || { echo "patch failed: $p" >&2; rm -rf "$src"; exit 1; }
    done
    git -C "$src" add -A && git -C "$src" -c user.name=port -c user.email=port@localhost commit -qm patches --allow-empty
    mkdir -p "$src"/external/{dist,prefix,work,src}
    echo "$want" > "$stamp"
}

ctr() { # NETWORK COMMAND...
    local net=$1; shift
    podman run --rm --network="$net" --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --memory=8g --pids-limit=2048 --tmpfs /tmp:rw,nosuid,nodev,size=1g \
        -v "$repo/build/m3a:/m3a:ro,z" -v "$src:/w:rw,z" -v "$area/ccache:/ccache:rw,z" \
        -v "$area/ext/dist:/w/external/dist:rw,z" -v "$area/ext/prefix:/w/external/prefix:rw,z" \
        -v "$area/ext/work:/w/external/work:rw,z" -v "$area/ext/src:/w/external/src:rw,z" \
        "${sdl3_mount[@]}" -w /w -e HOME=/tmp -e CCACHE_DIR=/ccache -e CCACHE_MAXSIZE=2G \
        -e SYSROOT=/m3a/output/host/aarch64-buildroot-linux-gnu/sysroot -e SDL_MAJOR="$sdl" -e DEVICE=GENERIC \
        -e ARCH_FLAGS='-mcpu=cortex-a35+crc+crypto -mtune=cortex-a35' \
        -e EXT_ARCH_FLAGS='-mcpu=cortex-a35+crc+crypto -mtune=cortex-a35' \
        "$iid" sh -euc '
            PATH=/m3a/output/host/bin:$PATH
            # the kernel headers of the SDK are 4.4: libdrm copies of <drm/*.h>,
            # newer uinput, gpio and fb (muinput asks the kernel at run time)
            mkdir -p /tmp/inc/linux; u=/usr/aarch64-linux-gnu/include/linux
            ln -s $u/uinput.h $u/gpio.h $u/fb.h $u/vesa.h $u/const.h /tmp/inc/linux/
            ln -s "$SYSROOT/usr/include/libdrm" /tmp/inc/drm
            export C_INCLUDE_PATH=${SDL3_INC:-}/tmp/inc
            export CROSS_COMPILE=/m3a/output/host/bin/aarch64-buildroot-linux-gnu-
            '"$*"
}
sdl3_mount=()
[ "$sdl" = 2 ] || sdl3_mount=(-v "$area/sdl3/prefix:/sdl3:ro,z" -e SDL3_INC=/sdl3/include: -e 'SDL3_LDFLAGS=-L/sdl3/lib -Wl,-rpath-link,/sdl3/lib' -e 'ARCH_LDLIBS=-Wl,-rpath-link,/sdl3/lib')

case $cmd in
fetch)
    prepare
    log=$repo/build/logs/frontend-ext-sdl$sdl.log
    ctr pasta 'external/build.sh' > "$log" 2>&1 || { tail -30 "$log" >&2; exit 1; }
    ls "$area/ext/prefix"/*/lib/*.a ;;
build)
    prepare
    out=$area/out-sdl$sdl/opt/muos/frontend log=$repo/build/logs/frontend-sdl$sdl.log
    ctr none 'make -k -j"$(nproc)" BUILD=release DEBUG=1' > "$log" 2>&1 ||
        { grep -nE ' error: |Error [0-9]|undefined reference|No rule' "$log" | cut -c1-220 | sed -n 1,30p >&2 || :; echo "log: $log" >&2; exit 1; }
    rm -rf "$out" && mkdir -p "$out"
    cp -a "$src/bin/." "$out/"
    find "$out" -name .gitkeep -delete
    echo "sdl$sdl: warnings=$(grep -c 'warning: ' "$log" || :) files=$(find "$out" -type f | wc -l) size=$(du -sh "$out" | cut -f1)" ;;
clean) rm -rf "$src" "$stamp" ;;
mkpatch)
    name=$2; shift 2
    root=$(git -C "$src" rev-list --max-parents=0 HEAD)
    # keep the text above the first diff
    head=$(sed '/^diff --git /,$d' "$patches/$name" 2>/dev/null || :)
    git -C "$src" add -AN .
    { [ -z "$head" ] || printf '%s\n\n' "$head"; git -C "$src" diff "$root" -- "$@"; } > "$patches/$name.tmp"
    mv "$patches/$name.tmp" "$patches/$name"
    echo "$name: $(grep -c '^@@' "$patches/$name") hunks"
    # every edit in a patch: the tree is what prepare would make, build on
    left=$(comm -23 <(git -C "$src" diff --name-only "$root" | sort) \
        <(sed -n 's#^diff --git a/.* b/##p' "$patches"/*.patch | sort -u))
    if [ -z "$left" ]; then want > "$stamp"; else echo "not in a patch yet: $left"; fi ;;
*) sed -n '2,20p' "$0"; exit 2 ;;
esac
