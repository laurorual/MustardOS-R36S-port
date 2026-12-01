# Upstream feature gap (2026-11-28, final comparison 2026-11-29; archived 2026-12-01, closed by M14–M20)

What upstream MustardOS has that the port's build (v1.1.2) does not.
Sources: the pinned upstream (frontend `5e8635b`, internal `550cc58` of
2026-10-23 = 2606.0 Andromeda, released 2026-10-24), its
`share/info/manifest/core.json`, the v1.1.2 public p2 file list, the
port's frontend patches, muos.dev (release 2606.0 and 2612 pages,
hotkeys, roadmap, Applications tour). The 2026-11-18 "Gap inventory" in
[roadmap-v1.md](roadmap-v1.md) is the older, coarser version of this table.

**Progress (2026-11-29, M14–M18 checkpoint 2):** done to T2 — the
hotkeys, Restore tasks, music/credits/shaders/filters, mucredits,
muxterm + Frotz, blueMSX data; the web services (Dashboard, Local DNS,
ttyd, Syncthing), Remote View, USB storage/audio/Ethernet, the Storage
screen; the default-visible systems' cores, Core Management (upstream's
signed cores on p3), Doom/Wolfenstein/EasyRPG content rules; Wasabi;
Extras (vTree Gold, 2048 Plus, Java, RetroArch data, mReader, XRoar,
Crisp Game Lib, OpenBOR, Pyxel, MIDI soundfonts); RetroArch (app, lr-*
runtime, tasks); the PPSSPP and ScummVM applications. Open: Bluetooth
(needs a USB Bluetooth dongle in the single USB-C port), Direct Link
(needs a second console), Toggle Ethernet task (Ethernet is configured
on plug). Details per item in milestones.md (M14–M17).

## Final comparison (2026-11-29, m17b vs 2606.0)

2606.0 is still upstream's latest stable (2612 Supernova in progress).
Method: the m17b p2 (`/opt/muos` scripts, frontend binaries, share,
device config) against internal/frontend at the pin and upstream's
`core-manifest.json` / tags on GitHub. Still different:

- **Missing, visible:** Bluetooth (bluez, `bt_*.sh`, S75bluetooth,
  rtl_bt firmware, `board/bluetooth=0`; kernel has btusb + btrtl 8821C:
  decision 59); Swapfile/Zramfile rows in Advanced Settings (no
  `swap.sh`: the rows do nothing); Direct Link (hidden); Hebrew and
  Maltese menus (in internal's share/language, not in the language pack
  the port uses); tasks Toggle Ethernet, Bluetooth Report.
- **Missing, behaviour:** `idle.sh` (idle inhibit: with Idle Display/Sleep
  on, a standalone that grabs input can dim/sleep mid-game; both off by
  default; verify); `irq.sh` (IRQ spreading off core 0); `fixdisk.sh`
  (fsck on "Please run fsck"; the port's S89 has its own checks);
  `joycal.sh` (stick calibration from `share/conf/joycal.json`);
  RetroArch Network Wait (`retrowait`); `mulookup` (search by the user's
  custom names, global.txt), `muxmessage` (progress screens of
  `log.sh`/`service.sh`), `muremap` (controller-mapping daemon).
- **32-bit userland:** none in the port (204 armhf-only PortMaster
  ports); upstream's factory reset links `/lib32/ld-linux-armhf.so.3`;
  mugl (the 32-bit GL forwarder) is TrimUI-only.
- **Core Management:** 7 bundled cores (hatari, np2kai, melonds, tic80,
  snes9x2005_plus, yabasanshiro, scummvm) show "update" although
  upstream's build is older (core-upstream-sha256.txt lacks them).
- **Newer than ours:** RetroArch v1.22.2 (ours v1.21.0, as upstream);
  13 small cores have new commits (bluemsx, chailove, fbneo, fceumm,
  gambatte, gearcoleco, gearsystem, hatari, mame2003_plus,
  mupen64plus_next, pce_fast, pcsx_rearmed, tic80); language pack
  2026-11-27 (ours 2026-11-12). Pinned on purpose: flycast2022, the
  PPSSPP core/2021 standalone, yabasanshiro, puae2021, Flycast v2.7.
  Current: PPSSPP 1.20.4, Flycast 2.7, ScummVM 2026.4.0, Pyxel 3.0.5,
  PortMaster 2026.11.17, mupen64plus 2.6.0.
- **Never tested on the port** (unchanged from section 2): Netplay,
  RetroAchievements, cheats, run-ahead, macros/turbo, screensavers,
  launch splashes, passcode, kiosk, theme downloader, Community News,
  Proxy/static IP.
- **n/a or replaced:** HDMI/mudisp, RGB/murgb, rumble, eMMC, lid, D-pad
  swap (upstream only on stick-less boards, `board/stick` 0), Advanced →
  LED (an on/off LED during content; the R35S LED only changes colour), the other devices'
  scripts, bootlogo, muxcharge/mususpend/musplash/muscreen/muswitch and
  the init scripts (port equivalents, section 3), Battery Gauge Repair,
  Enable Wi-Fi (8188eu), Restore RetroArch Overrides (its
  `ra.config.zip` is not in upstream's share either).

**Audit of the "no hardware" records against dArkOSen (2026-12-01):**
two were wrong. The centre LED exists (GPIO 77; M22: low-battery red,
dArkOSen's fix_power_led drives it on every model). Colour temperature
works on the VOP gamma LUT (dArkOSen's night filter and gamma hotkeys):
`muos-colour` + upstream S08sunrise, in v1.2.0 (hardware-findings
"Display"). Confirmed absent: HDMI, RGB lighting, rumble motor (the DTBs
only carry zero rumble-boost values; dArkOSen's sdl_rumble is for external
pads), lid, eMMC; D-pad swap is for stick-less boards. The 8188eu task is
moot (the port's kernel ships 8188eu.ko). dArkOSen extras outside upstream
parity: GPU 600 MHz (dArkOSen itself dropped it in 09-18), screen
recording (ffmpeg from fbdev), spoken battery warnings, LED colour choice.

**v1.1.3 (T3 round 5, 2026-11-30):** Hebrew and Maltese dropped again:
upstream lists them but has no translation (English skeletons; the
language repository has no he/mt file), so choosing one changed nothing.
ADB/MTP needed the OTG port forced into device mode (`muos-usb-role`).

**M20 result (test128-m20b, 2026-11-29):** all of the above is closed
to T2 except what needs a second console (Direct Link session,
Netplay) or an account (RetroAchievements): Bluetooth, swap/zram,
Direct Link row + mulink + ADB/MTP, the two tasks,
idle/irq/joycal/checkmsd, mulookup/muxmessage/muremap, the armhf
userland (`/usr/lib32`, the arm32 libmali), Core Management pin dates,
the 13 cores, RetroArch v1.22.2 and the 2026-11-27 language pack. The
n/a rows stay visible as "Unavailable" (decision 66). Found on the way:
Startup = Last Game / Resume Game did nothing (upstream's frontend.sh →
resume.sh; the port's loop never called one): now script/mux/resume.sh
(port version) with RetroArch Network Wait (retrowait.json START/SELECT
through muos-hotkey). A sweep of every `settings/*` key upstream's
scripts read found five more Advanced rows that did nothing, now done:
Startup Brightness and RetroArch Cache (S99muos-ui, once per boot; the
cache reads RetroArch, muxretro and their libraries), Thermal Zones
(tweak.sh), Maximum GPU (muos-governor: floor at the cap), Random Theme
(muos-frontend on reboot/shutdown). Not taken: fixdisk.sh (the port's
S89 checks the card); Connect on Wake off (settings/network/wake: the
port's sleep unbinds the dongle and the USB watchdog binds it back, so
it always reconnects; changing that needs the sleep/Wi-Fi path reworked
and a T2 without SSH). The rest are hardware rows shown unavailable.
T3: STATUS round 5.

Legend for **Fit**: ok = works on the R35S hardware; low = possible but
little use; n/a = hardware absent. **Size**: S (a session), M (a
milestone item), L (a milestone or more).

## 1. Missing, useful on the R35S

### 1.1 Systems and cores

Upstream's manifest has 113 systems. The port runs 35 of them through
Pickles (27 libretro cores), plus PSP, Ports, and the standalones.
**78 systems have no core in the port.** The ones upstream shows by
default (not behind "Extra Cores"):

| Group | Systems (upstream core) |
|---|---|
| Game engines | Doom (prboom), Wolfenstein 3D (ecwolf), Cave Story (nxengine), Quake (tyrquake), Quake II (vitaquake2 ×4), RPG Maker 2000/2003 (easyrpg), Zelda Classic (zc210/zc250x), ChaiLove |
| Computers | Amiga (PUAE ×3, uae4arm), C64 (VICE x64/x64sc, Frodo), Atari ST (Hatari, hatariB), Atari 800/5200 (atari800, a5200), Amstrad CPC (cap32, crocods), PC-88 (quasi88), PC-98 (np2kai, nekop2) |
| Consoles | PC Engine SuperGrafx (geargrafx, beetle sgx), PC-FX, Neo Geo CD (neocd), Virtual Boy (beetle vb), Watara Supervision (potator), Game & Watch (gw), Java J2ME (freej2me) |
| Fantasy | TIC-80, Arduboy (ardens, arduous), Vircon32 |

Behind "Extra Cores" upstream (44 more): the other Commodores (C128,
PET, Plus/4, VIC-20, CBM-II), ZX Spectrum, ZX81, MSX-adjacent and
French/Russian micros, X68000, Mac (minivmac), Intellivision, Vectrex,
Odyssey², Channel F, CHIP-8, LowRes NX, WASM-4, Uzebox, PuzzleScript,
OpenLara, Super Mario War, Cannonball, 2048, Lutro, Onscripter,
BennuGD, Game Music (gme), Karaoke (pocketcdg), Palm OS (mu), Mega
Duck, VeMUlator, Jaguar, 3DO, CD-i, DICE.

**Alternative cores** for systems the port already runs: upstream lists
up to 19 per system (Arcade 19, SNES 15, GB 9, NES 7, GBA 6, Dreamcast
5); the port has one or two. The ones players ask for: mGBA, Genesis
Plus GX, Snes9x (current), Nestopia/Mesen, SwanStation/Beetle PSX,
ParaLLEl N64, MAME 2010/2015, FB Alpha 2012, DeSmuME 2015, Flycast
Xtreme.

**External launchers** upstream has and the port doesn't: OpenBOR,
XRoar (Dragon/CoCo), Pyxel, Crisp Game Lib, Frotz (text adventures),
mReader (books), mpv/ffplay (media), DraStic legacy. Azahar (3DS) is in
[emulator-survey.md](../emulator-survey.md) (5.10 kernel only).

Fit ok; Size S per core with `build-cores.sh` (build, fps smoke,
coredb default), M for the engine systems that need data (below).

### 1.2 Data upstream puts on the card (`init/MUOS`: 150 MB of BIOS and game data, 16 MB of music)

The port's Install seeds only empty folders. Missing:

- **blueMSX `Machines` and `Databases`**: blueMSX needs them for MSX,
  SVI, ColecoVision and SG-1000 machines. M6 recorded "3 required files
  missing for MSX/Coleco", and MSX is not in STATUS "What works":
  **MSX probably does not start. Verify first (T2).**
- Game data: Cave Story (nxengine, 402 files), `prboom.wad`,
  `ecwolf.pk3`, `freej2me-lr.jar`, DirkSimple data, MAME 2003 data,
  FBNeo data, `capsimg.so` (Amiga IPF), the PPSSPP and ScummVM assets
  (the port carries its own for the standalones), `voice` (270 WAVs).
- Upstream's six background music tracks (16 MB): "Background Music →
  Global" has nothing to play (`fetch-upstream-share.sh` excludes them).
- Discord Rich Presence helper (low).

### 1.3 Hotkeys

Upstream defaults the port's hotkey files lack (`share/hotkey/osf.json`,
`overlay.json`):

| Combo | Action | Port |
|---|---|---|
| L2+R2+START | safe restart | missing |
| L2+R2+SELECT | safe shutdown | missing |
| R2+SELECT+B | force-quit the running process | missing (Fn+Start quits standalones only) |
| L2+R2+Y | toggle the stage overlay | missing (`mux/overlay.sh`) |

Fit ok, Size S. Useful as a hang escape that doesn't need the power
button.

### 1.4 Applications and screens

| Upstream | Port | Fit / Size |
|---|---|---|
| **Mustard Terminal** (`muxterm`, with Frotz) | **listed in Applications, but the binary is not built**: choosing it probably reloads the menu | ok / M (build `terminal/`), or hide it (S) |
| **Supporters and Credits** (`mucredits`) | **listed in Information, binary not built**; the action restarts muxfrontend with "credits" (possible loop, untested) | ok / S (build it) |
| **Wasabi** media player (video, music, playlists, internet radio/TV, 10-band EQ, bookmarks) + "Media Player" system | not built (`frontend/video`) | ok for SD video / M |
| Book Reader (mReader; Chutney on main) | missing | ok / M |
| RetroArch (app and runtime: `lr-*` launchers, its configs, overrides, "Restore RetroArch" tasks, import to Pickles) | missing; Pickles only | ok / L |
| vTree Gold (file manager), 2048 Plus, Songo#5 | missing | ok / S each |
| Core Management (download cores) | hidden (frontend 0008) | ok / M (needs a port core channel) |
| Storage migration, sync, purge (`bind/migrate/sync/purge.sh`), card preparation (`prepare.sh`) | hidden (0008) | ok / M |

### 1.5 Task Toolkit tasks

Upstream tasks the port leaves out: **Restore PortMaster** (the upstream
fix for the known issue "Unable to find a source"; the port tells users
to delete the folder by hand), Restore PPSSPP / DraStic / YabaSanshiro
configuration, Mount / Eject USB External Storage, Toggle Ethernet,
Syncthing scan tasks, Bluetooth Report, Battery Gauge Repair (n/a: the
port patches the gauge), Enable Wi-Fi (8188eu) (n/a: every driver is
in), Refresh Bootlogo (not wanted), Import RetroArch Saves to Pickles
(needs RetroArch). Restore PortMaster and the three Restore configuration
tasks: Fit ok, Size S.

### 1.6 Network and web services

| Upstream | Port | Fit / Size |
|---|---|---|
| Web Dashboard `muweb`: file manager (upload/download/ZIP), Remote View with sound and remote controls, history/collections/save management, catalogue editors, Now Playing | not built, hidden (decision 7) | ok / M (one binary + `script/web/*`) |
| Local DNS names (`mudns`, `<name>.local`) | not built | ok / S |
| ttyd web terminal, Syncthing | hidden (decision 7) | ok / M |
| **Direct Link** (Pickles two-player over USB-C/Ethernet: `mulink`, `usb_gadget.sh`) | menu visible, "untested" in known-issues, but **`mulink` and the gadget script are not shipped**: it can't work | ok (OTG port) / M |
| Wired Ethernet configuration | missing | low / S |
| Bluetooth (bluez, `bt_*.sh`, A2DP audio, controllers) | missing (decisions 14, 38) | dongle only / L |
| USB-C audio auto-switch (`usbaudio.sh`) | missing | low / S |

## 2. In the build, never tested on the port

Compiled into muxfrontend/muxretro (Pickles is built with rcheevos) but
in no T2/T3 so far. A T3 pass would turn them into "What works" or into
bugs:

- Pickles: Network Play, RetroAchievements, cheats, shaders and
  overlays (and whether the port ships any), colour filters, run-ahead,
  timeline saves, macros/turbo, text manuals, Play profiles.
- Screensavers (box art, slideshow, video wallpaper, the rest), launch
  splashes, passcode, kiosk mode, MIDI soundfonts, audio period and
  volume ramping.
- Proxy Settings and static IP (already in known-issues).

## 3. Replaced by the port (no gap)

init (`S99muos.sh` → the port's `init.d`), suspend (`mususpend` →
`muos-suspend`), the charge screen (`muxcharge` → the charging fake
sleep and battery splash), the boot guard (crash-loop brake + boot-slot
fallback), SFTP (Dropbear + jail, as upstream), firmware updates (the
port's own update tasks), volume/brightness, the standalone launchers
(`ext-*` → `muos-<emulator>`).

## 4. Not applicable to the R35S

HDMI, RGB LEDs, rumble, lid sleep, D-pad/stick swap, eMMC, colour
temperature (no colour node; frontend 0009), the other devices' scripts
(G350, Pixel 2, Vita Pro), boot logo management (decision: not wanted).

## 5. Upstream after the pin

Arrives with the rebase in M15 (decision 45):

- **2612 Supernova** (in progress on muos.dev): performance levels
  instead of governors (`mucpu`), animated launch splashes for every
  launch, Blank and user-video screensavers, Pickles/Wasabi hotkeys
  without MENU, WebP/QOI/TGA overlays, ADB and MTP USB functions, upload
  progress in the dashboard, RetroArch save import, Direct Link renamed
  Device Link, **Community News removed**.
- main (2026-11-25, roadmap M15): the Chutney reader, the muaudio
  daemon, JSON theme layouts and main-menu styles, lower idle/sleep
  power.
- muos.dev roadmap: dashboard translations, Bluetooth PIN pairing,
  Game Boy link on one screen.

## 6. Recommendation

Scheduled by decision 54 as P1, milestones M14–M18 in
[roadmap.md](../roadmap.md).

1. **Fix what is visible but broken** (S): Mustard Terminal and Credits
   (build both, or hide them), Direct Link (hide until `mulink` is
   ported), MSX (ship blueMSX Machines/Databases).
2. **Quick wins** (one polish milestone, S each): the safe
   restart/shutdown/force-quit and overlay hotkeys; Restore PortMaster
   and the Restore configuration tasks; the global music tracks.
3. **Systems** (one milestone, like M6): the default-visible systems of
   1.1 with their data (Doom, Wolf3D, Cave Story, Quake, J2ME, RPG
   Maker first), then mGBA, Genesis Plus GX, Snes9x, Nestopia/Mesen as
   selectable alternatives.
4. **Bigger items, the user's call**: Wasabi + Book Reader, the Web
   Dashboard (revisit decision 7), RetroArch, Bluetooth, Direct Link,
   Core Management, storage migration. Several get easier after M15.
