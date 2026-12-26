#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M9 item 3: the corresponding source of a release (GPL/LGPL obligations;
# components and licences in docs/LICENSING.md and THIRD-PARTY.txt).
#   make-source-bundle.sh check        every source the public image needs
#                                      is still on the host
#   make-source-bundle.sh bundle DIR   write the bundle to DIR (~2 GB:
#                                      release time only), SHA256SUMS last
#   make-source-bundle.sh pack DIR NAME  DIR's files in NAME-source-N.zip
#                                      next to DIR (stored, not recompressed:
#                                      the parts are .tar.zst already), each
#                                      under GitHub's 2 GiB asset limit,
#                                      every part with SHA256SUMS, + .sha256
# Contents (one .tar.zst each):
#   MustardOS-R36S-port-REV this repository at HEAD: patches, build scripts,
#                        device files, notices (kernel/U-Boot configs, the
#                        boot-record U-Boot sources, muxretro/frontend patches)
#   linux, u-boot        the kernel (also its in-tree modules, rtl8821cu) and
#                        U-Boot trees at their pinned commits (git archive)
#   linux-5.10, wifi-*   M19 (decision 79): the default 5.10 kernel (DavOS,
#                        build-kernel-510.sh; its patches are in this repo)
#                        and its out-of-tree USB Wi-Fi drivers at their pins
#   scummvm              v2026.4.0 + backends/platform/libretro/deps
#   yabasanshiro-sa      the standalone with its submodules (eigen) and
#                        its ExternalProject deps (yaba-dep-*)
#   buildroot            Buildroot 2025.02 (the build system itself)
#   frontend-libs, muxretro-provider   the MustardOS frontend source trees
#                        (5e8635b) the libraries, muxfrontend and muxretro
#                        are built from, with their bundled deps/rcheevos
#   darkos-patches       christianhaitian/rk3326_core_builds patches used by
#                        the YabaSanshiro standalone build
#   ppsspp-2.0.2, jokubasver-recipes   P3 (decision 103): PPSSPP's tree with
#                        its submodules, and the patches and profiles of the
#                        PPSSPP and Flycast standalone builds
#   cores/*.tar.zst      the libretro core, Mupen64Plus, PPSSPP, Flycast,
#                        Boost and xiph tarballs from the pinned build caches
#   buildroot-legal-info licence texts and sources of every root-filesystem
#                        package (build-image.sh legal-info)
#   model-dts            the source (DTS) of every model DTB (M10)
# Not included (no source exists): Mali r13p0 and g29p1 userspace, DraStic,
# libadvdrastic.so; nor Mupen64Plus-pirry's (GPL-2.0, its author has not
# published it); see docs/LICENSING.md.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
b=$repo/build
# name:dir:expected commit (git trees; submodules are archived too)
trees=("linux:$b/phase4/linux-base:d8402159c04b1044106b4f27b7ed7c22ed09228f"
       "u-boot:$b/phase4/uboot-base:5606e804ffe8f9e5427d55c8da04c638f01a9391"
       "scummvm:$b/scummvm-src:7d2709da5136866589f7602f5f5a7b17de03420e"
       "yabasanshiro-sa:$b/yabasanshiro-sa-src:c7618d2ecbf77b1e8188fa8af4fa1cfb34833a72"
       "yabasanshiro-pirry:$b/yabasanshiro-pirry-src:4b7b7721ad9de6039281390762372f364a1f30a6"
       "davstation:$b/davstation-src:269e2b654b67a8277eea0999e9b113fc990a4ab5"
       "davstation-dep-openbios:$b/openbios-src:7d8f44d6044c6474ddf41bf8af30e5b3f5c5c91e"
       "davcast:$b/davcast-src/src:4b55f9979d919ec1f0bd45c867763bf73915d8be"
       "davcast-dep-soundtouch:$b/davcast-src/soundtouch:b281fda49645c158c2085e1f2e0c3b82c84379ac"
       "ppsspp-2.0.2:$b/jb-src/ppsspp:facf1f401c5fe1cf56c66463352c80ec1f2f7419"
       "jokubasver-recipes:$b/jb-src/recipes:17ad21027563e70241680686f916829ec00498bd"
       "dsperate:$b/dsperate-src/src:6e87946d10732cd6d56b6399bdf4d53029086b42"
       "yaba-dep-zlib:$b/yabasanshiro-sa-deps/zlib:50893291621658f355bc5b4d450a8d06a563053d"
       "yaba-dep-json:$b/yabasanshiro-sa-deps/json:359f98d14065bf4e53eeb274f5987fd08f16e5bf"
       "yaba-dep-libchdr:$b/yabasanshiro-sa-deps/libchdr:074ff1614f2a685f2b5a95b0e788bff6297d5680"
       "frotz:$b/m15/frotz/src:acf205585a9472d27c07c0fe62da4b8bc89d1ec7"
       "retroarch:$b/m18/retroarch-src:69a4f0ea1e8aaf442ae4858f2e7f2b31a1776576"
       "libvpx:$b/m17/libvpx-src:10b9492dcf05b652e2e4b370e205bd605d421972"
       "linux-5.10:$b/m19/linux-5.10:fec2d9be5a199a98f0297063ebad8041851e083e"
       "wifi-8821cu:$b/m19/wifi/8821cu:bda65aac150d2cde0df9603206eec23a6f3b77c4"
       "wifi-88x2bu:$b/m19/wifi/88x2bu:418d71cc00cd18b4a671f8c49ecce9b19cbfd3c9"
       "wifi-8812au:$b/m19/wifi/8812au:4722250273e4316daf9d8688e9916ea94c36a5ff"
       "wifi-8188fu:$b/m19/wifi/8188fu:cefa9185df3e56d7208a8c147d0cf57b2440908f"
       "wifi-8821au:$b/m19/wifi/8821au:1a819991f5b75e64dfcf922b96a6681f367cbba0"
       "wifi-8723bu:$b/m19/wifi/8723bu:af3a408d6399655b0db23c2c8720436ca725ca47"
       "wifi-8188eu:$b/m19/wifi/8188eu:af3bf004458f76b7aec33e9ba552cd382ed1f5c3"
       "wifi-8723du:$b/m19/wifi/8723du:ae03b0861351f72808405ddda80e8aab105bcfce"
       "ath9k-htc-firmware:$b/m21/open-ath9k-htc-firmware:146bff1075a9f62c5d64c984bf6db502f8cd2671"
       "buildroot:$b/phase4/buildroot:")
# name:dir (plain source trees)
plain=("frontend-libs:$b/phase4/frontend-libs/source" "muxretro-provider:$b/phase4/muxretro-provider/source"
       "darkos-patches:$b/rk3326-core-builds/patches" "scummvm-libretro-deps:$b/scummvm-src/backends/platform/libretro/deps")
caches=("$b/m3c/cores/cache" "$b/m7/mupen64plus/cache" "$b/m8f/dl" "$b/m8/dl" "$b/m17/external/dist")
legal=$b/m3a/output/legal-info
core_tarballs() { # every tarball build-cores.sh pins
    bash -c 'source <(sed -n "/^table()/,/^}/p" "$1"); table' _ "$repo/port/scripts/build-cores.sh" |
        while read -r n _ commit _; do echo "$b/m3c/cores/cache/$n-$commit.tar"; done
}
case ${1:-} in
check)
    bad=0
    for t in "${trees[@]}"; do
        IFS=: read -r n d want <<< "$t"
        r=$(git -C "$d" rev-parse HEAD 2>/dev/null) || { echo "MISSING $n ($d)"; bad=1; continue; }
        if [ -n "$want" ] && [ "$r" != "$want" ]; then echo "WRONG $n at $r, want $want"; bad=1; else echo "ok $n ${r:0:12}"; fi
    done
    for t in "${plain[@]}"; do
        d=${t#*:}; if [ -d "$d" ]; then echo "ok ${t%%:*} ($(du -sh "$d" | cut -f1))"; else echo "MISSING ${t%%:*} ($d)"; bad=1; fi
    done
    while read -r f; do [ -s "$f" ] || { echo "MISSING core tarball ${f#"$b"/}"; bad=1; }; done < <(core_tarballs)
    echo "ok $(core_tarballs | wc -l) core tarballs pinned by build-cores.sh"
    for c in "${caches[@]}"; do
        if [ -d "$c" ]; then echo "ok $(find "$c" -maxdepth 1 -name '*.tar*' ! -name '*.json' | wc -l) tarballs in ${c#"$repo"/}"; else echo "MISSING $c"; bad=1; fi
    done
    if [ -s "$legal/manifest.csv" ]; then echo "ok legal-info ($(($(wc -l < "$legal/manifest.csv") - 1)) packages)"
    else echo "MISSING legal-info (build-image.sh legal-info)"; bad=1; fi
    exit $bad ;;
bundle)
    "$0" check > /dev/null || { "$0" check; exit 1; }
    out=$(realpath -m "${2:?usage: bundle DIR}"); mkdir -p "$out/cores"
    z() { zstd -q -T0 -10 -o "$1"; }
    git -C "$repo" archive --format=tar --prefix=MustardOS-R36S-port/ HEAD | z "$out/MustardOS-R36S-port-$(git -C "$repo" rev-parse --short=12 HEAD).tar.zst"
    for t in "${trees[@]}"; do
        IFS=: read -r n d _ <<< "$t"; r=$(git -C "$d" rev-parse --short=12 HEAD)
        tmp=$(mktemp -d "$b/.bundle.XXXXXX")
        git -C "$d" archive --format=tar --prefix="$n/" HEAD > "$tmp/main.tar"
        # initialised submodules at their recorded commits
        git -C "$d" submodule foreach --quiet --recursive \
            "git archive --format=tar --prefix=\"$n/\$displaypath/\" HEAD > \"$tmp/sub-\$(echo \$displaypath | tr / _).tar\""
        for s in "$tmp"/sub-*.tar; do [ -e "$s" ] && tar -Af "$tmp/main.tar" "$s"; done
        z "$out/$n-$r.tar.zst" < "$tmp/main.tar"; rm -rf "$tmp"
    done
    for t in "${plain[@]}"; do
        d=${t#*:}
        tar -C "$(dirname "$d")" --exclude=.git --sort=name --owner=0 --group=0 --numeric-owner \
            --transform="s|^$(basename "$d")|${t%%:*}|" -cf - "$(basename "$d")" | z "$out/${t%%:*}.tar.zst"
    done
    { core_tarballs; for c in "${caches[@]:1}"; do find "$c" -maxdepth 1 -name '*.tar*' ! -name '*.json'; done; } |
        sort -u | while read -r f; do z "$out/cores/${f##*/}.zst" < "$f"; done
    tar -C "$(dirname "$legal")" -cf - legal-info | z "$out/buildroot-legal-info.tar.zst"
    # M10: the model DTBs' source: each decompiled DTS (dArkOSen's DTB + the
    # port's deltas, make-dtb-model.sh) with dArkOSen's licence
    tmp=$(mktemp -d "$b/.bundle.XXXXXX"); mkdir "$tmp/model-dts"
    "$repo/port/scripts/make-dtb-model.sh" "$tmp/model-dts" > "$tmp/model-dts/models.list"
    # M22: the clone models' U-Boot control DTBs as DTS too
    podman run --rm --network=none -v "$tmp/model-dts:/d:z" localhost/muos-r35s-phase4-kernel:20261024 sh -euc \
        'cd /d; for f in *.uboot.dtb; do [ -f "$f" ] || continue; dtc -q -I dtb -O dts -o "${f%.dtb}.dts" "$f"; done'
    rm -f "$tmp/model-dts"/*.dtb; cp "$repo/refs/darkosen/LICENSE" "$tmp/model-dts/LICENSE.dArkOSen"
    cp "$repo/port/packaging/models.txt" "$tmp/model-dts/"
    tar -C "$tmp" --sort=name --owner=0 --group=0 --numeric-owner -cf - model-dts | z "$out/model-dts.tar.zst"; rm -rf "$tmp"
    cp "$repo/port/device/rk-r35s-p0/rootfs/usr/share/muos-r35s/THIRD-PARTY.txt" "$repo/docs/LICENSING.md" "$out/"
    # shellcheck disable=SC2094 # SHA256SUMS is excluded from the list
    (cd "$out" && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
    du -sh "$out" ;;
pack)
    [ $# -eq 3 ] && [ -f "$2/SHA256SUMS" ] || { echo 'usage: pack DIR NAME (DIR from bundle)' >&2; exit 2; }
    dir=$(realpath "$2") name=$3 limit=$((1900 * 1024 * 1024))
    rm -f "${dir%/*}/$name"-source-*.zip*
    # first-fit decreasing into parts under the limit
    declare -a size=() list=()
    while read -r b f; do
        for ((i = 0; ; i++)); do
            if [ $(( ${size[i]:-0} + b )) -le $limit ]; then size[i]=$(( ${size[i]:-0} + b )); list[i]+="$f"$'\n'; break; fi
        done
    done < <(cd "$dir" && find . -type f ! -name SHA256SUMS -printf '%s %P\n' | sort -rn)
    for i in "${!list[@]}"; do
        z=${dir%/*}/$name-source-$((i + 1)).zip
        (cd "$dir" && printf '%s' "${list[i]}" | sed '/^$/d' | { cat; echo SHA256SUMS; } | zip -q -0 -@ "$z")
        (cd "${z%/*}" && sha256sum "${z##*/}" > "${z##*/}.sha256")
        echo "$(du -h "$z" | cut -f1) ${z##*/} ($(printf '%s' "${list[i]}" | grep -c .) files)"
    done ;;
*) sed -n '3,34p' "$0"; exit 2 ;;
esac
