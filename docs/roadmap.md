# Roadmap: native AArch64 MustardOS for the R35S/R36S

What comes next and why: the open work, in order, then the approach and
the kernel base. The current state and the T3 queue are in
[STATUS.md](STATUS.md), finished work in [milestones.md](milestones.md),
decisions in [decisions.md](decisions.md), the plan up to v1.1.2 in
[archive/roadmap-v1.md](archive/roadmap-v1.md).

## Where we are

**v1.3.3 published 2026-12-25** (GitHub's latest). It matches **MustardOS
2606.0 Andromeda**, the current stable release (what remains:
[upstream-gap.md](upstream-gap.md)), on the 5.10 kernel with Vulkan (4.4
one menu option away), with DavCast, DavStation, DavPSP and pirry's
YabaSanshiro as the defaults for Dreamcast, PS1, PSP and Saturn. Models
and adapters: [supported-devices.md](supported-devices.md).

| Order | Work | State |
|---|---|---|
| 1 | jokubasver's PPSSPP and Flycast against our defaults (P3) | next; needs the R35S on |
| 2 | Pocket Native compatibility (P3) | to do |
| – | M21 leftovers (P2) | STATUS "Current phase"; fitted in along the way |
| – | 2612 Supernova | interrupts the plan when it is released |

## Rules of the plan (decision 54)

- **Priorities:** P1 upstream parity, P2 the GPU/kernel base, P3 standalone
  emulators upstream doesn't have.
- **Interrupt rule:** when MustardOS publishes a new stable release (next:
  2612 Supernova), porting it becomes the next milestone (frontend and
  internal re-pinned, the port's patches rebased, its new features as P1
  items); then the plan resumes. Upstream's main branch between releases
  is not a target. Checked 2026-12-25: 2606.0 is still the latest release.
  What is coming: upstream-gap "Upstream after the pin".
- **p2 budget:** the root partition is 1 GiB and updates can't resize it;
  the cores and standalone emulators are packed (decision 86), ~336 MB free
  at m19d. System pieces and small assets go to p2; large optional content
  (cores, game data, soundfonts, big applications) goes to p3 through Core
  Management and Task Toolkit → Extras (decisions 55–56).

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
[emulator-survey.md](emulator-survey.md).

### 1. jokubasver's PPSSPP and Flycast against DavPSP and DavCast

Decision 102, 2026-12-25; not started, waits for the R35S to be on.
Two builds tuned for the RK3326, merged 2026-12-24, tested by their author
on an R36S clone (5.10, Vulkan):
- Recipes and patches: github.com/lcdyk0517/3326_cores_builds, looked at
  `8dd01806` (no licence file; patches to GPL emulators). Binaries:
  github.com/lcdyk0517/arkos4clone (commit `19e1247d`),
  `rootfs/dArkOS/opt/flycastsa/flycast` (sha256 `4ce14eb5...`) and
  `opt/ppsspp/PPSSPPSDL` (`16e33132...`); settings: `emu-v2.7.cfg`
  (built-in defaults) and `scripts/ppsspp-defaults/ppsspp.ini`.
- PPSSPP 2.0.2: GE lists on their own thread, clang ThinLTO + PGO, 30 fps
  limit per game. His God of War: Chains of Olympus: 72 % without a limit,
  100 % at 30 fps; ours, DavPSP: 88-93 % at 30 fps.
- Flycast v2.7: shorter JIT code, ten SH4 registers kept in ARM registers,
  direct memory access, threaded sound, Vulkan depth and sorting fixes.
  His Crazy Taxi: 139 % without a limit; ours, DavCast: 96 % in the race.
- Scenes and clocks differ and he does not compare with DavOS's builds, so
  none of this proves a gain.

Steps:
1. T2 with his binaries from p3, nothing installed. Flycast looks close to
   a drop-in; PPSSPP also needs SDL3, SDL3_ttf, fontconfig and X11 libraries
   beside it (DavStation ships an SDL3 3.2.0; his is the newer `libSDL3.so.0.4.20`).
   Check the rotation on Panel 0.
2. Same scene, clocks and settings on both sides, the screen looked at:
   `MUOS/t2/gow.ppst` (may not load in 2.0.2: then recreate the scene in
   both) and `davcast/ct-race.state` (same doubt), Power Stone 2, Sonic
   Adventure. Dreamcast without a speed limit on both sides. Also picture,
   sound, temperature. `port/roms/PSP` only has God of War: one or two
   of Midnight Club: LA Remix, Dante's Inferno, Syphon Filter: Logan's
   Shadow would help (asked of the user).
3. A clear win: build from source with the port's additions (buttons, volume
   bar, quick quit, folders, speed log) and make it the default (decision
   100). A partial win: port the useful patches to DavPSP or DavCast.
   Before a default changes: in-game saves carry over, save states checked.

### 2. Pocket Native compatibility

(User request 2026-12-23, decision 97;
https://github.com/whovian64/pocket-native, MIT, Rust; v0.7.2 looked at):
Nintendo 3DS games recompiled to ARM64 ahead of time on the user's PC, not
an emulator we would build. The author's main test handheld is the R36S on
ArkOS; muOS is reported working on H700 devices and the Brick Pro. Its
folder goes to `ROMS/Ports/Pocket Native`, one `.sh` per game. To check on
our port, with a game of the user's own dump:
- the `.sh` files show up and start from Ports (subfolder; exFAT/FAT32/EXT4
  cards; the libraries it expects);
- screen (KMS or framebuffer, OpenGL ES 3.1 on the Mali-G31 blob, then
  Vulkan on 5.10), ALSA sound beside PipeWire, evdev buttons and sticks;
- Fn: a tap opens its menu and Fn+Start quits, against our own Fn hotkeys,
  volume and brightness; the no-Fn models (L3 + R2, L3 + Start);
- sleep/wake, memory use (1 GB, swap/zram), the governor, a clean way back
  to the menu.
Fix what is ours, report what is theirs upstream; then a FAQ entry and a
CHANGELOG line. The image ships neither games nor built titles.

## Other tracks (unscheduled)

- **Faster boot** (user, 2026-12-22: wanted, not a priority now). The
  menu appears ~23 s after power-on (measured 2026-12-22, procedures
  "Boot and runtime": loader ~6.0 s, kernel ~1.7 s, init ~15.7 s with
  S95 4.3 s and S99 5.2 s the largest);
  PaperPlaneOS reaches its menu in ~1.7 s on an R36S V30 (0.8 s loader,
  0.9 s Linux to first frame), with a minimal frontend and no udev. A
  muOS-frontend port won't reach that; the aim is to cut what runs
  before the first frame.
  1. Measure first: done coarsely (above). Still to split: the loader's
     6 s (boot ROM/DDR init vs U-Boot's logo and SHA256 checks), S95
     (audio retries?), S99 (frontend start to first paint). Decide the
     items below by the numbers; the loader is the largest single block.
  2. Userspace (T2, no bootloader write): start network, Bluetooth,
     battery and the other non-UI services after the menu's first frame;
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
- **Installer app for PC and Android** (user, 2026-12-26: assess whether
  it is viable). One app that installs the system on a card and updates
  an existing one, to make both easier and quicker for users. The image or
  update comes either way: downloaded by the app (the latest GitHub
  release) or picked from a file already on the user's device. Not from
  scratch: fork a similar open project and add our changes. The study
  answers, before any code:
  1. Which project to fork, one per platform if none covers both. To look
     at first (licences and state not checked yet): Raspberry Pi Imager,
     balenaEtcher (PC); EtchDroid (Android, USB card readers).
  2. Install: `.img.xz` unpacked while writing, `.sha256` checked, the
     written card read back; the model chosen in the app (as the first-boot
     choice, from `supported-devices.json`).
  3. Update from the card reader: games, saves and settings on p3 stay.
     Either put the `.p2.img.gz` + `.sha256` in `MUOS/update` (the console
     installs it with its trial root and fallback; but p3 is ext4 by
     default, which Windows and Android can't write), or write p2 straight
     from the app (raw, no fallback: only if it can keep one).
  4. Android: card readers over USB OTG without root, and whether the
     phone's own card slot can be used at all.
  5. Safety: never offer an internal disk; signing and distribution
     (Windows, macOS, Play Store or APK), and who maintains it.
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
