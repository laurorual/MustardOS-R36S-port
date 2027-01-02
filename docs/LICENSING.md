# Licensing

Single source for the licences of everything the public image
distributes (decisions 34–38 in [decisions.md](decisions.md)).
`port/packaging/pending-licenses.json` mirrors the non-open rows;
`THIRD-PARTY.txt` in the image (`port/scripts/third-party.sh`) is the
user-facing notice generated from the same pins. Update all three
together. Checked 2026-11-25.

**States:** **open** = an open-source licence; we ship the corresponding
source in the release's source bundle (`make-source-bundle.sh`) where the
licence asks for it. **permitted** = the rights holder or the licence
grants redistribution explicitly. **community practice** = closed or
unlicensed, no answer to our request; bundled as dArkOS/ArkOS do, with
credits and the known terms; removed if the author asks (decision 35).
**removed** = not in the public image.

Non-commercial licences (NC below) forbid selling the firmware or bundling
it with a commercial product. The port itself is free and must stay so.

## System

| Component | Version / pin | Licence | State |
|---|---|---|---|
| Port code (scripts, device files, patches, own tools incl. muos-kmsgrab (M15); v1.1.1: the glyphs `muxtask/update.svg`, `muxtask/cloud.svg`, `muxapp/splore.svg` added to the MustardOS theme, drawn by the port) | this repository | MIT (`LICENSE`); patches to GPL code follow that code's licence | open |
| MustardOS frontend 2612 Supernova (M25: the menu, Pickles, Wasabi, Chutney, Mustard Terminal, muinput, the daemons and tools) | MustardOS/frontend at the `muos-2612/frontend` pin of `upstream-revisions.txt` + `port/patches/supernova`, built by `build-frontend.sh` | GPL-3.0 (vendored deps: their own, texts in `/usr/share/licenses/muos-frontend`) | open |
| Libraries linked statically into the frontend (M25): FFmpeg 9.1 (`--enable-gpl --enable-version3`), libarchive 3.8.11, OpenSSL 4.1.0, rcheevos `14331732`, libchdr 0.3.0, Mojibake 0.8.0, libopenmpt 0.8.10, libgme 0.6.5, libsidplayfp 3.1.2, vgmstream r2168, MuPDF 1.28.6 (Chutney), uMTP-Responder `b174b03a` (mumtp) | upstream's `external/build.sh`, tarballs checked by sha256 and in the source bundle | GPL-3.0 (FFmpeg build, uMTP-Responder), AGPL-3.0 (MuPDF: `muxreader` as a whole), GPL-2.0+ (libsidplayfp), LGPL-2.1 (libgme), BSD, MIT, ISC, Apache-2.0 | open |
| MustardOS internal scripts, configs, share data | MustardOS/internal at the `muos-2612/internal` pin (640x480 subset, `fetch-supernova.sh`); two launchers of Extras from 2606 `550cc58f` | GPL-3.0 | open |
| MustardOS language packs | the 2612 and 2606 releases pinned in `port/packaging/muos-language.txt` | GPL-3.0 | open |
| MustardOS themes (MustardOS, C64, Dracula, GB Dark, Orange, mubiOS), sounds, glyphs, name; M14: the background music, the credits media, the Pickles shaders, colour filters and overlay images | the internal pin's share/theme, share/media/{music,credits}, share/{shader,filter,overlay} | CC BY-NC 4.0 (muos.dev); credits below | permitted (MustardOS team, 2026-11-25, on the conditions of decision 34) |
| blueMSX system data (machine configs, databases; M14) and C-BIOS 0.23 (MSX, MSX2, MSX2+ substitute BIOS) | internal `550cc58f` init/MUOS/bios/{Machines,Databases} without the proprietary machine ROMs (list hash in `build-image.sh`) | databases: their authors' notes (blueMSX team), shipped as by MustardOS and the libretro system packs; C-BIOS: BSD-2-Clause (`cbios.txt` in each C-BIOS folder) | community practice (databases); permitted (C-BIOS) |
| dfrotz 2.55 (Frotz, the ext-frotz core in Mustard Terminal; M14) | gitlab.com/DavidGriffith/frotz tag 2.55 `acf20558`, built by `build-dfrotz.sh` | GPL-2.0-or-later | open (source in the bundle) |
| RetroArch v1.22.2 (M18; M20: v1.21.0 → v1.22.2) | libretro/RetroArch `69a4f0ea` + `port/patches/retroarch` (MustardOS's tool/retroarch-patches 001 redone; Fn opens the menu), built by `build-retroarch.sh`; its data folder downloaded by the user from MustardOS/internal (muos-extra) | GPL-3.0 | open (source in the bundle) |
| ttyd 1.7.7 (web terminal, M15) | the official release binary `ttyd.aarch64` (sha256 `b38acadd…`, static: libwebsockets, libuv, json-c, mbedTLS/OpenSSL, zlib), identical to MustardOS's `bin/ttyd` | MIT (static parts: MIT, Apache-2.0, zlib) | permitted |
| Syncthing v2.0.2 (M15) | not in the image: `muos-syncthing` downloads the official `syncthing-linux-arm64-v2.0.2.tar.gz` (sha256 `f3972752…`) to p3 when the service is first enabled | MPL-2.0 | permitted (not distributed by the port) |
| libvpx 1.13.1 (M17, `libvpx.so.8`, decoders only) | webmproject/libvpx `10b9492d`, built by `build-libvpx.sh` for MustardOS's OpenBOR builds (Buildroot's libvpx 1.16 is `.so.11`) | BSD-3-Clause | permitted (source in the bundle) |
| libgomp 13.4.0 (v1.2.1, `/usr/lib/libgomp.so.1`, GCC's OpenMP runtime: Scrappy's bundled Skyscraper links Ubuntu's libb2, which needs it) | the toolchain's own GCC 13.4.0 source (`gcc-final` in legal-info), built by `build-libgomp.sh` with the Buildroot cross compiler | GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 | open (source in the bundle) |
| MustardOS Extras (M17/M18): vTree Gold, 2048 Plus, RetroArch's data, the Zulu Java runtime, mReader, XRoar, Crisp Game Lib, OpenBOR, the MIDI soundfonts (General User GS, JNS-GM 2, Weeds GM3, 8MB GM SFX); Pyxel | **not distributed**: `muos-extra` downloads each folder from MustardOS/internal at the pinned commit (blob ids checked) to the user's card; Pyxel comes from PyPI (`pip install --user pyxel`, as upstream's ext-pyxel.sh) | their own licences (in each folder: mReader, XRoar, Crisp LICENSE files; OpenBOR BSD-3-Clause; Zulu GPL-2.0 with Classpath exception) | no distribution duty (the user's download) |
| Linux kernel 4.4 (rk351 BSP; since M19 the optional kernel, its modules in `kernel44.sqfs`) + in-tree modules incl. rtl8821cu Wi-Fi | christianhaitian/linux `d8402159` + `port/patches/kernel`; also the M2 Image (`780935823…`, reproduced by `build-boot.sh kernel-ref`) as the previous boot record | GPL-2.0 | open |
| Linux kernel 5.10 (M19, decision 79: the default kernel) + its modules and the out-of-tree USB Wi-Fi drivers 8821cu, 88x2bu, 8812au, 8821au (M21) (morrownr), rtl8188fu (kelebek333), rtl8723bu (lwfinger, M21), rtl8723du (lwfinger, issue #7) and rtl8188eus (aircrack-ng, issue #3) | djparentx dArkOSen-BSP-kernel DavOS-5.10 `fec2d9b` + `port/patches/kernel-5.10`, built by `build-kernel-510.sh` (drivers at the pins there + `port/patches/wifi-*`) | GPL-2.0 | open (source in the bundle: `linux-5.10`, `wifi-*`) |
| U-Boot | christianhaitian/RG351MP-u-boot `5606e804` + the port's tree (`uboot-tree.py`), `uboot.img` `159e086c…` built by `build-boot.sh uboot` | GPL-2.0+ | open (the old "dirty" banner = a patched tree; source and patches are in the bundle) |
| Rockchip boot payloads (DDR 333 MHz v1.10, miniloader v1.12, BL31 v1.14, BL32 v1.10) | rkbin (byte-identical; trust.img `3531668a…`) | rkbin LICENSE: use, copy, distribute; no reverse engineering | permitted |
| Buildroot root filesystem (83 packages: glibc, busybox, SDL2, PipeWire, wpa_supplicant, dropbear, curl, ffmpeg, …) | Buildroot 2025.02.19; SDL2 with `port/patches/phase4-graphics/sdl2` (GBM provider, v1.1.1: no default KMSDRM cursor, v1.1.2: a refused async page flip falls back to vblank); PipeWire with `port/patches/phase4-graphics/pipewire` (v2.0.1: `alsa.keep-active`) | per package (`legal-info/manifest.csv` in the bundle) | open |
| Mali-G31 userspace driver for the 4.4 kernel | Hardkernel `rk3326_r13p0_gbm_with_vulkan_and_cl.zip` (sha256 `ef1a18fa…`), aarch64 member `2a067ea3…`, shipped **unmodified** (since M19 inside `/usr/share/muos-r35s/kernel44.sqfs`, mounted over the g29p1 file when 4.4 runs) | Arm proprietary; no terms in the archive | community practice |
| Mali-G31 userspace driver for the 5.10 kernel (M19, decision 79: the default) | Rockchip `libmali-bifrost-g31-g29p1.so` (GLES, GBM and Vulkan 1.3; sha256 `9a931238…`) from the libmali-next mirror (JeffyCN mirrors `bf621d15`), unmodified as `/usr/lib/libmali-bifrost-g31-g29p1.so` (+ the libEGL/GLES/gbm/libmali.so.1 links), with its `END_USER_LICENCE_AGREEMENT.txt` in `/usr/share/licenses/libmali-g29p1` (Arm LES-PRE-20769, sha256 `a78acc73…`) | Arm Mali userspace driver EULA: use, copy and redistribute the whole driver; keep the notices, ship the licence text, no Arm marks in marketing, no reverse engineering | permitted (terms in the archive, unlike r13p0) |
| Mali-G31 arm32 userspace driver for the 5.10 kernel (M19; round 18 T3 5 replaced the g29p1 arm32 build, which aborts on GameMaker ports) | Rockchip `libmali-bifrost-g31-g24p0-gbm.so` (GLES, GBM, OpenCL; sha256 `b49886c1…`) from the same mirror's libmali branch (`34f62629`), unmodified inside `/usr/share/muos-r35s/mali32.sqfs` (xz), bound over its empty placeholder `/usr/lib32/libmali-bifrost-g31-g24p0-gbm.so` on 5.10 (the `libmali.so.1` link names it) | the same Arm EULA (the libmali branch ships the identical licence text) | permitted |
| Khronos Vulkan loader 1.3.262 (M19) | Buildroot 2025.02.19 package `vulkan-loader` (+ `vulkan-headers`); vulkaninfo only in the developer trial tools (`build-vulkan-trial.sh`) | Apache-2.0 | open (legal-info) |
| Fonts: Noto Sans (SC/TC/JP/KR), M+ | from MustardOS | SIL OFL-1.1, M+ FONT LICENSE | open |
| Boot logo (U-Boot and the splash until the menu) | MustardOS press-kit boot screen `images/mustardos-boot-screen-640x480.png` (sha256 `84b30eb3…`, badge as supplied) + the port's text "R36S / R35S", "unofficial port" (`make-boot-logo.py`) | CC BY-NC 4.0 (MustardOS); the text MIT | permitted (decision 34) |
| Model DTBs (M10, experimental; 22 R36S models + M22's 13 clone models) | dArkOSen `28f5427` `boot/dtb` (pinned by sha256 in `port/packaging/models.txt`) + the port's deltas (mmc aliases, no GPU 600 MHz OPP; clones: no `use-ext-amplifier`; M19: the 13 models with `rockchip,key` volume keys get the same keys as a `/muos-adc-keys` node for 5.10; `make-dtb-model.sh`) | dArkOSen repository MIT; the device trees derive from the GPL-2.0 kernel DTS: their decompiled DTS is in the source bundle (`model-dts`) | open |
| Clone U-Boot control DTBs (M22; p1 `uboot-<sha12>.dtb`) | dArkOSen `28f5427` `boot/dtb/clone/*/rg351v-uboot.dtb`, unmodified (pinned `@uboot` lines in `models.txt`) | dArkOSen repository MIT; derived from GPL-2.0+ U-Boot device trees (decompiled DTS in the source bundle with the models) | open |
| Wi-Fi firmware for the mainline USB drivers (mt7601u, rt2800usb, rt73usb, rtl8192cu, r8712u, r8723au; M10; M19: the 5.10 rtl8188fu, r8188eu, rtl8xxxu) | linux-firmware tag `20261019`, 15 files pinned in `port/packaging/wifi-firmware.txt`, shipped **unmodified** in `/lib/firmware` with the 3 licence files in `/usr/share/licenses/linux-firmware` | MediaTek/Ralink and Realtek redistributable binary licences (keep the notice; no reverse engineering) | permitted |
| Atheros AR9271/AR7010 firmware for ath9k_htc (M21, 5.10 only, experimental; user OK 2026-12-18) | linux-firmware tag `20261019` `ath9k_htc/htc_9271-1.4.0.fw`, `htc_7010-1.4.0.fw` (open-ath9k-htc-firmware 1.4.0), pinned in `wifi-firmware.txt`, shipped **unmodified** with `LICENCE.open-ath9k-htc-firmware` | ClearBSD/ISC; eCos files GPL-2.0 with the eCos exception | open (source in the bundle: `ath9k-htc-firmware`, qca tag 1.4.0 `146bff10`) |
| Bluetooth firmware `rtl_bt/rtl8821c_fw.bin` + `rtl8821c_config.bin` (M20, decision 59: the RTL8821CU dongle's Bluetooth) | linux-firmware tag `20200122` for the firmware (`d42b2164…`, the 2022+ file times out on the 4.4 btrtl) and `20261019` for the config, pinned in `port/packaging/wifi-firmware.txt`, shipped **unmodified** | Realtek redistributable binary licence (LICENCE.rtlwifi_firmware.txt, already shipped) | permitted |
| Bluetooth firmware of the other Realtek chips the 4.4 btrtl knows (M22): `rtl_bt/rtl8723b_fw.bin`, `rtl8723d_fw.bin` + `_config`, `rtl8821a_fw.bin`, `rtl8822b_fw.bin` + `_config`, `rtl8761a_fw.bin` | linux-firmware tag `20200122`, pinned in `port/packaging/wifi-firmware.txt`, shipped **unmodified** | Realtek redistributable binary licence (LICENCE.rtlwifi_firmware.txt) | permitted |
| Bluetooth and USB function userland (M20): BlueZ 5.79 (bluetoothd, bluetoothctl, hciconfig), SBC 2.0, android-tools adbd, linuxconsoletools (jstest, jscal), util-linux rfkill/zramctl | Buildroot 2025.02.19 packages `bluez5_utils`, `sbc`, `android-tools`, `linuxconsoletools`, `util-linux` | GPL-2.0+ (BlueZ daemon, linuxconsoletools, util-linux), LGPL-2.1+ (SBC, libbluetooth), Apache-2.0 + BSD (android-tools) | open (legal-info) |
| armhf (32-bit) userland for PortMaster (M20, decision 61): glibc, libstdc++, SDL2 + image/mixer/ttf/gfx/net, PipeWire client, ALSA, OpenAL, codecs and the other libraries in `/usr/lib32` (68) | a second Buildroot 2025.02.19 tree for cortex-a35 AArch32 (`armhf.defconfig`, `build-armhf.sh`, `port/patches/armhf`) | per package (that tree's `legal-info/manifest.csv` in the bundle) | open (legal-info) |
| Mali-G31 arm32 userspace driver (M20) | the same Hardkernel r13p0 archive, arm32 member `c02265ed…`, shipped **unmodified** (since M19 inside `kernel44.sqfs`, for the 4.4 kernel) | Arm proprietary; no terms in the archive | community practice (as the aarch64 one) |
| Python 3.12 (M11, for PortMaster) and libjpeg-turbo (SDL2_image JPEG) | Buildroot 2025.02.19 packages `python3` (pyc only), `jpeg-turbo` | Python-2.0 (PSF); IJG + BSD-3-Clause + zlib | open (legal-info) |
| PortMaster (M11) | **not distributed**: `muos-portmaster` downloads PortsMaster/PortMaster-GUI `2026.11.17-0700` `muos.portmaster.zip` (sha256 `e2d3af3a…`) to the user's card on its first start (or takes the user's own copy from `MUOS/update`); its updates, runtimes and ports come from PortMaster's servers | MIT (PortMaster); its bundled tools carry their own licences in `MUOS/PortMaster/licenses` (gptokeyb/gptokeyb2 GPL-3.0, 7zzs LGPL-2.1, …) | no distribution duty (the user's download) |
| Scrappy (v1.2.1) | **not distributed**: `muos-scrappy` downloads the newest saitamasahil/scrappy release's full `.muxapp` (checked against the SHA256 digest GitHub publishes; `v8.0.7`, sha256 `6174c5ca…`, when the release list does not answer) to the user's card when Applications -> Scrappy is first opened (or takes the user's own full `.muxapp` from `MUOS/ARCHIVE`); it updates itself afterwards. On the card, `muos-scrappy tether` (v1.3.4.3) adds `usb0`/`usb1` to the interface list of its `helpers/wifi.lua`. The port ships only the stub launcher and the installer (this repository, MIT) | MIT (its bundled Skyscraper GPL-3.0, LÖVE zlib, Qt 6 LGPL-3.0 and Ubuntu libraries carry their own licences) | permitted (not distributed by the port) |
| Official PICO-8 (M12) | **not distributed** (Lexaloffle, commercial): the user copies their own Raspberry Pi build to `MUOS/bios/pico8`; `muos-pico8` and the Splore app (MIT) only launch it | Lexaloffle's licence (the user's) | no distribution |
| GNU wget (M12, HTTPS for Splore and ports) | Buildroot `wget` with OpenSSL | GPL-3.0+ | open (legal-info) |
| exfatprogs 1.2.5 and dosfstools 4.2 (M13, the first boot formats the games storage as exFAT or FAT32) | Buildroot packages `exfatprogs`, `dosfstools` (mkfs, fsck, label) | GPL-2.0+; GPL-3.0+ | open (legal-info) |
| Libraries for PortMaster ports (v1.1.2: 53 of 150 ready-to-run ports needed one that was missing) | Buildroot packages `zstd` 1.5.7, `libvorbis` 1.3.7, `openal` 1.22.0, `libmodplug`, `libsndfile` 1.2.2, `sdl2_gfx` 1.0.4, `sdl2_net` 2.2.0, `fontconfig` 2.16.0, `mpg123` 1.32.8, `opusfile` 0.12, `libevdev` 1.13.1, `libzip` 1.10.1, `libxml2` 2.15.4, `speex` 1.2.1, `pulseaudio` 17.0 (client libraries; no daemon started: `pipewire-pulse` serves them) | BSD-3-Clause or GPL-2.0 (zstd); BSD-3-Clause (libvorbis, opusfile, speex); LGPL-2.0+ (openal); public domain (libmodplug); LGPL-2.1+ (libsndfile, mpg123, pulseaudio libs); zlib (SDL2_gfx, SDL2_net); HPND-style (fontconfig); MIT (libevdev, libxml2); BSD-3-Clause (libzip) | open (legal-info) |
| PortMaster launcher, installer, muOS shims (`/usr/libexec/muos-portmaster*`, `muos-session`, `/opt/muos/script/var/func.sh`, `/usr/bin/retroarch` shim, the PortMaster app folder) | this repository | MIT | open |

## Libretro cores

All built by `port/scripts/build-cores.sh` from pinned commits (tarballs in
the bundle), patches in `port/patches/cores`.

| Core | Upstream @ commit | Licence | State |
|---|---|---|---|
| snes9x2005 | libretro/snes9x2005 `a79dfe90` | Snes9x licence (NC) | open |
| gpsp | libretro/gpsp `5819380c` + `port/patches/cores/gpsp` (the JIT cache inside the core) | GPL-2.0 | open |
| picodrive | libretro/picodrive `1890c293` | PicoDrive licence (NC) | open |
| pcsx_rearmed | libretro/pcsx_rearmed `7b0e8f8f` | GPL-2.0 | open |
| stella2014 | libretro/stella2014-libretro `7d1361e4` | GPL-2.0 | open |
| prosystem | libretro/prosystem-libretro `8a880142` | GPL-2.0 | open |
| handy | libretro/libretro-handy `bc55d462` | Zlib | open |
| pce_fast, ngp, wswan | libretro/beetle-* `2de1ce1c`, `a50d5ac2`, `4b012958` | GPL-2.0 | open |
| prboom, ecwolf, nxengine, tyrquake, vitaquake2, atari800, a5200, cap32, supergrafx, pcfx, vb, vice_x64, hatari, puae2021 (M16) | pinned in `build-cores.sh` | GPL-2.0 (nxengine GPL-3.0) | open |
| quasi88 (BSD-3-Clause), potator (Unlicense), gw (Zlib), neocd (LGPL-3.0), np2kai (MIT) (M16) | pinned in `build-cores.sh` (np2kai with `port/patches/cores/np2kai`) | as listed | open |
| tic80 (MIT), ardens (MIT), vircon32 (BSD-3-Clause), chailove (MIT), mgba (MPL-2.0), swanstation (GPL-3.0), gearboy (GPL-3.0) (M16 batch 2) | pinned in `build-cores.sh` | as listed | open |
| Flycast VL (M25, Release 2), Flycast of 2021-10 | flyinghead/flycast `4a913e06` + `port/patches/cores/flycastvl` (MustardOS's patches) | GPL-2.0 | open |
| SuperWhizKid (M25, Release 2), its replacement Gamate BIOS built in (assembled with cc65 2.19, build tool only) | ryanmsartor/superwhizkid `c8181b18` | GPL-2.0-or-later; Terminus font OFL-1.1 | open |
| FreeJ2ME-Plus (J2ME, decision 124): the core and its `freej2me_plus-lr.jar`, built together (Temurin JDK 17 and ant, build tools only) | TASEmulators/freej2me-plus `240ca7fa` + `port/patches/cores/freej2me` (MustardOS's patches, roux, and the port's 006 to 008, GPL-3.0); the Java runtime is not in the image (Extras -> Install Java, MustardOS's files) | GPL-3.0; ObjectWeb ASM inside the jar BSD-3-Clause | open |
| arqGBA v2.7 (P3) | Arqulation/arqGBA `1ff6b70f` with its submodule arqulators | GPL-2.0; parts MPL-2.0 (mGBA) and MIT (SameBoy) | open |
| EasyRPG Player (M25, issue #16), with liblcf, fmt, inih, pixman, ICU, Ogg, Vorbis, Opus, Opusfile, mpg123, SpeexDSP and libxmp linked in | pinned in `build-cores.sh` (`deps`), MustardOS's pins; the archives are in the core's source tar | GPL-3.0; parts MIT, Unicode-3.0, BSD, LGPL-2.1 (mpg123) | open |
| Genesis Plus GX, Snes9x (M16 batch 2) | pinned in `build-cores.sh` | non-commercial (their own licences) | open (NC, see conditions) |
| PrBoom `prboom.wad`, ECWolf `ecwolf.pk3`, Cave Story data (M16) | internal `550cc58f` init/MUOS/bios (hash-checked in `build-image.sh`) | GPL-2.0 (the two engine files); Cave Story: freeware by Studio Pixel, redistributed as by libretro and MustardOS | open (engine files); community practice (Cave Story) |
| bluemsx | libretro/blueMSX-libretro `e3086eb5` | GPL-2.0 | open |
| gearcoleco, gearsystem | drhelius `8e866783`, `4b3b1b26` | GPL-3.0 | open |
| pokemini | libretro/PokeMini `132111b7` | GPL-3.0 | open |
| fbneo | libretro/FBNeo `12ec3ca2` | FBNeo licence (NC) | open |
| mame2003_plus | libretro/mame2003-plus-libretro `dce2e9a2` | MAME licence (NC) | open |
| mupen64plus_next | libretro/mupen64plus-libretro-nx `15bada85` | GPL-2.0 | open |
| dosbox_pure | libretro/dosbox-pure `e39497e7` | GPL-2.0 | open |
| flycast (parallel_dc) | libretro/flycast `328a768a`, libretro/parallel-dc `4c293f30` | GPL-2.0 | open |
| flycast2 (v2.7; since m25j only as the standalone's source) | flyinghead/flycast `5aa091fd` | GPL-2.0 | open |
| ppsspp | hrydgard/ppsspp `fa50bb19` (v1.20.4) | GPL-2.0+ (bundled FFmpeg LGPL) | open |
| melonds | libretro/melonds `4081e835` | GPL-3.0 | open |
| yabasanshiro | libretro/yabause `09ed8e5b` | GPL-2.0 | open |
| gambatte | libretro/gambatte-libretro `77f2567d` | GPL-2.0 | open (moved to `build-cores.sh` 2026-11-25) |
| fceumm | libretro/libretro-fceumm `ac0d00a7` | GPL-2.0 | open (moved to `build-cores.sh` 2026-11-25) |
| picante8 (PICO-8, M12; the default) | MustardOS/picante8 `86236842` | GPL-3.0 | open |
| fake08 (PICO-8, M12) | jtothebell/fake-08 `814991a2` + `port/patches/cores/fake08` (v1.1.1: A is O) | MIT (with z8lua, MIT) | open |
| scummvm (core) | scummvm/scummvm `7d2709da` (v2026.4.0) + libretro deps | GPL-3.0+ | open |

## Standalone emulators

**Upstreams gone (seen 2026-12-26):** djparentx's DavPSP, DavStation and
Davcast repositories answer 404. The pinned commits are kept in
`build/davstation-src`, `build/davcast-src` and
`build/m3c/cores/cache/davpsp-e6e36db7*.diff` (never clean these up) and in
every release's source zips; mirrors: pirrypirrypirry/DavStation and
pirrypirrypirry/Davcast (not compared). devmiyax/yabause is gone too; ours comes
from other repositories.

| Component | Version / pin | Licence | State |
|---|---|---|---|
| Mupen64Plus core, ui-console, audio-sdl, input-sdl, rsp-hle, video-rice; GLideN64 | pins in `build-mupen64plus-sa.sh` | GPL-2.0 | open |
| Mupen64Plus-pirry 1.5.2 (N64 libretro core, decisions 109 and 124) | the author's own binary, **unmodified** (it has his gameplay profile, not published): pirrypirrypirry/Mupen64Plus-pirry-release v1.5.2 (zip sha256 `1ea84585…`, core `d82cb873…`), with its per-game values and shader lists; source pirrypirrypirry/Mupen64Plus-pirry `39c39ab7` ("1.5.2", 2026-12-30, in the source bundle); based on beebono's mupen64plus-pow2, Mupen64Plus, GLideN64 (gonetz) and parallel-n64's Vulkan layer; `fetch-mupen64plus-pirry.sh` | GPL-2.0 (the release's LICENSE and README) | open |
| PPSSPP standalone v2.0.2 (jokubasver's build, decision 103) | hrydgard/ppsspp `facf1f40` + `ppsspp.patch`, `ppsspp-ffmpeg-neon.patch` and the PGO profile of lcdyk0517/3326_cores_builds `17ad2102`, applied unmodified (that repository has no licence file; its patches are derivatives of GPL code, so GPL applies to them) | GPL-2.0+ (bundled FFmpeg LGPL) | open |
| Pocket Native 0.7.5 (3DS, decision 107) | **not distributed**: `muos-3ds` downloads whovian64/pocket-native's handheld release (sha256 `14a610d7…`) to the user's card when the first 3DS game is opened (or takes the user's own zip from `MUOS/update`), unmodified | MIT; its bundled Mesa, LLVM and other parts carry their own licences in its `engine/THIRD_PARTY_LICENSES.txt` | no distribution duty (the user's download) |
| DavPSP v1.0.0 (djparentx's PPSSPP 1.20.4 fork, P3) | djparentx/DavPSP `e6e36db7` (tag v1.0.0), built from the ppsspp tarball + its v1.20.4..v1.0.0 diff (`build-ppsspp-sa.sh build dav`); bundles SoundTouch | GPL-2.0+; SoundTouch LGPL-2.1 (`SOUNDTOUCH-COPYING.TXT` beside the binary) | open |
| Flycast standalone v2.7 (jokubasver's build, decision 103) | flycast2 tarball + the `flycast-v2.7*` patches and PGO profile of lcdyk0517/3326_cores_builds `17ad2102` (as PPSSPP above) + `port/patches/flycast-jk`; static SoundTouch `b281fda4` (LGPL-2.1; relinkable from the source bundle) | GPL-2.0 | open |
| YabaSanshiro standalone | christianhaitian/yabasanshiro-standalone `c7618d2e` + dArkOS patches + `port/patches/yabasanshiro-sa`; Boost 1.83.0 static | GPL-2.0; Boost BSL-1.0 | open |
| YabaSanshiro-pirry 1.6.5 (P3) | pirrypirrypirry/yabasanshiro-pirry `fab667e1` + `port/patches/yabasanshiro-pirry`; Musashi, rcheevos, pugixml, json, stb MIT; nanogui BSD-3; NanoVG, zlib zlib; Eigen MPL-2.0; Entypo font CC BY-SA 4.0 | GPL-2.0-or-later | open |
| DavStation v1.0.0 (DuckStation fork by djparentx, P3) | djparentx/DavStation `269e2b65` (tag v1.0.0) + `port/patches/davstation`; OpenBIOS (PCSX-Redux, pcsx-redux/nugget `7d8f44d6`, MIT, `OPENBIOS-LICENSE` beside the binary) built by `build-openbios.sh`; files "GPL-3.0 OR CC-BY-NC-ND-4.0" are used under GPL-3.0; private libs: SDL 3.2.0 (zlib), SoundTouch (LGPL-2.1, shared), shaderc and SPIRV-Cross (Apache-2.0); static cpuinfo, libwebp, libbacktrace (BSD); others in `resources/thirdparty.html` | GPL-3.0 | open |
| DavCast v1.0.0 (Flycast fork by djparentx, P3) | djparentx/Davcast `4b55f997` (tag v1.0.0) + `port/patches/davcast` (`pgo.tar.gz` is our own profile); static SoundTouch `b281fda4` (LGPL-2.1; relinkable from the source bundle) | GPL-2.0 | open |
| DSperate v4.6.0 (P3) | beebono/DSperate `6e87946d`; its analog controls database (no licence) is blanked in our build; bundles FAAD2 (GPL-2.0-or-later), libslirp (BSD-3-Clause), rcheevos (MIT) and FreeBIOS (`LICENSE.freebios` beside the binary); `port/patches/dsperate/pgo.tar.gz` is our own profile | GPL-3.0 | open |
| ScummVM standalone | v2026.4.0 `7d2709da`; libogg 1.3.5, libvorbis 1.3.7, FLAC 1.4.3 static | GPL-3.0+; BSD-3-Clause | open |
| DraStic r2.5.2.2 (aarch64) | `drastic_v2522` from trngaje/advanced_drastic `d445a563` (md5 `17550db7…`, sha256 `dab3275e…`), with its `system/`, `game_database.xml`, `microphone/` | freeware, closed source (Exophase) | community practice |
| advanced_drastic hook `libadvdrastic.so` (dArkOS build) | trngaje/advanced_drastic `d445a563` `libs/arkos` (sha256 `ffa77841…`), with its `resources/` menu, pen, lang | no licence file, no published source; README: based on steward-fu's drastic-steward hook (steward-fu/nds is LGPL-2.1); trngaje (2026-12-02): free to include, modifications of the image are fine, a licence comes with the source later | permitted |
| `libjson-c.so.5` (in the hook's folder) | trngaje/advanced_drastic `libs/arkos` (sha256 `35c940c7…`) | MIT (json-c) | open |
| DraStic 640x480 layout art | trngaje/drastic_layout `e8dc3eb5` `bg/640x480` (by steward-fu, per trngaje) | no licence; steward-fu's permission (2026-11-27): redistribute and modify, crediting all contributors (河馬, 皓, CrazySiz, 雯瑾文曦, Dana, FlyHoney, 背包胖熊, 小凱, Schmurtz, Totofaki, XK, tGecko, Aemiii91, Steward_Fu) | permitted |
| drastic_layout other resolutions (1024x768, 720x720, 1280x720, 720x480, …; other authors) | — | — | removed (never shipped; `build-drastic.sh` copies only 640x480) |
| Noto Sans KR (in the hook's resources) | — | SIL OFL-1.1 | open |

## Theme and asset credits (CC BY-NC 4.0, MustardOS)

From each theme's `credits.txt`: MustardOS theme by Bitter Bizarro (boot
logo LMarcoMiranda, icon glyphs Line Icons 5, overlay indicators AntiKk,
navigation sounds Aedilic Inc.); C64, Dracula and Orange by antiKk;
GB Dark by inteLLiAim (original: Alukim); mubiOS by RazamaBazakart.
MustardOS name and assets per https://muos.dev/press: "MustardOS" (short
form "muOS"), logos unmodified; the port does not use the MustardOS logos
outside the themes.

## Conditions we follow

- **MustardOS (decision 34, Terms of Use §3, §5):** the full name
  "MustardOS", never "Mustard OS", "MUOS" or "Muos"; the image, README and
  release notes say it is an **unofficial port, not supported by the
  MustardOS team**, support only on the port's GitHub (also in the help
  texts of Information → Device Details, EN and pt-BR); changes are
  identified (patches in
  the repository); exact corresponding source in every release.
- **GPL/LGPL:** the source bundle is attached to every release
  (`make-source-bundle.sh bundle`), and THIRD-PARTY.txt offers it.
- **NC cores:** no sale, no commercial bundling (stated in THIRD-PARTY.txt
  and the README).
- **Community practice:** credits and known terms in THIRD-PARTY.txt; a
  removal request is honoured in the next release, and Plan B
  (`prepare-image.sh`, decision 36) can then supply the component from its
  official source on the user's PC.

## Community-practice reference (checked 2026-11-25)

- **dArkOS** (christianhaitian/rk3326_core_builds, MIT): `builds.sh`
  installs `mali/aarch64/libmali-bifrost-g31-rxp0-gbm.so` (also a
  `g13p0` build) into the image with the libMali/EGL/GLES/gbm links; the
  `mali/` folder has no licence or origin file. `scripts/advanced_drastic.sh`
  clones trngaje/advanced_drastic, takes `drastic_v2522` as `drastic`,
  `libs/arkos/*`, and **all** of trngaje/drastic_layout's `bg/`; no licence
  file is added. dArkOSen (the R36S fork the port references) ships the
  same.
- **ArkOS** (christianhaitian/arkos, MIT, archived 2025-12-30): the same
  build scripts; its wiki does not mention the Mali or DraStic terms.
- **ROCKNIX:** RK3326 builds package libmali bifrost-g31 (MALI_FAMILY)
  next to Panfrost.
- **MustardOS** itself ships a `drastic-trngaje` configuration for its
  H700 devices (internal `device/rg35xx-h/control/drastic-trngaje`).

## Request log

| # | To | Component | Sent | Answer |
|---|---|---|---|---|
| 1 | Hardkernel (odroid@hardkernel.com) | Mali r13p0 userspace | e-mail 2026-11-14, follow-up after 2026-11-22; forum https://forum.odroid.com/viewtopic.php?t=51472 | 2026-11-26 (forum): Hardkernel gets the drivers from the SoC vendor and can't speak to redistribution; ask Rockchip (who rarely answers individuals). No change: the driver stays shipped unmodified as community practice (decision 47) |
| 2 | Exophase | DraStic r2.5.2.2 | e-mail (by 2026-11-25) | none as of 2026-11-25 |
| 3 | trngaje | drastic_layout art | issue trngaje/drastic_layout#3, 2026-11-23 | 2026-11-23: "None of it is my own work"; 640x480 by steward-fu, 1024x768 resized from it, 720x720 duncanyoyo1/Vidnez/anbernic, 1280x720 crossmix, 720x480 tamarindojuice ([comment](https://github.com/trngaje/drastic_layout/issues/3#issuecomment-7116865774)) |
| 3b | trngaje | libadvdrastic.so | issue on trngaje/advanced_drastic (after 2026-11-25) | 2026-12-02: "You are free to include my library in your firmware"; no attribution rule (the hook's licence is hard to separate from DraStic's), no licence until he opens the source; asks for a layout that takes his updates (the port pins his commit and ships the files unmodified) |
| 4 | steward-fu | 640x480 layout art | issue steward-fu/nds#110, 2026-11-23 | 2026-11-27: all the artworks may be redistributed and modified; no licence (contributed by open-source lovers); include all contributors: 河馬, 皓, CrazySiz, 雯瑾文曦, Dana, FlyHoney, 背包胖熊, 小凱, Schmurtz, Totofaki, XK, tGecko, Aemiii91, Steward_Fu |
| 5 | MustardOS team | name, port, bundled themes | 2026-11-22/23 | 2026-11-25: allowed on the conditions of decision 34 |
| 6 | pirrypirrypirry | Mupen64Plus-pirry 1.5.1 source | issue pirrypirrypirry/Mupen64Plus-pirry-release#1, by 2026-12-29 | 2026-12-29: "I will release the source soon, like i do for all my emus, so you can use it. It would be great it you keep the pirry tag." No date; the name already says Pirry in the menu and in the credits, keep it. **2027-01-01: the source of 1.5.2 is public** (pirrypirrypirry/Mupen64Plus-pirry, GPL) |

Earlier request texts: git history of `docs/license-requests.md`
(removed 2026-11-25).
