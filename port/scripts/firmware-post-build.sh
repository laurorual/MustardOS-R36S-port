#!/bin/sh
# shellcheck disable=SC2016
# SPDX-License-Identifier: MIT
# Buildroot post-build (firmware.defconfig): install the SHA256-pinned
# prebuilt inputs from the build/m3a/inputs store into the target, then
# the port's adjustments to them (the rootfs overlay is already in TARGET):
# - the coredb's per-system governors from core-assign.txt;
# - the volume/brightness scripts wrapped with the input boost
#   (level-wrapper.sh as audio.sh/bright.sh, the originals as *-muos.sh);
# - the WirePlumber rules from core-wireplumber.conf;
# - hold-to-repeat for volume/brightness in the pinned hotkey map;
# - muxretro's provider metadata for the source build (M3e);
# - board/network = 1 (M4a: the port's Wi-Fi backend drives muOS's
#   Connectivity menu; the pinned device config says 0);
# - /etc/localtime -> the zone link on p3, RTC in UTC (M4d);
# - share/profile/state, share/news -> p3 MUOS/port/ (M5);
# - a save-state warm-up for mupen64plus-next (M7).
# $1 is TARGET_DIR. Runs inside the build container (paths as
# build-image.sh mounts).
set -eu
python3 /port/scripts/firmware-inputs.py install \
    /port/packaging/firmware-inputs.json /m3a/inputs "$1"
cp /port/device/rk-r35s-p0/rootfs/opt/muos/device/config/board/network "$1/opt/muos/device/config/board/network"
# M20 (decision 59): Bluetooth through the RTL8821CU dongle (S75bluetooth.sh
# reports it unavailable while no adapter is plugged in)
cp /port/device/rk-r35s-p0/rootfs/opt/muos/device/config/board/bluetooth "$1/opt/muos/device/config/board/bluetooth"
# M20: the OTG controller for Direct Link and ADB/MTP (usb_gadget.sh, mulink);
# /etc/umtprd is upstream's writable config folder (the root is read-only)
cp /port/device/rk-r35s-p0/rootfs/opt/muos/device/config/board/udc "$1/opt/muos/device/config/board/udc"
rm -rf "$1/etc/umtprd"; ln -sfn /run/muos/umtprd "$1/etc/umtprd"
# v1.1.3 (T3 round 5 item 7): upstream's usb_gadget.sh runs /usr/bin/umtprd
# ("mtp is unavailable on this rootfs" otherwise); Buildroot installs it in sbin
[ -e "$1/usr/bin/umtprd" ] || ln -sfn ../sbin/umtprd "$1/usr/bin/umtprd"
# v1.1.3: the overlay only adds files, so a language dropped from the
# staged set (muos-language.txt) stayed in TARGET from an earlier build
for f in "$1"/opt/muos/share/language/*.json; do
    [ -e "/m3a/overlay/opt/muos/share/language/${f##*/}" ] || { rm -f "$f"; echo "post-build: dropped language ${f##*/}"; }
done
# M5: upstream profile.sh keeps its state in /opt/muos/share/profile/state
# (rw on upstream, the read-only p2 here): on p3 (muos-seed-share creates it)
ln -sfn /userdata/MUOS/port/profile-state "$1/opt/muos/share/profile/state"
# and muxnews caches the community posts in /opt/muos/share/news
ln -sfn /userdata/MUOS/port/news "$1/opt/muos/share/news"
# M11: PortMaster on p3 (muos-portmaster): ports fall back to
# /roms/ports/PortMaster/control.txt; the SDL controller file SDL ports
# read is written per launch (sdl-env.sh)
mkdir -p "$1/roms/ports"
ln -sfn /mnt/mmc/MUOS/PortMaster "$1/roms/ports/PortMaster"
ln -sfn /run/muos/gamecontrollerdb.txt "$1/usr/lib/gamecontrollerdb.txt"
# v1.1.3 (T3 round 6): PortMaster's muos control.txt reads
# /usr/lib32/gamecontrollerdb.txt whenever /usr/lib32 exists (the armhf
# userland): without it every port lost the pad mapping (A/B swapped)
[ ! -d "$1/usr/lib32" ] || ln -sfn /run/muos/gamecontrollerdb.txt "$1/usr/lib32/gamecontrollerdb.txt"
# v1.1.3 (T3 round 6): launchers preload the volume bar by name
# (LD_PRELOAD=libmuos-levelbar.so): the aarch64 loader finds this link, the
# armhf one /usr/lib32/libmuos-levelbar.so through its ld.so.cache
ln -sfn muos-levelbar.so "$1/usr/lib/libmuos-levelbar.so"
# T3 round 2: upstream's GPTOKEYB (runtime.sh) links PortMaster's
# libinterpose into /usr/lib at launch, which fails on the read-only root:
# gptokeyb2 then can't load and mReader & co. get no buttons
ln -sfn /mnt/mmc/MUOS/PortMaster/libinterpose.aarch64.so "$1/usr/lib/libinterpose.aarch64.so"
# M5: mount point of the slot-2 card (script/device/storage.sh; the root
# is read-only, so it must exist in the image); T3 round 3: the same for
# M15's USB storage (the mount found no /mnt/usb)
mkdir -p "$1/mnt/sdcard" "$1/mnt/usb"
# M19 T3 (user request): the theme's sounds stay MustardOS's own (the
# M4a speaker boosts of navigate/info_open/info_close are gone; p3 copies:
# muos-seed-share)
# M7 T3: mupen64plus-next rejects a state loaded before its first frames
# (the exit autosave never resumed); muxretro runs this many frames first
# (coreinfo savestate_warmup_frames; 3 restored MK64 and DK64 on the device)
printf 'savestate_warmup_frames = "5"\n' >> "$1/opt/muos/share/emulator/retroarch/info/mupen64plus_next_libretro.info"
# T3 round 34 (user request): ROMS/3DS shows as "Nintendo 3DS", like the other
# Nintendo folders; upstream's list has no 3DS (cards that have their own copy
# of the list: muos-seed-share)
python3 - "$1/opt/muos/share/info/name/folder.json" << 'PY'
import json, sys
d = {'3ds': 'Nintendo 3DS', 'n3ds': 'Nintendo 3DS', **json.load(open(sys.argv[1], encoding='utf-8'))}
open(sys.argv[1], 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, indent=2) + '\n')
PY
python3 /port/scripts/coredb-governors.py "$1/usr/share/muos-r35s/core-assign.txt" \
    "$1/opt/muos/share/info/manifest/core.json" "$1/opt/muos/share/core"
d=$1/opt/muos/script/device
for n in audio bright; do
    mv "$d/$n.sh" "$d/$n-muos.sh"
    cp /port/device/rk-r35s-p0/level-wrapper.sh "$d/$n.sh"
    chmod 0755 "$d/$n.sh" "$d/$n-muos.sh"
done
# M7 T3 ("the screen blinks once after the fade-in"): `bright.sh N` forces
# fb0/blank 0 (the frontend runs it when a screen starts, tweak.sh after a
# theme save); on this kernel that restores the fbdev mode over the UI's
# plane for one frame (DRM log: FB:69, other planes off). Skip the forced
# unblank as upstream does for rk-g350-v; a real blank/unblank (brightness
# 0 and back) still goes through.
grep -qF 'elif [ "$FORCE" -eq 1 ] && [ "$BOARD_NAME" != rk-g350-v ]; then' "$d/bright-muos.sh"
sed -i 's/elif \[ "$FORCE" -eq 1 \] && \[ "$BOARD_NAME" != rk-g350-v \]; then/elif [ "$FORCE" -eq 1 ] \&\& [ "$BOARD_NAME" != rk-g350-v ] \&\& [ "$BOARD_NAME" != rk-r35s-p0 ]; then/' "$d/bright-muos.sh"
grep -qF '[ "$BOARD_NAME" != rk-r35s-p0 ]; then' "$d/bright-muos.sh"
# The WirePlumber rules S80pipewire installs at start: the port's copy
# (state.restore-props off for the sink, M3d step 3) over the pinned one.
# T3 round 2 (RetroArch A/B swapped): the pinned RetroArch device map is
# upstream's (A = button 0); muinput's R35S profile puts A on BTN_EAST,
# which RetroArch's udev driver numbers 1 (BTN_SOUTH = B is 0). X/Y match.
# CONFIGURE_RETROARCH builds the muOS-Keys autoconfig from this file.
rad=$1/opt/muos/device/control/retroarch.device.cfg
grep -qx 'input_player1_a_btn = "0"' "$rad"
grep -qx 'input_player1_b_btn = "1"' "$rad"
sed -i -e 's/^input_player1_a_btn = "0"$/input_player1_a_btn = "1"/' \
    -e 's/^input_player1_b_btn = "1"$/input_player1_b_btn = "0"/' "$rad"
cp /port/device/rk-r35s-p0/core-wireplumber.conf "$1/opt/muos/device/control/wireplumber.conf"
chmod 0644 "$1/opt/muos/device/control/wireplumber.conf"
# Hold-to-repeat (M3e): upstream's volume.json/bright.json set handle_hold
# on these combos; the port's pinned map doesn't. muhotkey coalesces
# repeats while the previous command still runs.
python3 - "$1/opt/muos/share/hotkey/r35s-bringup.json" <<'PY'
import json, sys
path = sys.argv[1]
with open(path) as f:
    m = json.load(f)
for k in ("VOL_DOWN", "VOL_UP", "BRIGHT_DOWN", "BRIGHT_UP"):
    m[k]["handle_hold"] = True
with open(path, "w") as f:
    json.dump(m, f, indent=2)
    f.write("\n")
PY
# muxretro is built from source since M3d step 3 (build-muxretro.sh), but
# the pinned provider metadata describes the Phase 4 binary: recompute
# payload.sha256 from the target and record the source build.
python3 - "$1" /port/patches/muxretro <<'PY'
import hashlib, json, os, sys
root, patches = sys.argv[1], sys.argv[2]
d = os.path.join(root, "usr/share/muos-muxretro-provider")
def sha(path):
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()
pv = os.path.join(d, "provenance.json")
with open(pv) as f:
    m = json.load(f)
m["muxretro_build"] = {
    "builder": "port/scripts/build-muxretro.sh (Phase 4 provider source + port patches)",
    "muxretro_sha256": sha(os.path.join(root, "opt/muos/frontend/muxretro")),
    "patches": {n: sha(os.path.join(patches, n))
                for n in sorted(os.listdir(patches)) if n.endswith(".patch")},
}
with open(pv, "w") as f:
    json.dump(m, f, indent=2)
    f.write("\n")
# Last: payload.sha256 lists provenance.json too.
lines = []
with open(os.path.join(d, "payload.sha256")) as f:
    for line in f:
        _, path = line.rstrip("\n").split("  ", 1)
        lines.append(f"{sha(root + path)}  {path}\n")
with open(os.path.join(d, "payload.sha256"), "w") as f:
    f.writelines(lines)
PY
# Time zone (M4d; M13: p3 may be exFAT/FAT32, no symlinks): /etc/localtime
# follows /run/muos/localtime, which muos-clock zone makes at boot from the
# zone kept on p3 (/opt/muos/config/localtime: text, or a link on older
# cards) and the menu's Timezone screen rewrites (frontend 0004); the RTC is
# kept in UTC for busybox hwclock (the kernel reads it as UTC).
ln -sfn /run/muos/localtime "$1/etc/localtime"
rm -f "$1/etc/timezone"
mkdir -p "$1/var/lib/hwclock"
printf '0.0 0 0.0\n0\nUTC\n' > "$1/var/lib/hwclock/adjtime"
# M7: mount point for the archive install marks (S91 binds p3 there;
# script/mux/extract.sh writes update/installed/<archive>.done).
mkdir -p "$1/opt/muos/update"
echo "post-build: board/network, info sounds high-passed, coredb governors, level-script boost wrappers, wireplumber rules, hotkey hold, muxretro provenance, localtime link + RTC in UTC, update mount point, N64 state warm-up"
# M16 T3: the image cores' sha256 for Core Management's local manifest
# (muos-cores writes it; a downloaded upstream build shows as installed)
(cd "$1/opt/muos/share/core" && sha256sum ./*_libretro.so | sed 's# \./# #') > "$1/usr/share/muos-r35s/core-sha256.txt"
# M20: modules added to the pinned set (build-boot.sh extra-modules:
# usb_f_fs.ko for Direct Link and ADB/MTP) need the module index rebuilt
k44rel=4.4.189-muos-r35s-p4 k510rel=5.10.252-DavOS2
/m3a/output/host/sbin/depmod -b "$1" $k44rel
grep -q 'usb_f_fs.ko' "$1/lib/modules/$k44rel/modules.dep" || { echo 'post-build: usb_f_fs missing in modules.dep' >&2; exit 1; }
grep -q '88x2bu.ko' "$1/lib/modules/$k510rel/modules.dep" || { echo 'post-build: 5.10 modules incomplete' >&2; exit 1; }
# M20 (decision 63): each bundled core's pin date (core-pin-dates.py)
grep -v "^#" /port/packaging/core-pin-dates.txt > "$1/usr/share/muos-r35s/core-pin-dates.txt"
# M19 (decision 79): 5.10 is the default kernel, so its Mali userspace is
# the active one: libmali g29p1 (GLES, GBM, Vulkan 1.3), shipped
# unmodified with its Arm EULA (pinned inputs: stage-k510.sh), and the
# arm32 driver for the 32-bit ports: libmali g24p0 (round 18 T3 5: the
# g29p1 arm32 builds abort or deadlock on GameMaker ports), 38 MB, packed
# below into mali32.sqfs (xz: read on 5.10 only) with an empty placeholder
# at its path, the bind target of S05muos-kernel-stack (the sqfs on 5.10,
# r13p0's arm32 member on 4.4). The 4.4 stack, which only
# runs on 4.4's r13p0 kbase, goes into /usr/share/muos-r35s/kernel44.sqfs
# (gzip: 4.4's squashfs has zlib only): its modules, the Hardkernel r13p0
# aarch64 binary (M9, decision 35: unmodified, sha256 2a067ea3...) and the
# arm32 one (M20, c02265ed...). S05muos-kernel-stack mounts it over these
# paths when 4.4 boots. Programs find the active driver by the libmali.so.1
# link (the sysroot keeps r13p0's SONAME for linking).
k44=/m3a/output/build/kernel44; rm -rf $k44; mkdir -p $k44/lib/modules $k44/usr/lib $k44/usr/lib32
mali=/work/foundation/provider-source/lib/aarch64-linux-gnu/libmali-bifrost-g31-rxp0-gbm.so
[ "$(sha256sum < "$mali" | cut -d' ' -f1)" = 2a067ea38256c3de139b2a5396d3101f7c7777b1e19d59017b2c02172500d0ea ]
cp "$mali" $k44/usr/lib/libmali-bifrost-g31-rxp0-gbm.so
[ "$(sha256sum < "$1/usr/lib32/libmali.so.1" | cut -d' ' -f1)" = c02265ed3168d0be1313bc61f9e6832bf148a5e49bf4090d01e1626bfb17632c ] ||
    { echo 'post-build: /usr/lib32/libmali.so.1 is not r13p0' >&2; exit 1; }
mv "$1/usr/lib32/libmali.so.1" $k44/usr/lib32/libmali.so.1
ln -sfn libmali-bifrost-g31-g24p0-gbm.so "$1/usr/lib32/libmali.so.1"
mv "$1/lib/modules/$k44rel" $k44/lib/modules/
mkdir "$1/lib/modules/$k44rel" # mount point
chmod 755 $k44/usr/lib/*.so $k44/usr/lib32/*
rm -f "$1/usr/lib/libmali-bifrost-g31-rxp0-gbm.so"
/m3a/output/host/bin/mksquashfs $k44 "$1/usr/share/muos-r35s/kernel44.sqfs" \
    -comp gzip -noappend -all-root -no-xattrs -quiet > /dev/null
rm -rf $k44
m32=/m3a/output/build/mali32 lib32mali=$1/usr/lib32/libmali-bifrost-g31-g24p0-gbm.so
[ "$(sha256sum < "$lib32mali" | cut -d' ' -f1)" = b49886c16f0bf624f270e22e03031dc334878a2b902d1de6bbbb474701d35fe0 ] ||
    { echo 'post-build: the arm32 libmali is not g24p0' >&2; exit 1; }
rm -rf $m32; mkdir -p $m32; mv "$lib32mali" $m32/; chmod 755 $m32/*
/m3a/output/host/bin/mksquashfs $m32 "$1/usr/share/muos-r35s/mali32.sqfs" \
    -comp xz -noappend -all-root -no-xattrs -quiet > /dev/null
rm -rf $m32; : > "$lib32mali"; chmod 755 "$lib32mali"
# v1.1.2: the versioned names Mesa systems have (PortMaster ports and the
# prebuilt standalone emulators link libGLESv2.so.2 / libEGL.so.1)
# M17: libmali.so too, the name upstream applications look for to point SDL
# at the Mali EGL (2048 Plus: SDL_VIDEO_EGL_DRIVER, else its bundled glvnd
# libEGL wins); every other link of the rockchip-mali recipe follows
for l in libEGL.so.1 libGLESv2.so.2 libGLESv1_CM.so.1 libgbm.so.1 libmali.so \
    $(cd "$1/usr/lib" && find . -maxdepth 1 -type l -lname 'libmali-bifrost-g31-rxp0-gbm.so' | sed 's#^\./##'); do
    ln -sfn libmali-bifrost-g31-g29p1.so "$1/usr/lib/$l"
done
# M17: upstream's mReader links libxml2.so.2 (libxml2 2.13 and older); the
# seven parser calls it makes are the same in Buildroot's 2.15 (.so.16)
[ ! -e "$1/usr/lib/libxml2.so.16" ] || ln -sfn libxml2.so.16 "$1/usr/lib/libxml2.so.2"
# M9 rc1 T3: first-boot defaults of a fresh card (p3 seeds its config from
# these once). Some pinned config files carried the bench's own values:
# English (upstream), the saved volume at 50 % and startup volume
# "previous" (settings/advanced/volume 3 = the device maximum, 100 %),
# upstream's debug_mode 0 (2 logs every module to the card).
c=$1/opt/muos/config
printf 'English\n' > "$c/settings/general/language"
printf '50\n' > "$c/settings/general/volume"
printf '0\n' > "$c/settings/advanced/volume"
printf '0\n' > "$c/system/debug_mode"
# v1.3.2.1: muos-run-bounded refuses more than 120 s (exit 125, the step
# doesn't run at all; a 230 s S89 left the card unmounted)
for n in $(sed -n 's/.*) echo \([0-9]*\) ;;.*/\1/p' "$1/usr/libexec/muos-rc") \
    $(grep -rhoE 'muos-run-bounded [0-9]+' "$1/etc/init.d" "$1/usr/libexec" "$1/sbin" 2>/dev/null | cut -d' ' -f2); do
    [ "$n" -ge 1 ] && [ "$n" -le 120 ] || { echo "muos-run-bounded limit $n is over its maximum (120)" >&2; exit 1; }
done
