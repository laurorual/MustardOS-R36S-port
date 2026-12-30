# Roadmap: native AArch64 MustardOS for the R35S/R36S

What comes next and why: the open work, in order, then the approach and
the kernel base. The current state and the T3 queue are in
[STATUS.md](STATUS.md), finished work in [milestones.md](milestones.md),
decisions in [decisions.md](decisions.md), the plan up to v1.1.2 in
[archive/roadmap-v1.md](archive/roadmap-v1.md).

## Where we are

**v2.0.0 is ready to publish** (built 2026-12-30, waits for the T3); GitHub's
latest is v1.3.4.3 (2026-12-29). v2.0.0 matches **MustardOS 2612 Supernova**,
the current stable release (what remains:
[upstream-gap.md](upstream-gap.md)), on the 5.10 kernel with Vulkan (4.4
one menu option away), with jokubasver's Flycast and PPSSPP, DavStation and
pirry's YabaSanshiro as the defaults for Dreamcast, PSP, PS1 and Saturn. Models
and adapters: [supported-devices.md](supported-devices.md).

| Order | Work | State |
|---|---|---|
| 1 | N64 on Mupen64Plus-pirry in Pickles (P3, decision 109) | done: v1.3.4.1 |
| 2 | 3DS through Pocket Native (P3) | plays from `ROMS/3DS`; a few checks left |
| 3 | Faster boot (Other tracks) | userspace: menu 6 s sooner in m21w; loader and kernel to do |
| – | M21 leftovers (P2) | STATUS "Current phase"; fitted in along the way |
| – | Test for issue #17: a newer DDR blob (decision 115) | done 2026-12-29: the board has 768 MB, no change |
| – | 2612 Supernova (M25, decisions 118-121) | done to T2: v2.0.0, waits for T3 and publishing |
| next | What to port next (P3) | the user's decision (STATUS "Decisions for the user") |

## Rules of the plan (decision 54)

- **Priorities:** P1 upstream parity, P2 the GPU/kernel base, P3 standalone
  emulators upstream doesn't have.
- **Interrupt rule:** when MustardOS publishes a new stable release, porting
  it becomes the next milestone (frontend and internal re-pinned, the port's
  patches rebased, its new features as P1 items); then the plan resumes. Upstream's main branch between releases
  is not a target. Releases are in the repository `MustardOS/release`
  (`internal` and `frontend` may still show an older one as the latest); 2612's
  patches come as `.muxupd` files there. What is new since the pin:
  upstream-gap.
- **p2 budget:** the root partition is 1 GiB and updates can't resize it;
  the cores and standalone emulators are packed (decision 86), ~336 MB free
  at m19d. System pieces and small assets go to p2; large optional content
  (cores, game data, soundfonts, big applications) goes to p3 through Task
  Toolkit → Extras (decisions 55–56; Core Management went with 2612,
  decision 119).

## P1 — upstream parity

Done (M14–M18, M20). New upstream features come with the next stable
release (interrupt rule).

## P2 — GPU and kernel base

Done: DavOS-5.10 with Vulkan is the default kernel since v1.3.0 (M19,
decisions 77 and 79); 4.4 stays switchable without new work (decision 81).
libmali g29p1 stays the GPU driver: Panfrost was measured and brought no
gain (M24, decision 84). A second round (Mesa 25.x, or a 6.x mainline
kernel) only if another RK3326 system shows better numbers.

**M21, the 5.10 requalification**, is released (v1.3.1); its few open items
are in STATUS.

## P3 — standalone emulators beyond upstream

Performance first (AGENTS.md "Heavy Systems"), and the fastest emulator is
the default (decision 100). Done in v1.3.2 and v1.3.3: DavPSP,
YabaSanshiro-pirry, DavStation, DavCast, and DSperate and arqGBA as options.
Other survey items (Naomi/Atomiswave, Amiberry, Hatari, VICE, ...) are not
scheduled; arqPSX is dropped (decision 101). Benches and candidates:
[emulator-survey.md](emulator-survey.md). Recommended next
(2026-12-26, for the user to decide): PS2 as an optional download, Naomi and
Atomiswave on the new Flycast.

jokubasver's PPSSPP 2.0.2 and Flycast v2.7 are the PSP and Dreamcast
defaults since m21w (decision 103).

### 1. 3DS through Pocket Native

(User request 2026-12-23, decision 97;
https://github.com/whovian64/pocket-native, MIT, Rust): Nintendo 3DS games
recompiled to ARM64, not an emulator we would build. The image ships neither
Pocket Native, nor games, nor built titles.

Since decision 107 the games go in `ROMS/3DS` and everything else is out of
sight (`muos-3ds`; procedures "3DS games"). T2 2026-12-26 from the menu, Super
Mario 3D Land: about 45 s from A on the game to its title screen the first time
(35 MB download, build and copy included), then ~2 s to the start; no second
copy of the game file.

T2 2026-12-26, v0.7.5, Super Mario 3D Land (the R35S, 5.10), with its folder
in `ROMS/Ports/Pocket Native`: the first start builds 1025 shaders (~3 min). World 1-1, running and jumping: 100 % of
full speed, 23-24 pictures/s, also with the CPU cut to ~1036 MHz by heat;
OpenGL ES driver; ~254 MB of memory. Its Fn menu, our volume bar and Fn+Start
work (quit in ~0.5 s, back to the menu).
- Ours, fixed: its built shaders were lost at every restart (`/root` is in
  RAM; ports now get `XDG_CACHE_HOME` on p3: 143 → 12 s to the game after a
  reboot); the GPU and DDR governors stayed at `performance` after Fn+Start,
  and it raised the CPU cap (`muos-governor`, `guard`). Sleep and wake in the
  game: OK, with sound.
- Theirs, to report (text ready for the user in the local issues file): A
  and B are swapped, because `muos_button()` takes key 304 as A on every
  "muOS-Keys" pad; ours sends 305 for A. `muos-3ds` sets its `[mapping]` so
  that games are right; its own menu still confirms with the physical B.
- Theirs: a folder called `pocket-native` is taken for its layout before
  0.7.0, and the games built in it are deleted at the start; ours is called
  `3ds`.
- Still to check: a game that needs `aes_keys.txt`, a `.cia`, a game with an
  update, a game on card 2, its Vulkan driver, the no-Fn models (L3 + R2,
  L3 + Start). A card without links (exFAT, FAT32) passed on a FAT32 image.

## Other tracks (unscheduled)

- **Faster boot** (user, 2026-12-22). The menu appeared ~23 s after
  power-on (m21j); with m21w ~17 s: loader ~6 s, then the first paint
  11.0 s after the kernel's start (before: 17.6 s; procedures "Boot and
  runtime");
  PaperPlaneOS reaches its menu in ~1.7 s on an R36S V30 (0.8 s loader,
  0.9 s Linux to first frame), with a minimal frontend and no udev. A
  muOS-frontend port won't reach that; the aim is to cut what runs
  before the first frame.
  1. Done 2026-12-26 (userspace, no boot file touched): audio starts beside
     the other services, the menu's files and the GPU driver are read into
     the page cache meanwhile, S99's core-assignment check works by content
     (it re-ran on every boot), `muos-cores` 0.97 → 0.11 s. Still to split:
     the loader's 6 s (boot ROM/DDR init vs U-Boot's logo and SHA256
     checks), now the largest single block; then audio (3.5 s: 1 s of zero
     PCM, WirePlumber's sink), which the menu waits for, and S90 (1.5 s).
  2. Userspace, what is left (T2, no bootloader write): Bluetooth and the
     other non-UI services after the menu's first frame;
     skip p3's fsck when it was unmounted cleanly (keep it after a
     power loss; exFAT/FAT dirty bit); avoid a full udev coldplug before
     the UI; trim what S91 rebuilds on every boot.
  3. Kernel: LZ4 image; `quiet loglevel=3`; what the first frame needs
     built in, the rest as modules loaded after it; an SD tuning cache
     (the kernel stores the card's tuning phase on p1, the next boot
     tries it first; PaperPlane's kernel patch 1010, GPL-2.0).
  4. U-Boot (bootloader write: the user present): silent console, no
     logo delay, kernel data CRC off; the per-file SHA256 checks cost
     time but protect the boot records, keep them unless measured large.
     PaperPlane's mainline U-Boot patches (caches on before relocation,
     no DT scan before relocation, word-sized LZ4/memmove) only apply
     to a mainline U-Boot (Kernel base).
  Every item must hold for all models and the clones.
- **OTG VBUS source and Direct Link by cable** (waits for the user's
  meter; user present: PMIC write). With a meter on the OTG port, the
  agent switches the RK817 BOOST off for a few seconds (0xB4 = 0x20,
  auto-restored), in host mode and in device mode (USB Function). 5 V
  stays → a board supply software can't switch: console-to-console only
  with a VBUS-cut cable. ~4 V or 0 → BOOST feeds the port: find its
  other loads (speaker amp?), then `muos-usb-role` switches BOOST off in
  device mode and Direct Link between two consoles gets a T3. Must hold
  for every model (R36S-V22's `vcc_host` on GPIO0_B7 is a real switch).
  Details: hardware-findings "VBUS in the DTBs".
- **Game Link / Netplay** between two consoles over Wi-Fi.
- **Overclock beyond stock** (CPU above 1512 MHz, GPU above 520 MHz) as a
  labelled option.
- **Later model waves:** R50S (other input names), the Y3506 boards, the
  720/1024 panels (a frontend resolution port).
- **Installer app for PC and Android** (decision 105; v0.1.0 published
  2026-12-26, state: STATUS): own repository
  (`../MustardOS-R36S-installer`), as `muos-update` reads this one's
  `releases/latest`. Android writes through USB card readers only (a phone's
  own slot needs root). Next: the model found from the original card's DTB, a
  signed Windows build, macOS. macOS needs a Mac to test on, a paid Apple
  Developer account (or "Open Anyway" in Privacy & Security), and a disk
  backend with a root helper: root alone is refused on `/dev/rdiskN` until the
  app itself opened it and the user allowed Removable Volumes
  (developer.apple.com/forums/thread/802650).
- **Automated builds** and update packages.

## Approach

- **What we keep from muOS:** the frontend, muinput, and the
  config/service contracts.
- **Device profile:** the port's own `rk-r35s-p0` with small patches
  under `port/`; other muOS device profiles are references only.
- **Reference repos:** dArkOSen to learn how the hardware already works;
  arkos4clone (MIT) for the clones (decision 73); ROCKNIX to compare DTS,
  drivers and panels.
- **Input:** the portable evdev backend, not userspace GPIO/ADC.
- **Model fixes generalize:** a fix found on one unit must hold for
  every model, from the booted DTB or at runtime, checked against all
  model DTBs.
- **Image format:** ext4 root plus FAT boot, built with Buildroot
  2025.02.

## Kernel base

| Option | For | Against |
|---|---|---|
| **DavOS-5.10** (github.com/djparentx/dArkOSen-BSP-kernel; **the base, decision 77**) | Newer drivers, kbase g29p1, Vulkan; what the Dav emulators and the arkos4clone builds are made for | Still a Mali blob (with an Arm EULA that allows redistribution) and the vendor boot chain; the port's fixes carried as `port/patches/kernel-5.10` |
| **rk351 4.4.189 BSP** (switchable, no new work, to be dropped: decision 81) | Everything was qualified on it | Mali r13p0 blob with unclear terms, OpenGL ES only in the port; no uclamp; DDR devfreq not synced to the VOP |
| **Mainline** (ROCKNIX 6.x, PaperPlaneOS 7.2) | Panfrost + Mesa removes the Mali blob; open TF-A for PX30; rtw88 in-tree; maintained R36S panel mode | Full re-qualification (rk817 audio/charger, joypad, sleep, panel, battery); the DDR init blob stays; months of work |

**PaperPlaneOS** (github.com/PaperPlaneOS/paperplane, seen 2026-12-22):
Linux 7.2, mainline U-Boot 2026.01 with rkbin BL31 and the closed DDR
init/miniloader, Mesa 26.2 Panfrost (GLES 3.1, KMS/GBM), A/B system slots.
Useful patches: the generic DSI panel, the odroidgo3 joypad, the rk817
charger, PX30 DMC devfreq, NPLL 1040 MHz for a 520 MHz GPU, a dw_mmc SD
tuning cache, rtl8xxxu fixes for 8188F/EU. Its kernel and U-Boot patches are
GPL-2.0 (reusable with attribution in LICENSING.md), the rest GPL-3.0. It
supports only Panel 4 boards (V12 Panel 4, V21, V22, R36H) and the V30,
**not Panel 0 or the clones** (its README warns a clone can be damaged):
never boot it on the bench R35S or a clone. It publishes no frame rates, so
it doesn't reopen the GPU driver question by itself.

## Released so far

| Milestone | Release | Content |
|---|---|---|
| M1–M13 | v1.0.0–v1.1.2 | [archive/roadmap-v1.md](archive/roadmap-v1.md) |
| M14–M18, M20 | v1.1.3 | upstream parity: hotkeys, web services, storage, Core Management, RetroArch, Bluetooth, armhf userland, Direct Link, USB Function |
| M22 | v1.2.0 | the 13 rg351v clone models, undervolt, colour temperature, the centre LED |
| – | v1.2.1 | Scrappy, threaded core run, audio fixes |
| M19, M24 | v1.3.0 | DavOS-5.10 with Vulkan; Panfrost measured, not adopted |
| M21 | v1.3.1, v1.3.1.1 | Fn stand-in, wired network, phone tethering, Wi-Fi power save and driver fixes |
| P3 | v1.3.2, v1.3.2.1 | DavPSP and pirry as defaults, new emulator options; updates that lose no card space |
| P3 | v1.3.3 | DavCast and DavStation 1.0.0 as defaults |
| P3 | v1.3.4 | jokubasver's PPSSPP and Flycast as defaults, 3DS games from `ROMS/3DS`, menu 6 s sooner |
| P3 | v1.3.4.1 | Mupen64Plus-pirry as the N64 default, the left stick as the D-pad |
| – | v1.3.4.2 | hotfix: clone volume keys and sticks on 5.10, memory compaction, Wi-Fi signal, card folders |
| – | v1.3.4.3 | hotfix: battery screen when the charger starts the console, SDL3 ports, save files hidden, battery capacity, ports' clean end, Scrappy over USB tethering |
| M25 | v2.0.0 (waits for T3) | MustardOS 2612 Supernova: menu styles, Chutney, performance levels, the dashboard's file manager |
