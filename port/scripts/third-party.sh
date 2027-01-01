#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M9 item 5: write the third-party notice shipped in the image
# (rootfs/usr/share/muos-r35s/THIRD-PARTY.txt) from the pinned sources.
#   third-party.sh   rewrite it (run after changing a pin; commit the result)
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
out=$repo/port/device/rk-r35s-p0/rootfs/usr/share/muos-r35s/THIRD-PARTY.txt
declare -A lic=([picante8]=GPL-3.0 [fake08]="MIT (z8lua MIT)" [snes9x2005]="Snes9x licence (non-commercial)" [gpsp]=GPL-2.0 [picodrive]="PicoDrive licence (non-commercial)"
  [pcsx_rearmed]=GPL-2.0 [stella2014]=GPL-2.0 [prosystem]=GPL-2.0 [handy]=Zlib [pce_fast]=GPL-2.0 [ngp]=GPL-2.0
  [wswan]=GPL-2.0 [bluemsx]=GPL-2.0 [gearcoleco]=GPL-3.0 [gearsystem]=GPL-3.0 [pokemini]=GPL-3.0
  [fbneo]="FBNeo licence (non-commercial)" [mame2003_plus]="MAME licence (non-commercial)" [mupen64plus_next]=GPL-2.0
  [dosbox_pure]=GPL-2.0 [flycast]=GPL-2.0 [ppsspp]=GPL-2.0+ [flycast2]=GPL-2.0 [flycastvl]=GPL-2.0
  [melonds]=GPL-3.0 [yabasanshiro]=GPL-2.0 [gambatte]=GPL-2.0 [fceumm]=GPL-2.0
  [prboom]=GPL-2.0 [ecwolf]=GPL-2.0 [nxengine]=GPL-3.0 [tyrquake]=GPL-2.0 [vitaquake2]=GPL-2.0 [atari800]=GPL-2.0
  [a5200]=GPL-2.0 [cap32]=GPL-2.0 [quasi88]=BSD-3-Clause [supergrafx]=GPL-2.0 [pcfx]=GPL-2.0 [vb]=GPL-2.0
  [potator]=Unlicense [freej2me]="GPL-3.0 (inside its jar: ObjectWeb ASM, BSD-3-Clause)" [superwhizkid]="GPL-2.0+ (Terminus font OFL-1.1)" [gw]=Zlib [vice_x64]=GPL-2.0 [hatari]=GPL-2.0 [neocd]=LGPL-3.0 [np2kai]=MIT [puae2021]=GPL-2.0
  [tic80]=MIT [ardens]=MIT [vircon32]=BSD-3-Clause [chailove]=MIT [mgba]=MPL-2.0
  [genesis_plus_gx]="Genesis Plus GX licence (non-commercial)" [snes9x]="Snes9x licence (non-commercial)"
  [swanstation]=GPL-3.0 [gearboy]=GPL-3.0 [arqn64]=GPL-2.0 [arqgba]="GPL-2.0 (mGBA parts MPL-2.0, SameBoy parts MIT)"
  [easyrpg]="GPL-3.0 (inside it: liblcf, fmt, libxmp and pixman MIT, ICU Unicode-3.0, inih, Ogg, Vorbis, Opus, Opusfile and SpeexDSP BSD, mpg123 LGPL-2.1)")
# M16: built by build-cores.sh but not in the image (Nestopia 58 fps, Mesen crashes,
# arqN64 slower than Mupen64Plus: emulator-survey)
# flycast2: decision 123, only the source of the standalone Flycast v2.7
declare -A unshipped=([nestopia]=1 [mesen]=1 [arqn64]=1 [flycast2]=1)
rev() { awk -v p="$1" '$1 == p {print $2}' "$repo/docs/upstream-revisions.txt"; }
{
cat <<EOF
MustardOS for R36S/R35S (unofficial port): third-party components
==================================================================
This firmware is an UNOFFICIAL port of MustardOS (muOS) to the R36S/R35S.
It is not made, approved or supported by the MustardOS team: ask for
help at https://github.com/laurorual/MustardOS-R36S-port, not on the
MustardOS channels.

Each component keeps its own licence (details: docs/LICENSING.md in the
repository). GPL/LGPL sources: the exact revisions below, the port's
patches and build scripts are published as the source bundle of every
release on the project's GitHub page (also on request for three years
after the last release). Non-commercial licences (marked) forbid selling
this firmware or bundling it with a commercial product.

Closed components without published terms (Mali userspace, DraStic, the
DraStic hook) are included as other community firmwares
(dArkOS, ArkOS) do, with credit to their authors. Authors who want a
component removed: open an issue on the project page and it is removed
in the next release.

System
- MustardOS frontend, GPL-3.0: https://github.com/MustardOS/frontend $(rev muos-2612/frontend) + the port's patches
- MustardOS internal scripts and share data, GPL-3.0: https://github.com/MustardOS/internal $(rev muos-2612/internal)
- MustardOS language pack, GPL-3.0: https://github.com/MustardOS/language ($(awk '$1 ~ /^26/ {printf "%s%s", s, $2; s = ", "}' "$repo/port/packaging/muos-language.txt"))
- MustardOS themes (MustardOS, C64, Dracula, GB Dark, Orange, mubiOS), sounds, glyphs and the press-kit boot screen
  (the boot logo, with the port's text added below the badge), CC BY-NC 4.0
  (https://muos.dev/press), included with the MustardOS team's permission. Credits: MustardOS theme by
  Bitter Bizarro (boot logo LMarcoMiranda, icon glyphs Line Icons 5, overlay indicators AntiKk, navigation
  sounds Aedilic Inc.); C64, Dracula and Orange by antiKk; GB Dark by inteLLiAim (original: Alukim);
  mubiOS by RazamaBazakart.
- Linux kernel 5.10 (the default; DavOS, dArkOSen BSP kernel), GPL-2.0: https://github.com/djparentx/dArkOSen-BSP-kernel
  fec2d9be5a199a98f0297063ebad8041851e083e + the port's patches; USB Wi-Fi drivers (GPL-2.0): morrownr 8821cu,
  88x2bu, 8812au, 8821au, kelebek333 rtl8188fu, lwfinger rtl8723bu and rtl8723du, and aircrack-ng rtl8188eus at the commits in the source bundle
- Linux kernel 4.4 (rk351 BSP, the optional kernel), GPL-2.0: https://github.com/christianhaitian/linux $(git -C "$repo/build/phase4/linux-base" rev-parse HEAD 2>/dev/null || echo see-build-boot.sh)
- U-Boot, GPL-2.0+: https://github.com/christianhaitian/RG351MP-u-boot 5606e804ffe8f9e5427d55c8da04c638f01a9391 + the port's patches
- Rockchip rkbin boot payloads (DDR init, miniloader, BL31, BL32), rkbin LICENSE: https://github.com/rockchip-linux/rkbin
- Buildroot 2025.02 root filesystem packages: licences and sources per package (Buildroot legal-info in the source bundle)
- Mali-G31 g29p1 userspace driver (c) Arm Limited, as published by Rockchip (libmali-next), unmodified (aarch64 with
  Vulkan), and the arm32 g24p0 one (libmali, in mali32.sqfs), unmodified, for the 5.10 kernel; Arm Mali userspace
  driver EULA in /usr/share/licenses/libmali-g29p1
- Mali-G31 r13p0 userspace driver (c) Arm Limited, as published by Hardkernel for the ODROID-GO Advance
  (rk3326_r13p0_gbm_with_vulkan_and_cl.zip), unmodified (the aarch64 and the arm32 member), for the 4.4 kernel;
  proprietary, no terms were supplied with it
- Khronos Vulkan loader 1.3.262, Apache-2.0: Buildroot package, source in the bundle
- armhf (32-bit) libraries in /usr/lib32 for PortMaster ports: a second Buildroot 2025.02 build (glibc, SDL2, PipeWire
  client, codecs...); licences and sources per package in the source bundle (legal-info)
- Bluetooth: BlueZ 5.79 (GPL-2.0+, LGPL-2.1+), SBC (LGPL-2.1+); USB function: android-tools adbd (Apache-2.0, BSD): Buildroot packages, sources in the bundle
- Bluetooth firmware rtl_bt/rtl8821c_fw.bin (linux-firmware 20200122) and rtl8821c_config.bin (20261019); rtl8723b,
  rtl8723d, rtl8821a, rtl8822b and rtl8761a (20200122), unmodified, (c) Realtek, redistributable
  (LICENCE.rtlwifi_firmware.txt)
- Fonts: Noto Sans SC/TC/JP/KR and Noto Sans, JetBrains Mono (SIL OFL-1.1), M+ (M+ FONT LICENSE), shipped by MustardOS
- MustardOS background music and credits media (share/media/music, share/media/credits), Pickles shaders,
  colour filters and overlay images: from MustardOS internal, CC BY-NC 4.0 like the themes
- In the MustardOS frontend, statically linked (texts in /usr/share/licenses/muos-frontend, sources in the bundle):
  FFmpeg 9.1 (GPLv3 build), libarchive 3.8.11 (BSD-2-Clause), OpenSSL 4.1.0 (Apache-2.0), rcheevos (MIT), libchdr 0.3.0
  (BSD-3-Clause), Mojibake 0.8.0 (MIT); Wasabi: libopenmpt 0.8.10 (BSD-3-Clause), libgme 0.6.5 (LGPL-2.1), libsidplayfp
  3.1.2 (GPL-2.0+), vgmstream r2168 (ISC); Chutney (muxreader): MuPDF 1.28.6 (c) Artifex Software (AGPL-3.0); USB file
  transfer (mumtp): uMTP-Responder b174b03a (GPL-3.0)
- RetroArch v1.22.2, GPL-3.0: https://github.com/libretro/RetroArch 69a4f0ea1e8aaf442ae4858f2e7f2b31a1776576 + the port's
  patches (MustardOS's Ozone scale, Fn opens the menu); its data folder is downloaded from MustardOS
- dfrotz 2.55 (Frotz), GPL-2.0-or-later: https://gitlab.com/DavidGriffith/frotz acf205585a9472d27c07c0fe62da4b8bc89d1ec7
- ttyd 1.7.7 (web terminal), MIT: https://github.com/tsl0922/ttyd (the official ttyd.aarch64 release binary;
  its static libraries: libwebsockets and libuv MIT, json-c MIT, mbedTLS Apache-2.0, zlib)
- Syncthing is NOT included: Connectivity -> Web Services -> Syncthing downloads the official v2.0.2 release
  (MPL-2.0, https://github.com/syncthing/syncthing) to the card on its first start
- libvpx 1.13.1 (libvpx.so.8, decoders only), BSD-3-Clause: https://github.com/webmproject/libvpx
  10b9492dcf05b652e2e4b370e205bd605d421972 (for MustardOS's OpenBOR builds)
- libgomp.so.1 (GCC 13.4.0's OpenMP runtime, for Scrappy's Skyscraper), GPL-3.0-or-later with the GCC Runtime Library
  Exception 3.1: built from the toolchain's gcc-13.4.0 source (in the source bundle, legal-info gcc-final)
- vTree Gold, 2048 Plus, RetroArch's data, the Java runtime, mReader, XRoar, Crisp Game Lib, OpenBOR and the MIDI soundfonts
  are NOT included: Task Toolkit -> Extras downloads them from MustardOS
  (https://github.com/MustardOS/internal, the pinned commit) to the card; Pyxel (MIT) is NOT included:
  Extras -> Install Pyxel downloads it from PyPI (https://pypi.org/project/pyxel/) to the card
- Model device trees (experimental, $(grep -v '^#' "$repo/port/packaging/models.txt" | grep -vcE '^[^ ]*@(uboot|panel) ') R36S models): from dArkOSen (MIT, https://github.com/djparentx/dArkOSen-R36S
  $(awk '$1 == "refs/darkosen" {print substr($2, 1, 12)}' "$repo/docs/upstream-revisions.txt")) with the port's changes; derived from the GPL-2.0 kernel device trees, their source is in the bundle;
  the clone models' U-Boot control device trees (uboot-*.dtb) also from dArkOSen, unmodified (the Y3506 2601 one: with that panel's data), derived from GPL-2.0+ U-Boot
- Wi-Fi firmware for the mainline USB drivers (mt7601u, rt2800usb, rt73usb, rtl8192cu, r8712u, r8723au):
  linux-firmware $(awk '$1 == "tag" {print $2}' "$repo/port/packaging/wifi-firmware.txt"), unmodified, (c) MediaTek/Ralink and Realtek, redistributable
  (LICENCE.ralink-firmware.txt, LICENCE.ralink_a_mediatek_company_firmware, LICENCE.rtlwifi_firmware.txt
  in /usr/share/licenses/linux-firmware): https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
- Atheros AR9271/AR7010 open firmware 1.4.0 for ath9k_htc (5.10 kernel), from the same linux-firmware tag, unmodified:
  (c) Qualcomm Atheros and others, ClearBSD/ISC, with eCos files under GPL-2.0 with the eCos exception
  (LICENCE.open-ath9k-htc-firmware); its source (qca/open-ath9k-htc-firmware, tag 1.4.0) is in the source bundle
- PortMaster is NOT included: Applications -> PortMaster downloads it on its first start from
  https://github.com/PortsMaster/PortMaster-GUI (MIT; its tools carry their own licences in
  MUOS/PortMaster/licenses); its runtimes and ports come from the PortMaster project and their authors
- Pocket Native (Nintendo 3DS) is NOT included: the first game opened in ROMS/3DS downloads it from
  https://github.com/whovian64/pocket-native (MIT; its bundled parts carry their own licences in its engine folder)
- Scrappy is NOT included: Applications -> Scrappy downloads it on its first start from
  https://github.com/saitamasahil/scrappy (MIT; its bundled Skyscraper, LOVE and libraries carry their own licences)

Libretro cores
EOF
bash -c 'source <(sed -n "/^table()/,/^}/p" "$1"); table' _ "$repo/port/scripts/build-cores.sh" |
while read -r n url commit _; do [ -z "${unshipped[$n]:-}" ] || continue; echo "- $n, ${lic[$n]:-see source}: $url $commit"; done
cat <<EOF
  (np2kai, prboom and freej2me with port/patches/cores/NAME). Data in MUOS/bios: prboom.wad and ecwolf.pk3 (GPL-2.0), the
  Cave Story data (freeware, Studio Pixel), blueMSX's Machines and Databases with C-BIOS 0.23 (BSD-2-Clause,
  http://cbios.sourceforge.net/, licence in each C-BIOS folder; no proprietary machine ROMs).
- Configuration -> Cores (Core Management) downloads are MustardOS's own (MustardOS/extra releases), not
  distributed with this image.
EOF
cat <<EOF

Standalone emulators
- Mupen64Plus (core, ui-console, audio/input-sdl, rsp-hle, video-rice) and GLideN64, GPL-2.0: https://github.com/mupen64plus, https://github.com/gonetz/GLideN64 (revisions in build-mupen64plus-sa.sh)
- Mupen64Plus-pirry 1.5.2 (N64 libretro core by pirrypirrypirry), GPL-2.0, the author's unmodified binary release:
  https://github.com/pirrypirrypirry/Mupen64Plus-pirry-release; based on mupen64plus-pow2 (beebono), Mupen64Plus,
  GLideN64 (gonetz) and parallel-n64's Vulkan layer. Source: https://github.com/pirrypirrypirry/Mupen64Plus-pirry (also in the source bundle)
- PPSSPP standalone v2.0.2, GPL-2.0+: https://github.com/hrydgard/ppsspp facf1f401c5fe1cf56c66463352c80ec1f2f7419 with jokubasver's RK3326 patches (https://github.com/lcdyk0517/3326_cores_builds 17ad21027563e70241680686f916829ec00498bd)
- DavPSP v1.0.0, GPL-2.0+ (PPSSPP fork by djparentx; bundles SoundTouch, LGPL-2.1): https://github.com/djparentx/DavPSP e6e36db71eff5ea53ecb7310c4fd7f8f4fe8b895
- Flycast standalone v2.7, GPL-2.0: https://github.com/flyinghead/flycast with jokubasver's RK3326 patches (3326_cores_builds, as above); SoundTouch b281fda4 (LGPL-2.1)
- YabaSanshiro standalone, GPL-2.0: https://github.com/christianhaitian/yabasanshiro-standalone c7618d2ecbf77b1e8188fa8af4fa1cfb34833a72 (Boost 1.83.0 static, BSL-1.0)
- YabaSanshiro-pirry 1.6.5, GPL-2.0-or-later: https://github.com/pirrypirrypirry/yabasanshiro-pirry fab667e169c594429fa9a70887ea781e069e9ea2 (its components: THIRD-PARTY-NOTICES.md next to the binary)
- DavStation v1.0.0, GPL-3.0 (DuckStation fork by djparentx): https://github.com/djparentx/DavStation 269e2b654b67a8277eea0999e9b113fc990a4ab5; SDL 3.2.0, SoundTouch (LGPL-2.1), shaderc, SPIRV-Cross, cpuinfo, libwebp, libbacktrace and the rest: resources/thirdparty.html next to the binary; OpenBIOS (PCSX-Redux), MIT: https://github.com/pcsx-redux/nugget 7d8f44d6044c6474ddf41bf8af30e5b3f5c5c91e (OPENBIOS-LICENSE next to the binary)
- DavCast v1.0.0, GPL-2.0 (Flycast fork by djparentx): https://github.com/djparentx/Davcast 4b55f9979d919ec1f0bd45c867763bf73915d8be with its submodules; SoundTouch b281fda4 (LGPL-2.1)
- DSperate v4.6.0, GPL-3.0 (without its built-in analog controls database, which has no licence): https://github.com/beebono/DSperate 6e87946d10732cd6d56b6399bdf4d53029086b42; FreeBIOS: LICENSE.freebios next to the binary
- ScummVM v2026.4.0 (standalone and libretro core), GPL-3.0+: https://github.com/scummvm/scummvm $(git -C "$repo/build/scummvm-src" rev-parse HEAD 2>/dev/null) (libogg, libvorbis, FLAC: BSD-3-Clause)
- DraStic r2.5.2.2 (c) Exophase, freeware, closed source, unmodified: https://drastic-ds.com
- advanced_drastic hook libadvdrastic.so (trngaje, based on steward-fu's drastic-steward work), redistributed with the author's permission (no licence yet):
  https://github.com/trngaje/advanced_drastic d445a56349cce68f5337d02c9fe890de9d390f3f (libjson-c: MIT)
- DraStic 640x480 layout art (steward-fu's collection; redistributed and modified with steward-fu's permission, 2026-11-27), via
  https://github.com/trngaje/drastic_layout e8dc3eb5bb51351bf3e93229e388ae9e5fea9adc
  Contributors: 河馬, 皓, CrazySiz, 雯瑾文曦, Dana, FlyHoney, 背包胖熊, 小凱, Schmurtz, Totofaki, XK, tGecko, Aemiii91, Steward_Fu
EOF
} > "$out"
echo "wrote ${out#"$repo"/} ($(wc -l < "$out") lines)"
