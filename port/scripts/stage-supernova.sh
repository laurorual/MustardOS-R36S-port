#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M25: put the 2612 tree together in build/m25/stage-sdlN and pack it.
#   stage-supernova.sh [2|3]   ->  build/m25/stage-sdlN.tar.zst
# The archive holds /opt/muos and the port's own files; t2-supernova-root.sh
# applies it to a copy of the running p2 (the trial root). Sources:
#   build/m25/out-sdlN      the frontend (build-frontend.sh)
#   build/m25/upstream      internal and roux at the pins
#   build/m25/core-manifest the systems (core-manifests.py)
#   port/device/.../rootfs  the port's files, always last
#   build/m3a/output/target the 2606 files the port still uses unchanged
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd); cd "$repo"
sdl=${1:-2}; case $sdl in 2|3) ;; *) sed -n '4p' "$0"; exit 2 ;; esac
new=build/m25/upstream/internal old=build/m3a/output/target port=port/device/rk-r35s-p0/rootfs
fe=build/m25/out-sdl$sdl/opt/muos/frontend
st=build/m25/stage-sdl$sdl; m=$st/opt/muos
for d in "$new/script" "$fe/module" build/m25/core-manifest "$old/opt/muos"; do [ -d "$d" ] || { echo "missing $d" >&2; exit 1; }; done
rm -rf "$st"; mkdir -p "$m"
c() { cp -a --reflink=auto "$@"; }

# the frontend; the names of 2606 stay as links (third-party scripts and
# PortMaster's ports know /opt/muos/frontend/NAME)
c "$fe" "$m/frontend"; rm -rf "$m/frontend/license"
c "$old/opt/muos/frontend/muos-sdl-map" "$m/frontend/"
c "$old/opt/muos/frontend/lib/libmucursor.so" "$m/frontend/lib/"
for f in "$m"/frontend/{module,daemon,tool}/*; do
    d=${f%/*}; ln -s "${d##*/}/${f##*/}" "$m/frontend/${f##*/}"
done
if [ "$sdl" = 3 ]; then
    for l in build/m25/sdl3/prefix/lib/libSDL3*.so.0; do cp -L --reflink=auto "$l" "$m/frontend/lib/"; done
fi

# scripts: upstream's, without its init services and the other devices'
c "$new/script" "$m/script"
rm -rf "$m"/script/init "$m"/script/device/*/
rm -f "$m/frontend/tool/muidle" "$m/frontend/muidle" # patches an Allwinner kernel in memory
mkdir -p "$m/script/init"
c "$new/script/init/async" "$m/script/init/async"
# 2606 files still in use: the audio and brightness pair behind the port's
# wrappers, PipeWire's service, the extras' launchers
for f in device/audio.sh device/audio-muos.sh device/bright.sh device/bright-muos.sh \
    init/S80pipewire.sh launch/ext-mreader.sh launch/ext-xroar.sh; do
    mkdir -p "$m/script/${f%/*}"; c "$old/opt/muos/script/$f" "$m/script/$f"
done

c "$new/script/web/service.sh" "$m/script/web/upstream-service.sh" # behind the port's web/service.sh

# share: upstream's data; the media and fonts of 2606 stay on p2 (the bulk of
# it), new files are added
mkdir -p "$m/share"
for d in conf hotkey info lookup web filter shader colour profile task overlay theme; do
    [ -d "$new/share/$d" ] && c "$new/share/$d" "$m/share/$d"
done
while read -r f; do [ -z "$f" ] || rm -rf "${m:?}/$f"; done < <(grep -v '^#' port/packaging/muos-internal-share-exclude.txt)
rm -f "$m"/share/hotkey/{bright,volume,rk-volume,rgb,rgb-40v,sleep-lid,dpad_toggle,screenshot}.json
c "$old"/opt/muos/share/hotkey/{r35s-bringup,screenshot}.json "$m/share/hotkey/"
rm -rf "$m/share/info/config" "$m/share/info/content"; mkdir -p "$m"/share/info/{config,content,manifest}
c build/m25/core-manifest "$m/share/info/manifest/core"
mkdir -p "$m/share/font" "$m/share/media"
(cd "$new/share" && find font media -type f) | while read -r f; do
    [ -e "$old/opt/muos/share/$f" ] || { mkdir -p "$m/share/${f%/*}"; c "$new/share/$f" "$m/share/$f"; }
done

# the languages: the 2612 pack, the 2606 one where it is still in English, and
# the port's texts
port/scripts/language-pack.py build/m25/lang/new.muxzip build/upstream/language/lang.muxzip "$m/share/language" > /dev/null

# settings: upstream's defaults for what the port's p2 lacks
c "$new/config" "$m/config"
(cd "$old/opt/muos/config" && find . -type f) | while read -r f; do
    mkdir -p "$m/config/${f%/*}"; c "$old/opt/muos/config/$f" "$m/config/$f"
done
c "$new/kiosk" "$m/kiosk"
mkdir -p "$m/capability" "$m/device/config"
c "$old/opt/muos/device/config/." "$m/device/config/"

# the port's own files
cp -aL --reflink=auto "$port/." "$st/"
c "$new/config/system/version" "$m/config/system/version"
c "$new/script/var/func.sh" "$m/script/var/func.sh" # upstream's loader again: it covers what the port's one offered
printf '%s\n' "sdl=$sdl frontend=$(git -C build/m25/src-sdl2 rev-parse --short HEAD 2>/dev/null) built=$(date -u +%FT%TZ)" > "$m/supernova"
tar -C "$st" --owner=0 --group=0 -cf - . | zstd -q -T0 -8 -f -o "$st.tar.zst"
du -sh "$st" "$st.tar.zst"
