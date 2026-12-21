#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Issue #3 test package (decision 89): dist/issue3-wifi-test2.zip, a User Init
# Script that puts a patched wpa_supplicant and Realtek's 8188eu driver
# (build-kernel-510.sh's, from build/m19/out) over v1.3.1's, in memory only.
#
#   build-issue3-package.sh   offline; build/m3a's Buildroot SDK and sources
#
# The unpatched tree must rebuild to v1.3.1's binary byte for byte, so the
# patch is the only difference. The patch itself goes into the next image
# through BR2_GLOBAL_PATCH_DIR (GOAL="wpa_supplicant-dirclean").
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
work=$repo/build/issues/3-package pkg=$repo/port/packaging/issue-3-wifi
patch=$repo/port/patches/phase4-graphics/wpa_supplicant/0001-wpa2-accept-rsnxe-not-in-scan.patch
tarball=$repo/build/phase4/rootfs-downloads/wpa_supplicant/wpa_supplicant-2.12.tar.gz
wpa_old=4eced81cdf8fb24f711a85c7e399e740d746d9660d0affaff4a17dcb357c8baf # v1.3.1
s89_old=f0ac410f7bfd013701ac7b80b80a11566f2c5d162c1af0cb6db16d0cc2dc3f92 # v1.3.1
ko_old=64e7d8021b55a633846b87dc640a9a56ea16f414286836843ced34d6e3a846af # v1.3.1's r8188eu.ko
mods=$repo/build/m19/out/modules-5.10.252-DavOS.tar.gz
s89=$repo/port/device/rk-r35s-p0/rootfs/etc/init.d/S89muos-data
sum() { sha256sum "$1" | cut -d' ' -f1; }

mkdir -p "$work" "$repo/dist"
build() { # DIR: compile and strip as Buildroot's wpa_supplicant.mk does
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,size=1g -v "$repo/build/m3a:/m3a:ro,z" -v "$work:/w:rw,z" \
        "$(cat "$repo/build/phase4/rootfs-container.iid")" bash -euc '
        export PATH=/m3a/output/host/bin:$PATH
        flags="-D_LARGEFILE_SOURCE -D_LARGEFILE64_SOURCE -D_FILE_OFFSET_BITS=64 -O2 -g0 -D_FORTIFY_SOURCE=1 -I/m3a/output/host/aarch64-buildroot-linux-gnu/sysroot/usr/include/libnl3/"
        libs=$(pkg-config --libs openssl)
        CFLAGS="$flags" LDFLAGS= BINDIR=/usr/sbin LIBS="$libs" LIBS_c="$libs" LIBS_p="$libs" \
            make -j4 CC=aarch64-buildroot-linux-gnu-gcc -C "/w/$1/wpa_supplicant" wpa_supplicant
        aarch64-buildroot-linux-gnu-strip --remove-section=.comment --remove-section=.note \
            -o "/w/$1.bin" "/w/$1/wpa_supplicant/wpa_supplicant"' build "$1" > "$work/$1.log" 2>&1 ||
        { tail -20 "$work/$1.log" >&2; return 1; }
}
for d in old new; do
    rm -rf "${work:?}/$d"; mkdir "$work/$d"
    tar -xzf "$tarball" -C "$work/$d" --strip-components=1
    cp "$repo/build/m3a/output/build/wpa_supplicant-2.12/wpa_supplicant/.config" "$work/$d/wpa_supplicant/.config"
done
git -C "$work/new" init -q && git -C "$work/new" apply "$patch" && rm -rf "$work/new/.git"
build old & a=$!; build new & b=$!
wait $a; wait $b
[ "$(sum "$work/old.bin")" = $wpa_old ] || { echo 'the unpatched build is not v1.3.1 s binary' >&2; exit 1; }

z=$work/zip i=$work/zip/MUOS/init
rm -rf "$z"; mkdir -p "$i/issue3-wifi"
cp "$work/new.bin" "$i/issue3-wifi/wpa_supplicant"
cp "$s89" "$i/issue3-wifi/S89muos-data"
cp "$patch" "$i/issue3-wifi/wpa_supplicant.patch"
tar -xzOf "$mods" lib/modules/5.10.252-DavOS/extra/8188eu.ko > "$i/issue3-wifi/8188eu.ko"
cat "$repo"/port/patches/wifi-8188eu/*.patch > "$i/issue3-wifi/8188eu.patch"
cp "$repo/build/m19/linux-5.10/LICENSES/preferred/GPL-2.0" "$i/issue3-wifi/GPL-2.0.txt"
cat "$work/new/COPYING" "$work/new/README" > "$i/issue3-wifi/COPYING.txt" # the licence text is in README
sed 's/$/\r/' "$pkg/README.txt" > "$z/README.txt"
sed -e "s/@WPA_OLD@/$wpa_old/; s/@S89_OLD@/$s89_old/" \
    -e "s/@WPA_NEW@/$(sum "$work/new.bin")/; s/@S89_NEW@/$(sum "$s89")/" \
    -e "s/@KO_OLD@/$ko_old/; s/@KO_NEW@/$(sum "$i/issue3-wifi/8188eu.ko")/" "$pkg/issue3-wifi.sh" > "$i/issue3-wifi.sh"
! grep -q '@[A-Z]*_' "$i/issue3-wifi.sh"
find "$z" -exec touch -d 2026-12-21T00:00:00Z {} +
python3 -I - "$z" "$repo/dist/issue3-wifi-test2.zip" <<'P'
import os, sys, zipfile
root, out = sys.argv[1:]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for d, _, fs in sorted(os.walk(root)):
        for f in sorted(fs):
            p = os.path.join(d, f); z.write(p, os.path.relpath(p, root))
P
rm -rf "$work/old" "$work/new"
sha256sum "$repo/dist/issue3-wifi-test2.zip"
