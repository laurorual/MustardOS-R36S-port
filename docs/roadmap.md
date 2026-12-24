# Roadmap: native AArch64 MustardOS for the R35S/R36S

The release plan from the current state on (decision 54, 2026-11-28).
The plan up to v1.1.2 is in [archive/roadmap-v1.md](archive/roadmap-v1.md);
the current state is in [STATUS.md](STATUS.md), finished milestones in
[milestones.md](milestones.md).

## Where we are

**v1.3.0 published 2026-12-18** (GitHub's latest): the 5.10 kernel
with Vulkan as the default (4.4 one menu option away). It matches
**MustardOS 2606.0 Andromeda**, the current stable release (pinned in
`upstream-revisions.txt`; what remains: [upstream-gap.md](upstream-gap.md)),
with dArkOSen's 13 rg351v clone models, colour temperature, the centre
LED settings and the PSP fixes. Tested units: an R35S (Panel 0) and one
clone (Variant 1 Panel 3 A, on 4.4 only); 22 other R36S models and 12
clones are experimental. Current: P2 (M21), the 5.10 requalification.

## Priorities (decision 54)

1. **P1 — upstream parity.** Done (M14–M18, M20); new upstream features
   come with the next stable release (interrupt rule).
2. **P2 — the GPU/kernel base.** The dArkOSen 5.10 kernel (DavOS-5.10)
   with Vulkan, beside 4.4 first, then as the main kernel (M19, M21;
   decision 77).
3. **P3 — standalone emulators upstream doesn't have**, for more
   compatible or faster systems ([emulator-survey.md](emulator-survey.md);
   pirry's YabaSanshiro first, decision 53). Decision 82: the current set
   stays; DavOS's coming R36S emulators are ported first when released.

**Interrupt rule:** when MustardOS publishes a new stable release (next:
2612 Supernova), porting it becomes the next milestone (frontend and
internal re-pinned, the port's patches rebased, its new features as P1
items); then the plan resumes. Upstream's main branch between releases
is not a target. Checked 2026-12-18: 2606.0 is still the latest release;
2612 Supernova is "in progress" on mustardos.github.io (internal's
version file already says 2612_SUPERNOVA; frontend ported to SDL3 with
an SDL2 fallback on 2026-12-17, which the port will have to absorb).

**T3 cadence:** as many features as possible per T3 round; a checklist
may cover two milestones when the first has no blocking item (AGENTS.md:
≤ 12 items, grouped by screen).

**p2 budget:** the root partition is 1 GiB and updates can't resize it.
Since m19d the image's cores and standalone emulators are gzip squashfs
packs (`core.sqfs`, `emulator.sqfs`, decision 86): ~336 MB free. System pieces and small assets go to p2; large optional
content (cores, game data, soundfonts, big applications) goes to p3
through Core Management and Task Toolkit → Extras (decisions 55–56).

## Done: P1 and the clone wave

| Milestone | Release | Content |
|---|---|---|
| M14–M17 | v1.1.3 | Upstream hotkeys, Restore tasks, Pickles assets, credits, Mustard Terminal, Local DNS, Web Dashboard, ttyd, Syncthing, USB storage, storage migration, Core Management on p3, the missing systems and alternative cores, Wasabi, mReader, upstream applications and external launchers |
| M18 | v1.1.3 | RetroArch as an application and second runtime |
| M20 | v1.1.3 | Bluetooth (RTL8821CU), armhf userland, Danger settings, swap/zram, Direct Link + USB Function, hardware-less rows shown unavailable |
| M22 | v1.2.0 (2026-12-02) | rg351v clone models (per-model U-Boot DTBs, muinput `rk-r35s-clone`, jack polarity learned per model), undervolt on every model, colour temperature, the centre LED on every model with its settings (kernel patch 0015), PSP fixes (PPSSPP 2021 patches 010, 011) |

Details per item: milestones.md.

## P2 — GPU and kernel base

### M19 — DavOS-5.10 with Vulkan (done, v1.3.0 2026-12-18; decision 77)

The 5.10 kernel runs as a one-shot trial (`muos-boot-slot`, fallback to
4.4) until it is delivered beside 4.4. Bench: the R35S only (decision 78).

Done (2026-11-29, 2026-12-16):
1. DavOS-5.10 `fec2d9b` built from source (`build-kernel-510.sh`,
   `davos.config`) with `port/patches/kernel-5.10`: the 4.4 gauge fixes
   in 5.10's units + its `vol2soc` saturation (0001), dw_mmc sleeping
   waits (0002), btrtl after a warm reboot (0003), the RTC calendar as
   4.4 (0004). The 4.4 charge LED patch (0015) has no 5.10 counterpart
   (no LED worker in its charger).
2. Trial with the port's DTB and p2: display, input, power key, audio
   (`muos-headphone` fix for both kernels), Wi-Fi, Bluetooth, sleep 3/3,
   gauge and RTC consistent across kernel switches.
3. libmali g29p1 (GLES + GBM + Vulkan 1.3, Arm EULA allows
   redistribution), Khronos loader 1.3.262, SDL2 with Vulkan, PPSSPP
   1.20.4 and 1.12.3 Vulkan (`build-ppsspp-sa.sh build vk|2021vk`);
   the volume bar over Vulkan by a Vulkan layer in `muos-levelbar.so`
   (`VK_LAYER_MUOS_levelbar`); the 5.10 gauge's relax calibration
   gated as 4.4 (0005).
4. Measurements (emulator-survey "Kernel 5.10"): GLES equal on both
   kernels; PSP God of War title Vulkan ~100 % vs GLES ~80 %, in a heavy
   fight CPU-bound (Vulkan +10–15 %); idle +8 %.

Left:
5. Delivery (decision 79), done to T2 2026-12-17 (image m19a, written to
   the bench p2): main = 5.10, previous = 4.4 on p1;
   `kernel-variants.txt` (default=k510, k44) in the boot files. p2 holds
   the 5.10 stack (modules incl. the out-of-tree USB Wi-Fi 8821cu, 88x2bu,
   8812au, rtl8188fu; libmali g29p1 aarch64 + arm32 GLES with the EULA;
   Buildroot's Vulkan loader; SDL2 with Vulkan; the PPSSPP Vulkan builds;
   the level bar as an implicit Vulkan layer); the 4.4 stack (its modules,
   both r13p0) is `/usr/share/muos-r35s/kernel44.sqfs` (gzip, 42 MB) that
   `S05muos-kernel-stack` mounts when 4.4 boots. p2 free: 28 MB in m19c,
   ~336 MB from m19d (the cores and emulators packed, decision 86).
   `muos-ppsspp` picks Vulkan on 5.10, OpenGL on 4.4. Task Toolkit ->
   Switch Kernel (`muos-kernel`) arms the other kernel as a trial;
   `muos-boot-sync` keeps a chosen 4.4 across updates and moves a pre-M19
   4.4 main to 5.10 through the usual kernel-update trial. Model DTBs:
   every driver the 36 models use exists on 5.10 except `rockchip,key`
   (13 clone models' ADC volume keys: a `/muos-adc-keys` node for 5.10's
   adc-keys, untested on hardware) and the VPU (unused). T2: trial root on
   4.4 and 5.10 (menu, 32-bit GLES, PSP 12.3 GLES on 4.4 / 13.8 Vulkan on
   5.10, the bar over Vulkan, Flycast, N64, sleep 2/2), write-p2, the
   update path's arming and promotion, Switch Kernel both ways.
6. 5.10-only items: the idle +33 mA (traced 2026-12-17: schedutil
   keeps the idle menu at 1200+ MHz ~40 % of the time and its sugov
   kthread spends ~9 % of a CPU on I2C voltage switches; 359 mA vs
   320–334 with interactive/conservative/ondemand at backlight 0; fixed
   by decision 83, m19c: the menu runs interactive), 32-bit GLES ports
   (round 18: the g29p1 arm32 driver aborted on GameMaker ports; m19c
   ships arm32 g24p0 in mali32.sqfs), the charger and gauge over a full
   cycle (done 2026-12-17, round 20: charge 9 → 100 % "Full" in 3 h 57,
   no fix needed; the 3.3 V kernel cut-off fixed for m19e), muhotkey on
   `rk805 pwrkey` (done 2026-12-17: found by name, frontend 0019), the heavy systems on Vulkan (Flycast standalone
   measured 2026-12-17: +3–4 %, CPU-bound, stays GLES; YabaSanshiro,
   N64 and NDS have no Linux Vulkan path: emulator-survey), what DavOS
   adds as it is released.
7. T3 on the R35S under 5.10 (STATUS).

The ROCKNIX/Panfrost mainline measurement is no longer a precondition
(decision 77); the GPU driver evaluation is M24 (decision 80).

### M21 — 5.10 requalification (current)

5.10 is already the default (M19, v1.3.0, delivered through the update
path's kernel trial). M21 closes what that left open: the Wi-Fi stall on
long uploads, the kbase GPU-map warning, the USB Wi-Fi driver matrix and
the 49 model DTBs on 5.10, long sleeps, the field update from v1.2.1,
issues #1–#3. Items and tests: STATUS.

### M24 — GPU driver evaluation (decision 80)

After M19/M21: is there a GPU driver that gets more out of the Mali-G31
than libmali g29p1? Candidates: Panfrost + Mesa (the DavOS 5.10 tree has
`drivers/gpu/drm/panfrost`; Bifrost G31 maturity on 5.10 vs a 6.x
mainline such as ROCKNIX's is the first question), Mesa's Vulkan
driver for Bifrost (PanVK) if usable, newer libmali builds. Tests: the
same scenes as M19 (PSP God of War beach fight on 1.12.3/1.20.4, GLES
and Vulkan; Flycast, N64 standalone, the menu, a GLES port), frame rate
and CPU/GPU clocks at fixed governor, power draw, correctness (no
rendering errors in those scenes). Decision by the numbers: switch, keep
the blob, or ship both.

Round 1 (2026-12-17, T2, decision 81: 5.10 only): DavOS-5.10 with
Panfrost in place of kbase (`build-kernel-510.sh` K510_VARIANT=panfrost,
release `-DavOS-pf`; `make-dtb-panfrost.sh`) and Mesa 24.0.9
(`build-mesa-panfrost.sh`; p3 via `t2-panfrost-init.sh`) as a one-shot
trial. Menu, PSP and glmark2 render correctly. At CPU 1296 / GPU 520 MHz:
glmark2 (`t2-glmark2.sh`, off-screen) libmali 471, Panfrost 451 (texture
and fill +30–60 %, vertex-heavy scenes −55–70 %); PSP God of War 1.12.3
GLES 12.5 → 10.2 fps (libmali Vulkan 13.8–14.1). PanVK 24.0 has only a
Wayland surface (no VK_KHR_display): no Vulkan on our KMS-only system.
**Result: libmali g29p1 stays** (decision 84). Round 2 not planned:
Mesa 25.x (PanVK with display WSI, newer Bifrost compiler; needs
LLVM/libclc at build time) or a 6.x mainline kernel (ROCKNIX's) only if
another RK3326 system shows better numbers.

## P3 — standalone emulators beyond upstream

Done: DavPSP (PSP default, 2026-12-22), yabasanshiro-pirry (Saturn
default, decision 53, 2026-12-23), DavStation (PS1 option, 2026-12-23).
DavCast (DC option, 2026-12-23: the public snapshot; its tuned v1.0.0 is
in a private repository, ported when it is published).
Decision 82: no new survey items for now; the emulators DavOS writes for
the R36S are ported first when released, other survey items (DSperate,
Flycast 2021, Naomi/Atomiswave, Amiberry, Hatari, VICE, ...) after that.
Heavy-system rule (AGENTS.md): performance first. Benches and candidates:
[emulator-survey.md](emulator-survey.md).

**To do: Pocket Native compatibility** (user request 2026-12-23,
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

**To do: PokeDaisy as an optional core for Pokémon games** (user request
2026-12-24, https://pokedaisy.com, GPL-3.0; source
https://gitlab.com/pokedaisy/pokedaisy; v1.7.2 packages looked at): the
game plus a companion (party, bag, map, battle tips, HUD, wide map). The
release has aarch64 libretro cores, needing glibc 2.27 at most: GBA (on
armGBA), GB/GBC (on mGBA), DS (on DSperate), and a generic PortMaster port
that also knows the muOS ROMS folders. Plan:
- the libretro cores first, built from source (as arqGBA), entered as an
  option in Content Core for GB, GBC, GBA and NDS, never a default;
- check: the companion's buttons (X, L3) against ours and the models
  without L3; menu use at 640x480; which languages; no network access
  without asking; saves shared with gpSP/mGBA and DraStic/DSperate;
- bench on the same scenes against gpSP, arqGBA and DraStic (the DS core
  through RetroArch is the doubtful one on the RK3326);
- size: about 50 MB of cores unpacked, so check p2's free space first;
- the PortMaster port needs nothing from us: test that it starts, FAQ line.

## Other tracks (unscheduled)

- Fixes found in M22: the root staying rw (fixed in M21: the Bluetooth
  store); menu stalls during an SFTP copy (M21: measured on ext4, under
  1 s; exFAT open); the first boot's clock (fixed in M21: frontend
  0020).
- Game Link / Netplay between two consoles over Wi-Fi.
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
- Overclock beyond stock (CPU above 1512 MHz, GPU above 520 MHz) as a
  labelled option.
- Later model waves: R50S (other input names), the Y3506 boards, the
  720/1024 panels (a frontend resolution port).
- Automated builds and update packages.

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
- **Build hygiene:** builds only in `build/`, never in `refs/`, in
  rootless pinned containers.
- **Licences:** [LICENSING.md](LICENSING.md) is the single source;
  `port/packaging/pending-licenses.json` is its machine-readable mirror.

## Kernel base

| Option | For | Against |
|---|---|---|
| **rk351 4.4.189 BSP (current)** | Everything qualified (sleep, audio, battery, Wi-Fi, panel, the clones); reproducible build | Mali r13p0 blob with unclear terms; vendor boot payloads; no uclamp; DWC2 unbound around suspend; DDR devfreq not synced to the VOP |
| **dArkOSen 5.10** (github.com/djparentx/dArkOSen-BSP-kernel, `DavOS-5.10`; **chosen, decision 77**) | Newer drivers, kbase g29p1, Vulkan (PSP full speed on the R35S), Dolphin/Azahar, DavOS's coming features; arkos4clone ships it beside 4.4 | Still a Mali blob (g29p1, but with an Arm EULA that allows redistribution) and the vendor boot chain; +8 % idle draw so far; the port's fixes carried as `port/patches/kernel-5.10` |
| **ROCKNIX mainline (6.x)** | Panfrost + Mesa removes the Mali licence blocker; open TF-A for PX30; rtw88 in-tree; maintained R36S panel mode | Full re-qualification (rk817 audio/charger, joypad, sleep, panel, battery); DDR init blob stays; months of work |

5.10 is the P2 base (decision 77); the Mali licence question still
counts for Panfrost later.

**PaperPlaneOS** (github.com/PaperPlaneOS/paperplane, seen 2026-12-22)
is a second mainline reference for the RK3326: Linux 7.2, mainline
U-Boot 2026.01 with rkbin BL31 and the closed DDR init/miniloader, Mesa
26.2 Panfrost (GLES 3.1, KMS/GBM), A/B system slots with a fallback
kernel. Kernel patches cover the generic DSI panel, the odroidgo3
joypad on 7.2, the rk817 charger, PX30 DMC devfreq, NPLL 1040 MHz for a
520 MHz GPU, a dw_mmc SD tuning cache and rtl8xxxu fixes for 8188F/EU.
It supports only Panel 4 boards (V12 Panel 4, V21, V22, R36H) and the
V30, **not Panel 0 or the clones** (its README warns a clone can be
damaged): never boot it on the bench R35S or the clone. Licences: the
kernel and U-Boot patches are GPL-2.0 (reusable with attribution in
LICENSING.md), the rest is GPL-3.0. It publishes no per-system frame
rates, so it doesn't reopen M24's round 2 by itself; a 6.x/7.x
evaluation would compare it with ROCKNIX.
