#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Issues #11/#13 test package: dist/issue13-clone-input-test3.zip, a User Init
# Script that puts muinput with patch 0018 over v1.3.4.1's, in memory only.
#
#   build-issue13-package.sh   offline; build/m3a's Buildroot SDK and the
#                              patched sources in build/phase4/core/source
#
# The tree without 0018 must rebuild to v1.3.4.1's binary byte for byte, so
# the patch is the only difference.
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
work=$repo/build/issues/13-package pkg=$repo/port/packaging/issue-13-clone-input
patch=$repo/port/patches/0018-muinput-clone-volume-keys-510.patch
source=$repo/build/phase4/core/source/frontend
old=81da7b7599e828886f72424b80d843637686f5fa90c8dab766aa1533379b9fee # v1.3.4.1
out=$repo/dist/issue13-clone-input-test3.zip
sum() { sha256sum "$1" | cut -d' ' -f1; }

mkdir -p "$work" "$repo/dist"
rm -rf "$work/old" "$work/new"
for d in old new; do mkdir -p "$work/$d/frontend"; cp -r "$source/input" "$work/$d/frontend/input"; done
if grep -q rk-r35s-clone510 "$source/input/devices/evdev/portable.c"; then t=old r=-R; else t=new r=; fi
# shellcheck disable=SC2086 # r is empty or -R
git -C "$work/$t/frontend" init -q; git -C "$work/$t/frontend" apply $r "$patch"; rm -rf "$work/$t/frontend/.git"
# as port/buildroot/package/muos-core/muos-core.mk, in the same place
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,size=256m -v "$repo/build/m3a:/m3a:ro,z" -v "$work:/w:rw,z" \
    "$(cat "$repo/build/phase4/rootfs-container.iid")" bash -euc '
    export PATH=/m3a/output/host/bin:$PATH
    for d in old new; do
        make -C "/w/$d/frontend/input" CC=aarch64-buildroot-linux-gnu-gcc \
            CFLAGS="-D_LARGEFILE_SOURCE -D_LARGEFILE64_SOURCE -D_FILE_OFFSET_BITS=64 -O2 -g0 -D_FORTIFY_SOURCE=1 -std=c11 -D_GNU_SOURCE -fPIE" \
            LDFLAGS="-pie -Wl,-z,relro,-z,now" BUILDDIR="/w/$d/build"
        aarch64-buildroot-linux-gnu-strip --remove-section=.comment --remove-section=.note \
            -o "/w/$d.bin" "/w/$d/build/bin/muinput"
    done' > "$work/build.log" 2>&1 || { tail -20 "$work/build.log" >&2; exit 1; }
! grep -i 'warning' "$work/build.log" >&2 || exit 1
[ "$(sum "$work/old.bin")" = $old ] || { echo "the unpatched build ($(sum "$work/old.bin")) is not v1.3.4.1's binary" >&2; exit 1; }

z=$work/zip i=$work/zip/MUOS/init f=$work/zip/MUOS/init/issue13-clone-input-3
rm -rf "$z"; mkdir -p "$f"
cp "$work/new.bin" "$f/muinput"; cp "$patch" "$f/muinput.patch"; cp "$source/LICENSE" "$f/GPL-3.0.txt"
cp "$pkg/monitor.py" "$f/"
rev=$(awk '$1 == "refs/muos/frontend" { print $2 }' "$repo/docs/upstream-revisions.txt")
sed -e "s/@FRONTEND@/$rev/" -e 's/$/\r/' "$pkg/README.txt" > "$z/README.txt"
sed -e "s/@OLD@/$old/; s/@NEW@/$(sum "$f/muinput")/" "$pkg/issue13-clone-input.sh" > "$i/issue13-clone-input.sh"
if grep -q '@[A-Z]*@' "$i/issue13-clone-input.sh" "$z/README.txt"; then echo 'a placeholder is left' >&2; exit 1; fi
find "$z" -exec touch -d 2026-12-28T00:00:00Z {} +
python3 -I - "$z" "$out" <<'P'
import os, sys, zipfile
root, out = sys.argv[1:]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for d, _, fs in sorted(os.walk(root)):
        for f in sorted(fs):
            p = os.path.join(d, f); z.write(p, os.path.relpath(p, root))
P
rm -rf "$work/old" "$work/new"
sha256sum "$out"
