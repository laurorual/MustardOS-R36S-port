#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M25: put /opt/muos together from MustardOS 2612 and the port, in one place:
# the image (build-image.sh stage_overlay) and the trial root
# (t2-supernova-root.sh) both take it from build/m25/stage-sdlN.
#   stage-supernova.sh [2|3] [notar]   ->  build/m25/stage-sdlN[.tar.zst]
# Sources:
#   build/m25/out-sdlN      the frontend (build-frontend.sh)
#   build/m25/upstream      internal at its pin (fetch-supernova.sh)
#   build/m25/core-manifest the systems (core-manifests.py)
#   build/upstream/language, build/m25/lang   the language packs
#   refs/muos/internal      two 2606 launchers of Extras
#   port/device/.../rootfs  the port's files, always last
# Not here: what firmware-inputs.json pins (cores, standalone emulators,
# libmucursor, muos-sdl-map).
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd); cd "$repo"
sdl=${1:-2}; case $sdl in 2|3) ;; *) sed -n '6p' "$0"; exit 2 ;; esac
new=build/m25/upstream/internal old=refs/muos/internal port=port/device/rk-r35s-p0/rootfs
port/scripts/fetch-supernova.sh verify
fe=build/m25/out-sdl$sdl/opt/muos/frontend
st=build/m25/stage-sdl$sdl; m=$st/opt/muos
for d in "$new/script" "$fe/module" build/m25/core-manifest "$old/script"; do [ -d "$d" ] || { echo "missing $d" >&2; exit 1; }; done
rm -rf "$st"; mkdir -p "$m"
c() { cp -a --reflink=auto "$@"; }

# the frontend; the names of 2606 stay as links (third-party scripts and
# PortMaster's ports know /opt/muos/frontend/NAME)
c "$fe" "$m/frontend"
l=$st/usr/share/licenses/muos-frontend; mkdir -p "$l"; mv "$m/frontend/license" "$l/vendor"
install -m 644 build/m25/upstream/frontend/LICENSE "$l/LICENSE"
for t in build/m25/ext/dist/*.tar.*; do # the statically linked libraries
    n=${t##*/} n=${n%.tar.*}; mkdir "$l/$n"
    tar -xf "$t" -C "$l/$n" --strip-components=1 --wildcards --no-wildcards-match-slash \
        '*/COPYING*' '*/LICENSE*' '*/license.txt' 2>/dev/null || :
    [ -n "$(ls "$l/$n")" ] || { echo "no licence text in $t" >&2; exit 1; }
done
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
# the port's changes to them
for f in port/patches/supernova/scripts/*.patch; do
    GIT_CEILING_DIRECTORIES=$repo/build/m25 git -C "$m" apply "$repo/$f" || { echo "$f does not apply" >&2; exit 1; }
done
# 2606 launchers of two extras
for f in ext-mreader.sh ext-xroar.sh; do c "$old/script/launch/$f" "$m/script/launch/$f"; done
# volume and brightness behind the port's wrapper (input boost, quick steps)
for n in audio bright; do
    mv "$m/script/device/$n.sh" "$m/script/device/$n-muos.sh"
    install -m 755 port/device/rk-r35s-p0/level-wrapper.sh "$m/script/device/$n.sh"
done
c "$new/script/web/service.sh" "$m/script/web/upstream-service.sh" # behind the port's web/service.sh

# share: upstream's data at 640x480
mkdir -p "$m/share"
for d in conf hotkey info lookup web filter shader colour profile task overlay theme font media; do
    c "$new/share/$d" "$m/share/$d"
done
mkdir -p "$m/share/emulator/retroarch"
c "$new/share/emulator/gptokeyb" "$m/share/emulator/gptokeyb"
c "$new/share/emulator/retroarch/info" "$m/share/emulator/retroarch/info"
rm -f "$m/share/media/factory.mp3" "$m"/share/font/JetBrainsMono/JetBrainsLxgwNerdMono-Medium.ttf # a tune of the factory reset; 21 MB of CJK for the terminal
ln -sfn JetBrainsMono/JetBrainsMono-Medium.ttf "$m/share/font/muterm.ttf"
while read -r f; do [ -z "$f" ] || rm -rf "${m:?}/$f"; done < <(grep -v '^#' port/packaging/muos-internal-share-exclude.txt)
rm -f "$m"/share/hotkey/{bright,volume,rk-volume,rgb,rgb-40v,sleep-lid,dpad_toggle,screenshot}.json
# p1 is mounted read-only on purpose
sed -i 's#^\(\t\t\)ro | ro,\*) DIAG_FINDING#\1ro | ro,*) [ "$MOUNT" = /boot ] || DIAG_FINDING#' "$m/share/task/Diagnostics/Storage Report.sh"
grep -q '"$MOUNT" = /boot' "$m/share/task/Diagnostics/Storage Report.sh"
# MustardOS's own system updates (.muxupd) write their files over the root
# of another device: refused ("cannot be installed on this system"); the
# port's come by Install Firmware Update
sed -i 's#^\t\*\.muxthm | \*\.muxalt) ARCHIVE_CAPABILITY=theme ;;#\t*.muxupd) ARCHIVE_CAPABILITY=system_update ;;\n&#' "$m/script/mux/extract.sh"
grep -q 'ARCHIVE_CAPABILITY=system_update' "$m/script/mux/extract.sh"
rm -rf "$m/share/info/config" "$m/share/info/content"; mkdir -p "$m"/share/info/{config,content,manifest}
c build/m25/core-manifest "$m/share/info/manifest/core"
# T3 round 34: ROMS/3DS is "Nintendo 3DS", like the other Nintendo folders
python3 -I - "$m/share/info/name/folder.json" << 'PY'
import json, sys
d = {'3ds': 'Nintendo 3DS', 'n3ds': 'Nintendo 3DS', **json.load(open(sys.argv[1], encoding='utf-8'))}
open(sys.argv[1], 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, indent=2) + '\n')
PY
# M7: mupen64plus-next takes a state only after its first frames (Pickles
# has its own table since 2612, retro/coreinfo/cores.c; this is RetroArch's)
printf 'savestate_warmup_frames = "5"\n' >> "$m/share/emulator/retroarch/info/mupen64plus_next_libretro.info"

# the languages: the 2612 pack, the 2606 one where it is still in English, and
# the port's texts
port/scripts/language-pack.py build/m25/lang/new.muxzip build/upstream/language/lang.muxzip "$m/share/language" > /dev/null

# settings: upstream's defaults, the port's own values come with its files
c "$new/config" "$m/config"
c "$new/kiosk" "$m/kiosk"
c "$new/LICENSE" "$m/LICENSE"
mkdir -p "$m/capability" "$m/bin"; echo 0 > "$m/capability/system_update" # .muxupd, above

# the port's own files
cp -aL --reflink=auto "$port/." "$st/"
c "$new/script/var/func.sh" "$m/script/var/func.sh" # upstream's loader again: it covers what the port's one offered
# Scrappy calls SETUP_STAGE_OVERLAY, which 2612's loader has no more
sed -i 's#^\. "$MUOS_VAR_ROOT/storage.sh"$#&\n. "$MUOS_VAR_ROOT/stage.sh"#' "$m/script/var/func.sh"
grep -q 'stage.sh' "$m/script/var/func.sh"
# T3 round 41: Theme Alternate of the built-in theme is written into its own
# folder, on the read-only root: the choice lives with the settings on p3
echo muOS | cmp -s - "$m/config/theme/alternate"
ln -sfn /opt/muos/config/theme/alternate "$m/share/theme/MustardOS/active.txt"
printf '%s\n' "sdl=$sdl frontend=$(git -C build/m25/src-sdl2 rev-parse --short HEAD 2>/dev/null) built=$(date -u +%FT%TZ)" > "$m/supernova"
# Settings Profile -> reset: the port's defaults, not upstream's
python3 -I - "$m" << 'PY'
import os, sys
c, f = sys.argv[1] + '/config/', sys.argv[1] + '/share/profile/system/default.conf'
out = []
for l in open(f, encoding='utf-8'):
    k, eq, v = l.rstrip('\n').partition('=')
    if eq and os.path.isfile(c + k):
        l = f'{k}={open(c + k, encoding="utf-8").read().strip()}\n'
    out.append(l)
open(f, 'w', encoding='utf-8').writelines(out)
PY
find "$m" -name .gitkeep -delete
[ "${2:-}" != notar ] || { du -sh "$st"; exit 0; }
tar -C "$st" --owner=0 --group=0 -cf - . | zstd -q -T0 -8 -f -o "$st.tar.zst"
du -sh "$st" "$st.tar.zst"
