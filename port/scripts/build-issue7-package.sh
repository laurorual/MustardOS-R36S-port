#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Issue #7 test package (decision 89): dist/issue7-wifi-test.zip, a User Init
# Script that adds the RTL8723DU driver (build-kernel-510.sh's, from
# build/m19/out) to v1.3.1, in memory only.
#
#   build-issue7-package.sh   offline
#
# The driver takes extra/8723bu.ko's place, so modules.dep stays v1.3.1's;
# only modules.alias.bin changes (depmod over v1.3.1's own module set, which
# must first reproduce v1.3.1's index byte for byte).
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
work=$repo/build/issues/7-package pkg=$repo/port/packaging/issue-7-wifi krel=5.10.252-DavOS
s89=$repo/port/device/rk-r35s-p0/rootfs/etc/init.d/S89muos-data
s89_old=f0ac410f7bfd013701ac7b80b80a11566f2c5d162c1af0cb6db16d0cc2dc3f92 # v1.3.1
idx_old=aff0811763d4781cc485ff89d7a8d9d7ba5a93795a56e77705c91b1b4bc16212 # v1.3.1
sum() { sha256sum "$1" | cut -d' ' -f1; }
z=$work/zip i=$work/zip/MUOS/init/issue7-wifi m=$work/root/lib/modules/$krel
rm -rf "$z" "$work/root"; mkdir -p "$i" "$work/root" "$repo/dist"
tar -xzf "$repo/build/m19/out/modules-$krel.tar.gz" -C "$work/root"
mv "$m/extra/8723du.ko" "$i/8723du.ko"
rm "$m/extra/8188eu.ko" # newer than v1.3.1
index() { podman run --rm --network=none --userns=keep-id -v "$work/root:/r:rw,z" \
    "$(cat "$repo/build/phase4/rootfs-container.iid")" sh -c "PATH=\$PATH:/sbin:/usr/sbin; depmod -b /r $krel"; }
index
[ "$(sum "$m/modules.alias.bin")" = $idx_old ] || { echo "not v1.3.1's module index" >&2; exit 1; }
ko_old=$(sum "$m/extra/8723bu.ko")
cp "$i/8723du.ko" "$m/extra/8723bu.ko"
index
cp "$m/modules.alias.bin" "$i/"
cp "$s89" "$i/S89muos-data"
cat "$repo"/port/patches/wifi-8723du/*.patch > "$i/8723du.patch"
cp "$repo/build/m19/linux-5.10/LICENSES/preferred/GPL-2.0" "$i/GPL-2.0.txt"
sed 's/$/\r/' "$pkg/README.txt" > "$z/README.txt"
sed -e "s/@S89_OLD@/$s89_old/; s/@S89_NEW@/$(sum "$s89")/" \
    -e "s/@KO_OLD@/$ko_old/; s/@KO_NEW@/$(sum "$i/8723du.ko")/" \
    -e "s/@IDX_OLD@/$idx_old/; s/@IDX_NEW@/$(sum "$i/modules.alias.bin")/" "$pkg/issue7-wifi.sh" > "$i/../issue7-wifi.sh"
! grep -q '@[A-Z0-9]*_' "$i/../issue7-wifi.sh"
find "$z" -exec touch -d 2026-12-21T00:00:00Z {} +
python3 -I - "$z" "$repo/dist/issue7-wifi-test.zip" <<'P'
import os, sys, zipfile
root, out = sys.argv[1:]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for d, _, fs in sorted(os.walk(root)):
        for f in sorted(fs):
            p = os.path.join(d, f); z.write(p, os.path.relpath(p, root))
P
rm -rf "$work/root"
sha256sum "$repo/dist/issue7-wifi-test.zip"
