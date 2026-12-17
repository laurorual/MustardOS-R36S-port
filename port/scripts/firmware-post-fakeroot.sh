#!/bin/sh
# SPDX-License-Identifier: MIT
# Buildroot post-fakeroot script: runs on the per-filesystem copy of the
# target (buildroot-fs/ext2/target), so what it moves out stays in the
# incremental TARGET_DIR for the next build ($1 is that copy).
# Round 19 (p2 space): the image's libretro cores and standalone emulators
# go into gzip squashfs packs (both kernels read gzip): 340 + 176 MB in
# folders, ~83 + 73 MB packed. S05muos-kernel-stack mounts them over the
# empty folders left here; Core Management and muos-extra install to p3.
set -eu
for p in core emulator; do
    d=$1/opt/muos/share/$p
    [ -n "$(ls -A "$d")" ] || { echo "post-fakeroot: $d is empty" >&2; exit 1; }
    /m3a/output/host/bin/mksquashfs "$d" "$1/usr/share/muos-r35s/$p.sqfs" \
        -comp gzip -noappend -all-root -no-xattrs -quiet > /dev/null
    find "$d" -mindepth 1 -delete
done
echo "post-fakeroot: core.sqfs, emulator.sqfs"
