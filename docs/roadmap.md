# Roadmap: native AArch64 MustardOS for the R35S/R36S

The release plan from the current state on. Rewritten 2026-11-28 for
decision 54 (three priorities); the plan up to v1.1.2 (v1.0 release
plan, gap inventory of 2026-11-18, v1.x tracks) is in
[archive/roadmap-v1.md](archive/roadmap-v1.md). The current state is in
[STATUS.md](STATUS.md), finished milestones in
[milestones.md](milestones.md).

## Where we are

M1–M13 done; v1.1.2 (2026-11-28) is a flashable image that boots
straight to the MustardOS menu on Panel 0 and 21 other R36S models, with
display, controls, audio, Wi-Fi + SSH/SFTP, battery, sleep, First Boot
with an exFAT/FAT32/EXT4 games card, 35 systems through Pickles, the
standalone N64, PSP, NDS, DC, Saturn and ScummVM, PortMaster and PICO-8,
and online updates (Task Toolkit). Everything under "What works" in
STATUS is T3-confirmed.

Upstream reference: **MustardOS 2606.0 Andromeda** (the current stable
release; the pin in `upstream-revisions.txt`). What it has and the port
lacks: [upstream-gap.md](upstream-gap.md).

## Priorities (decision 54, 2026-11-28)

1. **P1 — upstream parity.** Every feature of the current stable
   MustardOS that the port lacks, easiest and shortest first, the large
   items last (M14–M18).
2. **P2 — the GPU/kernel base.** Once at parity: measure the dArkOSen
   5.10 kernel and the mainline kernel with Panfrost (ROCKNIX) on the
   bench; whichever brings the larger gain in performance or
   compatibility goes first (M19, M21).
3. **P3 — standalone emulators upstream doesn't have**, for more
   compatible or faster systems (M21+, [emulator-survey.md](emulator-survey.md);
   pirry's YabaSanshiro first, decision 53).

**Interrupt rule:** when MustardOS publishes a new stable release (next:
2612 Supernova), porting it becomes the next milestone (frontend and
internal re-pinned, the port's patches rebased, its new features as P1
items); then the plan resumes where it stopped. Upstream's main branch
between releases is not a target.

**T3 cadence:** the user wants as many features as possible per T3
round, so a T3 checklist may cover two P1 milestones (M14 + M15) when the
first one has no blocking item; the T3 items still follow AGENTS.md
(≤ 12, grouped by screen).

**p2 budget:** the root partition is 1 GiB with ~260 MB free (v1.1.2),
and updates can't resize it. System pieces and the small assets go to
p2; large optional content (most new cores, game data, soundfonts, big
applications) goes to p3 through an installable pack store (M16,
decisions 55-56). Every P1 milestone reports the p2 free space.

## P1 — upstream parity

Sizes: S = up to a session, M = a milestone item, L = most of a
milestone. Item details and upstream paths: [upstream-gap.md](upstream-gap.md).

### M14 — Quick wins and the broken visible entries (v1.1.3)

Small items that fit p2, ordered by effort:

1. Hotkeys from upstream: safe restart (L2+R2+START), safe shutdown
   (L2+R2+SELECT), force quit (R2+SELECT+B), stage-overlay toggle
   (L2+R2+Y); adapted to the port's content launcher (state saved like a
   normal quit where the emulator supports it). S
2. Task Toolkit: Restore PortMaster (the upstream fix for "Unable to find
   a source"), Restore PPSSPP / DraStic / YabaSanshiro / Flycast /
   Mupen64Plus configuration from the port's defaults. S
3. Pickles and menu assets upstream ships on the root: background music
   (six tracks), shaders, colour filters, overlays. S
4. Supporters and Credits (`mucredits`, credits music). S
5. MSX, SVI and ColecoVision data for blueMSX (Machines, Databases). S
6. Mustard Terminal (`muxterm`, built from the pinned frontend) and the
   Frotz launcher for text adventures. M
7. Local DNS names (`mudns`, `<name>.local`). S
8. The compiled-but-untested Pickles features (RetroAchievements,
   cheats, shaders, overlays, colour filters, run-ahead, timeline saves,
   macros/turbo, manuals, Network Play), screensavers, passcode and
   kiosk: T2 sweep, fixes, T3 items. M
9. Direct Link: hidden until M15 ports it (it can't work without
   `mulink`).

### M15 — Network, web and USB (v1.1.4)

1. Web Dashboard (`muweb` + `script/web/*`: file manager, Remote View,
   saves, catalogue editors, Now Playing); decision 7 lifted by
   decision 54. M
2. ttyd web terminal and Syncthing (p2 budget permitting). M
3. USB external storage (mount/eject tasks, `/mnt/usb`), USB-C audio
   auto-switch, wired Ethernet (USB adapters). M
4. Direct Link (`mulink`, the USB gadget on the OTG port, Pickles
   two-player); kernel FunctionFS/configfs check first. M
5. Storage migration, sync and purge between the card in slot 1 and
   slot 2 (`bind/migrate/sync/purge.sh`) and card preparation, safe with
   the port's controller-based card numbering. M

### M16 — Cores, content and Core Management (v1.1.5)

1. The pack store for large content on p3 (decision 55): Core
   Management with upstream's own signed cores (decision 56) installed
   on p3, plus offline install through Archive Manager. M
2. The 26 systems upstream shows by default without a port core (game
   engines first: Doom, Wolfenstein 3D, Cave Story, Quake I/II, RPG Maker,
   J2ME; then Amiga, C64, Atari ST/800/5200, Amstrad, PC-88/98,
   SuperGrafx, PC-FX, Neo Geo CD, Virtual Boy, Supervision, Game & Watch,
   TIC-80, Arduboy, Vircon32, Zelda Classic, ChaiLove) with their data. L
3. Alternative cores for the systems the port runs (mGBA, Genesis Plus
   GX, Snes9x, Nestopia/Mesen, SwanStation/Beetle PSX, ParaLLEl N64,
   MAME 2010/2015, FB Alpha 2012, DeSmuME 2015, Flycast Xtreme, ...). M
4. The 44 "Extra Cores" systems and the MIDI soundfonts. M — done
   (Core Management downloads their cores; soundfonts from Extras).

### M17 — Media and applications (v1.1.6)

1. Wasabi media player (`frontend/video`) and the Media Player system —
   done (a83140b, `build-wasabi.sh`). L
2. Book Reader (mReader). M — done (Extras, upstream's ext-mreader.sh).
3. Upstream applications: vTree Gold, 2048 Plus — done (`muos-extra`:
   Task Toolkit → Extras downloads them from MustardOS/internal at the
   pin, decision 56's model). M
4. Upstream external launchers: OpenBOR, XRoar, Pyxel, Crisp Game Lib,
   DraStic legacy (with gptokeyb). Each needs its own port launcher:
   upstream's ext-openbor.sh removes /userdata (p3 here). M — done
   (`muos-openbor` in a mount namespace, libvpx.so.8; Pyxel via pip on
   p3; DraStic legacy is not in 2606.0's core.json). Also the PPSSPP and
   ScummVM applications.

### M18 — RetroArch and Bluetooth (v1.1.3)

1. RetroArch as an application and as the second runtime (`lr-*`
   launchers, configs, overrides, the Restore tasks, Import RetroArch
   saves to Pickles). Built from source (v1.21.0 + upstream's
   tool/retroarch-patches for RK3326; upstream's retroarch-rk needs
   FFmpeg 7 and libass the port lacks); its data folder through
   muos-extra. L — done to T2.
2. Bluetooth through a USB dongle (bluez, `bt_*.sh`, controllers, A2DP
   audio; the firmware question of decision 38). L — moved to M20.

### M20 — Upstream parity completed (v1.1.3, decisions 57–67)

Every difference of [upstream-gap.md](upstream-gap.md) "Final
comparison": Bluetooth on the RTL8821CU, armhf userland, the Danger
settings, swap/zram, idle/irq, Direct Link + USB function, hardware-less
rows unavailable, core/RetroArch updates without performance cost, Core
Management pin dates. Interrupts M19 (decision 54-style: P1 first).

### M22 — rg351v clone models (decision 69, after v1.1.3, before P2)

dArkOSen's 13 clone models on the rg351v board, v1.2.0. Status
2026-11-30: done to T2 and the user's checks on the user's clone
(Variant 1 Panel 3 A, fresh-flash flow) and the bench; per-model U-Boot
control DTBs swapped by the selectors, muinput `rk-r35s-clone` (volume on
rk29-keypad, stick remap), jack polarity, no `use-ext-amplifier`, LDO1
kept on in the Panel 0 DTB for the clones' first start, the centre LED.
2026-12-01: fixes made general for every model (undervolt on any model
DTB, refresh and battery size from the booted DTB, jack polarity learned
per model), heavy systems at bench speed on the clone, the public
candidate built. Left: its T3 (round 10) and publishing. Then Game Link/Netplay between two
consoles (later).

## P2 — GPU and kernel base

### M19 — Measurement (trial kernels only)

Both candidates boot as trial kernels (`muos-boot-slot`, fallback to the
current kernel), never as main until M21:

1. dArkOSen 5.10 (DavOS-5.10, kbase g29p1, newer Mali userspace, Vulkan)
   built from source with the port's patches (battery 0001–0011, MMC).
2. ROCKNIX mainline 6.x + Panfrost/Mesa (open GPU stack, no Mali blob)
   with the port's userspace.
3. One benchmark set on both and on 4.4: the heavy systems (PSP God of
   War, DC, Saturn Sonic R, N64, NDS), the menu, the 8/16-bit fps,
   power draw, sleep/resume, Wi-Fi, audio, battery; plus what only the
   newer stacks run (Vulkan, Dolphin, Azahar). Measurement plan:
   [emulator-survey.md](emulator-survey.md) "Kernel 5.10".
4. Decision for the user with the numbers.

Progress (2026-11-29): step 1 done for dArkOSen 5.10 (boots with the
port's DTB and p2; menu with libmali g24p0; first numbers in
emulator-survey "Kernel 5.10"). Open: the rk817 gauge/charger with the
port's fixes, muhotkey's power key, the RTC convention, modules and
libmali on p2 (space), the heavier GPU cases (N64 GLideN64, DC in play,
Saturn), power draw; then ROCKNIX mainline + Panfrost.

### M21 — Switch to the winner

Full requalification of the chosen kernel (panel, input, audio, charger
and battery, sleep, Wi-Fi drivers, the 22 models), delivered through the
update path's kernel trial.

## P3 — standalone emulators beyond upstream

### M21 and later

pirry's YabaSanshiro as the Saturn default (decision 53; the former
M14 plan: build in the container with the port's input map, quit and
state patches; `muos-yabasanshiro` picks it; Sonic R T2), then the
survey items the user picks (DSperate, Flycast 2021, Naomi/Atomiswave,
Amiberry, Hatari, VICE, OpenBOR, ...). Heavy-system rule (AGENTS.md):
performance first.

## Other tracks (unscheduled)

- Overclock beyond stock (CPU above 1512 MHz, GPU above 520 MHz) as a
  labelled option.
- Later model waves: R50S (other input names; the rg351v clones: M22),
  the Y3506 boards, the 720/1024 panels (a frontend resolution port).
- Automated builds and update packages.

## Approach

- **What we keep from muOS:** the frontend, muinput, and the config/service
  contracts.
- **Device profile:** our own R35S profile (`rk-r35s-p0`) with small patches
  under `port/`. G350 and Pixel 2 profiles are references only, never
  drop-in implementations.
- **Reference repos:** use dArkOSen to learn how the hardware already works,
  and ROCKNIX to compare DTS, drivers and panels.
- **Input:** use the portable evdev backend, not userspace GPIO/ADC.
- **Kernel base:** the dArkOSen/rk351 4.4 BSP until P2 (M19, M21)
  measures 5.10 and mainline + Panfrost against it.
  - Never copy the BSP DTB into mainline.
  - A ROCKNIX panel overlay is a migration option, not a universal DTB.
- **Image format:** ext4 root plus FAT boot, built with Buildroot
  2025.02.19. The stock Btrfs card is data to preserve, not a conversion
  target.
- **Sysroots:** keep two, one for Debian bench tests and one for the
  standalone firmware. An approval in one does not carry over to the other
  without loader, symbol, kernel and GPU proof.
- **Build hygiene:** builds happen only in `build/`, never in `refs/`. Use a
  rootless, pinned container.
- **Licences:** [LICENSING.md](LICENSING.md) is the single source (M9);
  `port/packaging/pending-licenses.json` is its machine-readable mirror.

## Kernel base, reassessed 2026-11-12

| Option | For | Against |
|---|---|---|
| **rk351 4.4.189 BSP (current)** | Everything qualified (sleep, audio, battery, Wi-Fi, panel); reproducible build | Mali r13p0 blob with unclear terms; vendor boot payloads; ext4 feature limits; no uclamp; DWC2 must be unbound around suspend; DDR devfreq not synced to the VOP (no `vop-bw-dmc-freq`) |
| **dArkOSen 5.10 (announced, not released)** | Newer drivers, uclamp, ext4, likely better USB suspend | Still a Mali blob (newer g-series) and vendor boot chain; no RK3326 5.10 source published yet (christianhaitian/linux has only 4.4 rg351 branches; dArkOS's 5.10.226 is RK3566-only); dArkOSen itself warns it "may break clone devices" |
| **ROCKNIX mainline (6.x)** | Panfrost + Mesa removes the Mali licence blocker; open TF-A for PX30; rtw88 8821cu in-tree; maintained R36S panel mode | Full re-qualification (rk817 audio/charger, joypad, sleep, panel, battery); DDR init blob stays; months of work |

**Decision:** keep 4.4 for v1.0. Don't chase 5.10: it keeps both licence
problems and adds risk, and its source isn't public. Re-check when
dArkOSen publishes the RK3326 5.10 source and DTBs; the trial kernel +
trial root path can test it without a reflash.

**Update 2026-11-28:** the source is public now
(github.com/djparentx/dArkOSen-BSP-kernel, branch `DavOS-5.10`, a fork of
rockchip-linux/kernel; RK3326 work since 2026-10-31: MMC, DSI lane rate
as 4.4, rk817 audio and battery, kbase g29p1, RGA2, overclock,
rtl8733), dArkOSen ended 4.4 updates with 11112026, and arkos4clone
ships 4.4.189 and 5.10.252 side by side (Vulkan, Dolphin and Azahar on
5.10 only). No published 4.4-vs-5.10 numbers. Gains to expect and the
measurement plan: [emulator-survey.md](emulator-survey.md) "Kernel
5.10". Next step: a measurement trial on the bench (trial kernel), not a
switch.

**Update 2026-11-28 (decision 54):** P2 (M19) measures 5.10 *and*
mainline + Panfrost after P1; the one with the larger performance or
compatibility gain wins, the licence question of the Mali blob counting
for Panfrost.
