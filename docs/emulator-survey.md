# Emulator survey (2026-11-28)

Candidates to analyse later (decision 53): other standalone builds for
the systems the port has, other emulators for them, and standalones for
systems it does not have yet. Nothing here is decided; each entry needs a
bench measurement before it replaces anything (AGENTS.md "Heavy
systems": performance first, dArkOSen the first reference). Since
decision 54 the standalones here are P3 (roadmap.md M21+, after P1
parity and the P2 kernel measurement); the "Kernel 5.10" section feeds
P2 (M19). Decision 82 (2026-12-17): nothing new from this list for now;
DavOS's coming R36S emulators are ported first when released.

Sources: arkos4clone's tree and release notes (2026-11-28), the local references (`refs/darkosen` launchers in
`usr/local/bin`; ROCKNIX `packages/virtual/emulators/package.mk` on
`next`, the RK3326 lines), the emulators' own pages, and the R36S
compatibility lists. r/R36S itself could not be read (Reddit refuses the
agent's tools); threads the user finds can be added here.

## Planned

| System | Now | Candidate | Evidence | Notes |
|---|---|---|---|---|
| Saturn | **yabasanshiro-pirry** 1.6.4 (the default since 2026-12-23) | — | built from source with the port's patches (`build-yabasanshiro-pirry.sh`); dArkOSen's YabaSanshiro stays selectable | bench below |

**YabaSanshiro-pirry bench (2026-12-23, R35S, 5.10; the console hot and
charging, 80–84 °C, clock throttled to 1008 MHz and below in both runs):**
Sonic R title screen: pirry **60/60 emulated, 58–60 shown**; dArkOSen's
build 32–39/60 emulated, 16–20 shown, with a black strip at the bottom.
Resort Island race, 5 characters, running: pirry 36–60/60 emulated, 22–36
shown. dArkOSen's build was not taken into the race this time (2026-11-28,
same scene: 22.3 shown against 35.5). Menus 60/60. Auto save state on quit
54–71 ms, load ~80 ms; the picture comes ~4 s after the start.

## DavOS's emulators (2026-12-22)

DavOS (djparentx; the Patreon release of dArkOSen's successor) replaces
dArkOSen's standalones with its own forks. Seen in its public update
`dArkOSen-updates/12202026` (zip index only; its kernel `Image` is the
DavOS-5.10 `fec2d9b` build of 2026-12-05, i.e. the port's pin; the update
also writes a new U-Boot at sector 16384 and drops the uInitrd):

| System | DavOS default | Source | Port state |
|---|---|---|---|
| PSP | **DavPSP** (PPSSPP 1.20.4 fork: GE thread, ARM64 JIT, texture cache, SoundTouch) | public, GPL-2.0+: github.com/djparentx/DavPSP v1.0.0 | built (`build-ppsspp-sa.sh build dav`), launcher `muos-ppsspp --dav`, `ext-davpsp` |
| PS1 | **DavStation** (replaces DuckStation standalone) | public, GPL-3.0: github.com/djparentx/DavStation v1.0.0 | the default since m21r (`build-davstation.sh`, `ext-davstation`; bench below), with OpenBIOS (`build-openbios.sh`); the "GPL-3.0 OR CC-BY-NC-ND" files are used under GPL-3.0 |
| DC, Naomi, Atomiswave | **DavCast** standalone + a davcast libretro core (replace Flycast) | public, GPL-2.0: github.com/djparentx/Davcast v1.0.0 (Flycast v2.7 fork) | the DC default since m21r (`build-davcast.sh`, `ext-davcast`), own PGO profile (theirs is for GCC 14); bench below |
| Saturn | yabasanshiro-pirry (kept) | public | the port's default too (above) |

**DavPSP bench (2026-12-22, R35S, 5.10 Vulkan, CPU 1296 / GPU 520 MHz,
FrameSkip 0, `t2-psp-fps.sh` with KMS flips and the emulator's own speed
counter):** God of War beach fight on the ship, `MUOS/t2/gow.ppst`:
DavPSP **27–28/30 (88–93 %)**, 27.8–28.0 flips/s, 85–86 °C; PPSSPP 1.20.4
15.3 flips/s (~51 %) on the same state. PPSSPP 1.12.3 (the current
default; its own state of the same fight, `gow-2021.ppst`, loaded by
key): 16–23/30 (53–74 %) by its counter (its flip count, 40/s, is not
usable). DavPSP is the fastest PSP emulator the port has measured.

**v1.0.0 bench (2026-12-24, R35S, 5.10 Vulkan, CPU 1296 MHz; scenes looked
at):** emulated speed.

| Scene | v1.0.0 | snapshot (v1.3.2) | libretro default until m21q |
|---|---|---|---|
| Crazy Taxi race (fixed state) | **96 %** (min 89) | 68 % (min 62) | – |
| the same at 1008 MHz | **90 %** (no PGO: 73 %) | 51 % | – |
| Crazy Taxi attract demo | **96 %** (min 91) | 73 % | 74–82 % (Flycast 2022) |
| Sonic Adventure opening film | **91 %** | 62 % | 55–59 % (Flycast 2022) |
| Power Stone 2 attract | **97 %** | – | – |
| Tekken 3 attract fight (stage differs) | **96 %** (min 88) | – | 81 % (pcsx_rearmed) |
| CTR race (fixed state, 1008 MHz) | 99.6 % (2x: 98.7) | 99.4 % | – |

DavCast's own sound tempo agrees with its counter (0.97). VSync off is no
gain (84 against 90 %). DavStation's official "software renderer for
readbacks" costs 5 % in CTR and stays off here (its menu has it, for games
that read back VRAM). In light PS1 scenes (R4 film) DavStation takes twice
the CPU of pcsx_rearmed (66 against 33 % of a core): more battery use.

**DavCast bench of the snapshot (2026-12-23, R35S, 5.10):** the public snapshot built with
djparentx's recipe (`-Ofast`, ALSA from a writer thread with time stretch)
plus our own PGO profile, recorded on the R35S. Crazy Taxi arcade race,
fixed state, accelerating, CPU held at 1008 MHz (`t2-davcast-ab.sh`),
emulated speed: no PGO 52–53 %, **PGO 54.8 %**; PGO on GLES 49.2 %
(Vulkan +11 %); PGO with the SH4 at 150 MHz **59.4 %** (120 MHz the same;
frame skip 2 and no modifier volumes: no gain). The SH4 thread is at 99 %:
the limit is the JIT, not the GPU. At 1296 MHz with the shipped settings
(150 MHz, Vulkan): race 58–71 %, Power Stone 2 intro 88–97 %, Sonic
Adventure intro film ~45 % (without PGO). Crazy Taxi's attract demo: DavCast
~63 % against **~78 % for the libretro Flycast 2022**, which stays the
default. The port's patches (`port/patches/davcast` 0003–0006): speed log; a
stalled PipeWire sink no longer freezes the game; the state is written on
four cores and the quit skips the teardown (3.8 → 2.3 s); **digital L2/R2
work** (upstream maps them as an axis that a button never moves: no
accelerator in Crazy Taxi; the port's Flycast v2.7 had it too, fixed with
the same patch). The quit patch is in Flycast v2.7 as well: it needed over
3 s to write its state, got SIGKILL and left a cut state (3.8 of 10 MB);
now 3.3 s with the fade, the wait is 10 s, the state reloads.

**DavStation bench (2026-12-23, R35S, 5.10, CPU 1296 / GPU 520 MHz):**
CTR arcade race, 8 karts, fixed start state, accelerating, 14 s windows of
the emulator's own speed counter: Vulkan 1x **100 % (minimum 100)**, one
thread at 70 % of a core, GPU 14–20 %, 81 °C; Vulkan 2x (640x480, the
panel's size) 100 %, same CPU, GPU 46–57 %, 84 °C; OpenGL 1x 100 % (78 %
of a core); software 100 % (minimum 97, 106 % of a core). Only the first
sight of a scene stutters (34–88 % in single seconds: Vulkan pipelines
compile once, then come from its cache). pcsx_rearmed misses 7–12 % of the
vsyncs in the same game (round 15). Presents FIFO (g29p1's display WSI has
no mailbox), no tearing. (Snapshot; it needed a real BIOS.) Resume state on quit
(quit 1.9–2.5 s), Fn menu and the volume bar work.

## Other builds or emulators for systems the port has

| System | Now | Candidate | Evidence | Assessment |
|---|---|---|---|---|
| NDS | DraStic (steward-fu's advanced) | **DSperate** (github.com/beebono/DSperate; clean-room DraStic-style JIT + melonDS features, DSi too) | in dArkOSen (`NDS.sh` "dsperate"), arkos4clone, spruceOS; ROCKNIX ships it on aarch64 (DraStic stays its RK3326 default); v3.5.0 notes: NSMB, Spirit Tracks, Phantom Hourglass, Mario Kart DS "well above 30 fps" on an RK3326 (G350) | measured 2026-12-23 (below); GPL-3.0, needs no BIOS files; an option beside DraStic |
| N64 | mupen64plus standalone, Rice | the same mupen64plus with **GLideN64** or Glide64mk2 (dArkOSen `n64.sh` offers all three) | community lists: Rice the fastest on RK3326, GLideN64 more accurate and heavier; per-game (the R36S compatibility sheet has entries where only one plugin works) | offer GLideN64 as a per-game choice for games Rice draws wrongly; not a default change |
| PS1 | pcsx_rearmed (libretro) | **DuckStation standalone** (dArkOSen `standalone-duckstation`, ROCKNIX `duckstation-sa`) | more accurate (fixes games that crash on pcsx_rearmed); heavier; no RK3326 numbers found | optional per game for compatibility; pcsx_rearmed stays the default; DuckStation's licence (CC BY-NC-ND for new versions) to check before shipping |
| DC | Flycast 2022 libretro (+ `muos-flycast` standalone) | flycast2021 libretro (ROCKNIX's RK3326 default), newer Flycast standalone (`flycastsa` in dArkOSen) | ROCKNIX picks flycast2021-lr by default on RK3326 | A/B flycast2021 vs 2022 on the bench games (Power Stone 2 fight state) |
| PSP | PPSSPP 1.12.3 ("2021", frameskip 1) + newer libretro | DavPSP (above) | measured 2026-12-22: DavPSP 88–93 % vs 1.12.3 53–74 % | see "DavOS's emulators" |
| DOS | DOSBox Pure (libretro) | dosbox-staging / DOSBox-X standalone | none for RK3326 | low priority |
| Arcade | FBNeo | MAME 2003-Plus, AdvanceMAME | — | per-game alternative; low priority |

### N64 (checked 2026-12-23)

No N64 emulator written for the RK3326 was found (GitHub, djparentx's and
pirry's accounts, web). Leads:

- dArkOSen's "Mupen64Plus standalone optimized" (djparentx, 2026-11-07,
  `rk3326_core_builds_dArkOSen`) is upstream source with build flags:
  `-Ofast -flto -march=armv8-a+crc -mtune=cortex-a35`. The port builds with
  `-O2 -mcpu=cortex-a35`; A/B below.
  **A/B 2026-12-23** (`build-mupen64plus-sa.sh build fast`: core, RSP and
  Rice with those flags; Rice, CPU capped at 1008 MHz): Donkey Kong 64
  intro 55.0 VI/s against 54.5 and 55.1 with the shipped build, 14.7 ms of
  CPU per VI against 14.8; Mario Kart 64 9.0 against 9.1 ms; Super Mario 64
  within its own spread (8.3-10 ms). No gain: the shipped `-O2
  -mcpu=cortex-a35` stays, without `-Ofast`'s unsafe floating point.
- [joey64-core](https://github.com/JoeysRetroHandhelds/joey64-core): fork of
  mupen64plus-next for Android handhelds, active; its work is mostly
  parallel-RDP on Vulkan (accurate and heavy). Not tried on a G31.
- GoldenEye 007 as a native AArch64 port (alpha, 2026-09): a game port, not
  an emulator; needs dArkOS's Debian Trixie libraries.

### DSperate against DraStic (2026-12-23, decision 95): an option

`t2-nds-ab.sh`, CPU held at 1296 MHz, every step's picture checked, CPU %
of one core. DSperate v4.6.0, the 3D on the CPU:

| Scene | DSperate, no profile | DSperate, 3D on the GPU | DSperate, our PGO profile | DraStic (auto frame skip) |
|---|---|---|---|---|
| Mario Kart DS, first race seconds | 48-58 fps, CPU 207-304 % | 27-56 fps, CPU 156-181 % | 50-60 fps, CPU 203-305 % | 38-40 fps, CPU 110-140 % |
| Zelda Phantom Hourglass opening | 45-56 fps, CPU 200-254 % | 41-52 fps, CPU 141-153 % | see below | 51-60 fps, CPU 92-122 % |

- DraStic draws fewer frames but keeps the game's speed with half the CPU;
  DSperate without frame skip slows the game down when it falls short (the
  Zelda opening reaches its title about 5 s later). DraStic stays the
  default: cooler, and faster in Zelda; DSperate draws Mario Kart smoother.
- The profile is worth about 14 %: Zelda opening at 1008 MHz, alternating
  twice, 40-51 fps with it and 38-41 without, no throttling. (On the
  charger at 1296 MHz the console throttles: compare with the MHz column.)
- The Vulkan 3D renderer (`--gpu3d`) is slower on the G31: off.
- Adaptive frame skip (`frameskip = 2`) stays off: at 1008 MHz the Zelda
  opening ran a little faster but showed 8 fps instead of 41-50 (the game
  draws its two 3D screens in turns); DraStic showed 30-42 there and reached
  the title as early. The pause menu can turn it on.
- Saves are DraStic's own `.dsv` files, checked both ways with Mario Kart
  DS (no footer from DSperate: DraStic reads it and adds one); save states
  are not shared.

### arqGBA against gpSP and mGBA (2026-12-23, decision 95): an option

`t2-core-ab.sh`, all three at 60 fps in every step, pictures checked:

| Scene | arqGBA v2.5 | gpSP | mGBA |
|---|---|---|---|
| Kirby Nightmare in Dream Land, level 1 | CPU 29-36 % | 30-31 % | 85-101 % |
| the same, level map | 31-32 % | 31 % | 93-94 % |
| Metroid Fusion, story text | 31-32 % | 35-36 % | 65-67 % |

It costs what gpSP does, a third to a half of mGBA (governor performance).
gpSP stays the default: also at full speed, and proven on this port.

### arqN64 against Mupen64Plus (2026-12-23, decision 95): not adopted

`t2-core-ab.sh`, every step's picture checked, CPU % of one core. arqN64
v1.9.3 with Turbo, fast shaders, fast framebuffer effects, no edge coverage:

| Scene | arqN64 | mupen64plus-next | standalone, Rice |
|---|---|---|---|
| Mario Kart 64, Luigi Raceway race | 71-86 % speed (42-52 VI/s), CPU 85-93 % | 79 % in the countdown, then 99-100 %; CPU 123-151 % | 28-30 of 30 frames/s, CPU 65-73 % |
| Donkey Kong 64 intro | 41-54 VI/s, CPU 79-93 % | 44-48 VI/s, CPU 112-140 % | 30 of 30 frames/s, CPU 45-92 % |

- Below one full core while behind: probably held by the GPU. Its exact CPU renderer gave 19-35
  VI/s at 160-260 % CPU (screens lost, so only indicative).
- The first time a scene appears its shaders are compiled: up to 10 s
  without a frame in the DK64 intro.
- It asks the frontend for the preferred GL context; muxretro does not
  answer, and the core then opens a context of its own that leaves
  muxretro's picture as noise. `port/patches/cores/arqn64/0001` makes it
  ask for GLES directly. Look again at a much newer release.

### arkos4clone, checked again 2026-12-23

Its recipes are public: github.com/lcdyk0517/3326_cores_builds (one script
per emulator and the RK3326 patches; no licence stated, so a reference
only). New since November, by interest for the port:

- **Arqulation's cores** (github.com/Arqulation, GPL-2.0, by Magnominus;
  first public in Oct/Nov 2026, commits daily; libretro, so menu, states and
  overlay come for free). All need our own bench, no RK3326 numbers exist:
  - **arqN64** v1.9.3: own recompilers for the CPU and the RSP, GL, Vulkan
    and exact CPU renderers, no per-game hacks. Its table (Pi 5, CPU
    renderer, Fast): 164-509 fps; the A35 is several times slower. The most
    interesting: N64 has no other new candidate.
  - **arqGBA** v2.5: recompiler, aimed at the A35/A55. RG353M (A55): 232-549
    fps against mGBA's 148-347. Measured here on 2026-12-23: above.
  - **arqPSX** v1.2.1: Mednafen's hardware model, recompiler, built-in open
    BIOS. Dropped by the user (decision 101): no third PS1 emulator on p2.
  - arqSAT: a Mednafen port, for accuracy; no speed claim for the A35. arqDC
    and arqNDS are work in progress: watch only.
- **DSperate** 4.6.0 (2026-12-13, GPL-3.0): the new release cuts CPU per
  frame; already next in the order below.
- PS2 (ARMSX2 3.0.3), Dolphin, Azahar: still updated there; the assessment
  below stands (light games at best, 1 GB of RAM).
- Its Flycast 2022 patch only touches the build; PPSSPP 2.0.1 is upstream
  with rotation fixes. A MAILBOX present mode for the Vulkan display layer
  (`vulkan-wsi-layer-0002`) is an idea for our FIFO-only one.

## Standalones for systems the port does not have

| System | Candidate | Used by | Assessment |
|---|---|---|---|
| Amiga | **Amiberry** (GPL-3.0, ARM64 JIT) | ROCKNIX (`amiberry`, RK3326 included), also uae4arm/puae libretro | good fit: light, open source; add ROMS/AMIGA with Kickstart in MUOS/bios |
| Atari ST | **Hatari** standalone | ROCKNIX (`hatarisa`) | light; open source |
| C64 / VIC-20 | **VICE** standalone | ROCKNIX (`vice-sa`); vice libretro | light; open source |
| Naomi / Atomiswave | Flycast (the one the port has) | dArkOSen (`naomi.sh`, `atomiswave.sh`), ROCKNIX | cheap: folders and BIOS for the emulator the port already ships |
| Laserdisc (Dragon's Lair) | **hypseus-singe** | dArkOSen (`daphne.sh`), ROCKNIX | niche; open source |
| Beat 'em up engine | **OpenBOR** | ROCKNIX (`openbor`) | popular on handhelds; open source |
| Doom engines | **GZDoom / LZDoom** | dArkOSen (`doom.sh`), ROCKNIX (`gzdoom-sa`) | LZDoom is the lighter one for the A35; PrBoom libretro is the other way |
| Atari Jaguar | **BigPEmu** (closed, free; Linux ARM64 builds) | dArkOSen (`bigpemu.sh`), ROCKNIX (not on RK3326) | Virtual Jaguar is too slow; BigPEmu on the A35 unmeasured; its terms to check |
| Apple II | LinApple / AppleWin (sa2) | dArkOSen (`apple2.sh`) | niche |
| Nintendo DSi | DSperate | dArkOSen, ROCKNIX (`ndsiware`) | comes with the DSperate trial |
| PC (x86 games) | box64 (+ Wine) | ROCKNIX (aarch64) | PortMaster already uses box64 for its ports; a general Wine setup is too heavy for 1 GB |

ROCKNIX enables no PS2, GameCube/Wii, 3DS, Vita or Switch emulator on
RK3326; arkos4clone does (below). Vita3K and Switch stay out of reach
(1 GB RAM).

## PS2, GameCube/Wii, 3DS: arkos4clone 20261126

[arkos4clone](https://github.com/lcdyk0517/arkos4clone) (MIT; ArkOS and
dArkOS for RK3326 clones; release 20261126, 2026-11-26) added a PS2
emulator, standalone Dolphin and a 3DS core. Its launchers
(`rootfs/dArkOS/usr/local/bin/{armsx2,dolphin,azahar}.sh`):

| System | Emulator | Graphics | Kernel in arkos4clone | Notes |
|---|---|---|---|---|
| PS2 | **ARMSX2** `armsx2-sdl` (github.com/ARMSX2/ARMSX2, PCSX2 for ARM64, GPL-3.0), ~50 MB binary + resources | Vulkan (Renderer = 14) through **malisx2** (`VK_ICD_FILENAMES=/opt/malisx2/malisx2.json`), KMSDRM, ALSA | **4.4.189 and 5.10** | BIOS `SCPH*.BIN` in bios; Select+X menu, Select+Start quit; per-card data dir; a single-track .cue is opened as its .bin |
| GameCube / Wii | **Dolphin** `dolphin-emu-nogui -p drm` (GPL-2.0+), its own libstdc++ and glibc 2.42 runtime | Vulkan | **5.10 only** (the launcher refuses on 4.4: "Vulkan is not available on the 4.4 kernel") | ROMs in `gc` / `wii`; Select+Start quit |
| 3DS | **Azahar** libretro core (Citra fork, GPL-3.0) | Vulkan through malisx2 | **5.10 only** | `boot9.bin` in bios; encrypted games need lcdyk0517/3dsdec |

**malisx2** (github.com/bmdhacks/malisx2, MIT; v0.6.1 of 2026-11-23): a
Vulkan 1.3 driver for Mali v7 (G31, G51, G52, G76) and later that talks
to Arm's kbase kernel driver directly, built on Mesa's Vulkan runtime and
Bifrost compiler (Mesa's own licences), `VK_KHR_display` swapchains (no
compositor). Written for ARMSX2: on Linux it implements what ARMSX2
uses, other entry points fail. 0.5.1 fixed the G31; it runs on the old
Rockchip BSP kbase of the 4.4 kernels (the "UK 11.7" interface, the one
the port's kernel has). Another R36S port of ARMSX2 on stock ArkOS
(github.com/b3479761/Porting-ARMSX2-SDL-TO-R36S-ARKOS-FULL-SPEED,
GPL-3.0) uses the same pair; it warns that sleep during a game freezes
the driver. Neither publishes fps; the user reports good speed in
lighter games.

Facts on the port's side:
- glibc 2.41 (as dArkOS4Clone, where `armsx2-sdl` starts natively); the
  prebuilt binaries are Debian trixie builds (GCC 14 libstdc++, as
  pirry's dArkOS build): build from source in the container, as for
  YabaSanshiro.
- The bundled Hardkernel libmali (r13p0, "gbm_with_vulkan_and_cl")
  already exports Vulkan (`vkCreateInstance`, 221 `vk*` symbols); the
  root has no Vulkan loader yet (Buildroot `vulkan-loader`,
  `vulkan-headers` are available). Whether that blob's Vulkan works on
  the 4.4 kbase is untested; arkos4clone enables Vulkan for PPSSPP and
  Flycast only on 5.10, which suggests it does not (or not well).
- RAM: 1 GB with zram; PS2 (32 MB EE + 4 MB VRAM + JIT caches) fits;
  Dolphin and 3DS are tight.

Assessment:
1. **PS2 (ARMSX2 + malisx2): feasible on the current kernel.** Work:
   vulkan-loader in the rootfs, malisx2 built from source (meson, rustc
   >= 1.85, bindgen; a cross build like its ROCKNIX recipe), ARMSX2 SDL
   built from source, a `muos-armsx2` launcher (Fn+Start quit by
   SIGTERM or its hotkey, the level bar if it presents through SDL,
   states on exit), ROMS/PS2 + BIOS check. Expect light games only;
   measure fps and heat (performance governor, maybe the overclock
   option). Sleep must stop the emulator first (the driver freezes).
   Licences: GPL-3.0 + MIT + Mesa (MIT): source in the bundle.
2. **Vulkan for PPSSPP/Flycast/others:** test malisx2 and the libmali
   Vulkan on the 4.4 kbase with vulkaninfo/vkcube first; malisx2 does
   not aim beyond ARMSX2 on Linux.
3. **GameCube/Wii (Dolphin) and 3DS (Azahar): need the 5.10 kernel** in
   arkos4clone. For the port that is a kernel-base change (roadmap
   "Kernel base": a 5.10 BSP kernel or mainline, full re-qualification
   of display, audio, Wi-Fi, sleep, battery) unless they work with
   malisx2 on 4.4, which nobody reports. arkos4clone's dual-kernel boot
   (`switch-kernel`, 4.4.189 and 5.10.252 side by side) is a model: the
   port's boot records already hold two kernels. Later milestone; 1 GB
   limits them to the lightest games anyway.


## Kernel 5.10: performance gains? (2026-11-28)

Candidate: github.com/djparentx/dArkOSen-BSP-kernel (`DavOS-5.10`,
Rockchip BSP 5.10 + RK3326 handheld work by djparentx since 2026-10-31;
dArkOSen's coming 5.10 release; dArkOSen 11112026 was its last 4.4
update). arkos4clone 20261124 ships a 5.10.252 next to 4.4.189.
Nobody has published 4.4-vs-5.10 measurements (dArkOSen has a
BENCHMARKING menu: glmark2 + CPU/RAM, same formula as R36 Tuner Next);
the only 5.10 test report found is one R36MAX.

Where a gain can come from:
- **GPU driver stack (the likely one).** kbase g29p1 needs a matching
  newer Mali userspace (a g-series DDK, ~2021+) instead of the r13p0
  (2018) blob: newer GLES driver and shader compiler, and **Vulkan that
  works** (arkos4clone: Vulkan for PPSSPP, PPSSPP 2021, Flycast, Flycast
  2022, Dolphin, Azahar only on 5.10). Whether Vulkan is faster than
  GLES on a G31 MP2 is per emulator (dArkOS made Vulkan PPSSPP its PSP
  default in 04/2026; Arch R runs PPSSPP 1.20.4 on PanVK with frame skip
  2). This is also what GameCube/Wii and 3DS need.
- **CPU:** none expected from the kernel itself: same Cortex-A35, the
  port already runs its OPPs, the performance governor and the
  overclock rows. Scheduler and cpufreq changes between 4.4 and 5.10
  matter little on four identical cores. zram with lz4/zstd (arkos4clone
  adds algorithms) helps only under memory pressure (Dolphin, 3DS, PS2).
- **Memory/IO:** newer MMC and ext4 code; uclamp (frontend vs game);
  DDR devfreq coupling to the VOP (`vop-bw-dmc-freq`, missing on 4.4)
  could raise DDR under load; RGA2 for scaling. Small or unknown.
- **Not performance:** better USB suspend, newer Wi-Fi drivers
  (rtl8733), the BSP's newer DRM.

**Measured (M19 step 1, 2026-11-29, bench R35S, `build-kernel-510.sh`,
`t2-kernel-inventory.sh`):** DavOS-5.10 at `5f929b8` (5.10.252, its CI
config) boots as a trial kernel with the port's own Panel 0 DTB and the
port's p2: display (DSI 640x480), audio card, gamepad, CPU OPPs to 1512,
GPU/DDR devfreq, Wi-Fi (8821cu from p3) up; SSH 24 s after power-on.
kbase is g29p1: the image's r13p0 libmali fails ("Stride 48 ... not
supported"); Rockchip's `libmali-bifrost-g31-g24p0-gbm.so` (JeffyCN
mirrors, bind-mounted for the trial) runs the menu (first paint 14.8 s
vs 15.6 s). Same session, 4.4 vs 5.10: PSP God of War (PPSSPP 1.12.3,
FrameSkip 1) 15.3 vs 15.3 presented fps (CPU-bound at 1296 MHz); NES +
shader core 6.77 vs 6.10 ms/frame, page flip 7.0 vs 8.1 ms, frame p95
18.0 vs 17.2 ms; DC (Flycast 2022, paused fight state) 60 Hz on both.
No Vulkan in the G31 g24p0 builds. So far no performance case for 5.10
on what the port runs; its value would be newer drivers and what needs
a newer GPU stack.

**Measured with Vulkan (M19, 2026-12-16, R35S, DavOS-5.10 `fec2d9b` +
the port's 5.10 patches, `libmali-bifrost-g31-g29p1` from libmali-next:
GLES, GBM and Vulkan 1.3 in one file).** GLES cores on g29p1 run as on
4.4: NES SMB3 59.99, GBA ROWE 59.99, MD Sonic 2 59.98, SNES DKC 59.95,
PSX CTR 59.62 fps; N64 SM64 (standalone) 61.4 VI/s; DC Power Stone 2
intro 48. PSP God of War title screen, PPSSPP 1.20.4 (`build-ppsspp-sa.sh
build vk`: Vulkan + `VK_KHR_display`, the SDL KMSDRM window), FrameSkip 1,
PPSSPP's own speed counter (`t2-psp-fps.sh`, fbgrab screenshots):

| Kernel, driver, backend | PPSSPP counter | presented/s |
|---|---|---|
| 4.4, r13p0, GLES | 24–28/60 (78–91 %) | 25.6 swaps |
| 5.10, g29p1, GLES | 25–26/60 (81–85 %) | 27–29 swaps |
| 5.10, g29p1, **Vulkan** | **32–35/60 (~100 %)** | 35 flips |

So the kernel and the newer GLES driver change nothing; **Vulkan is the
gain** (full speed where GLES runs at ~80 %; SoC 84–86 °C either way).
In game (T3 round 16: the user's state in a heavy fight, presented
frames/s by KMS page flips; GoW runs at 30): 4.4 GLES 8.9, 5.10 GLES 9.0,
5.10 Vulkan 10.3 on PPSSPP 1.20.4: CPU-bound on both kernels, Vulkan
+10–15 %. PPSSPP 1.12.3 (the default core, ~17 % faster CPU in M8) with
Vulkan (`build-ppsspp-sa.sh build 2021vk`, patch 012: a
`SDL_WINDOW_VULKAN` window as 1.20 makes, else SDL's KMSDRM takes the
display for GBM/EGL and the display surface fails) on its own state
(beach fight, charging, 85 °C): Vulkan 13.4–13.6 (CPU mean 1150 MHz) vs
GLES 11.8 (890 MHz) = +14 %. States of the two versions are not
compatible, so 1.12.3 and 1.20.4 were not compared in the same scene.
Flycast standalone (`build-flycast-sa.sh build vk`: `USE_VULKAN`, volk
+ SDL KMSDRM `VK_KHR_display`; `pvr.rend` 4 vs 0, same binary, frame
skip off, Power Stone 2 attract, presented frames/s by
`t2-swapstat.sh flips`, M19 2026-12-17): Vulkan 14.2 vs GLES 13.7 over
two minutes (+3–4 %), Flycast-emu thread at 103 % CPU in both: the SH4
interpreter/JIT is the limit, not the GPU. The libretro Flycast 2022
default runs the same intro at ~48, so the standalone stays as it is.
YabaSanshiro has no Linux Vulkan backend (Vulkan only in its Windows
GLFW and Android NDK builds; the retro_arena frontend lists only
VIDOGL): a port of the window code plus shaderc, not measured.
Menu idle (backlight 70, Wi-Fi on, 120 s after 10 min up): 5.10 461 mA,
4.4 428 mA (+8 %: 5.10 spends 42 % of the time at 1296 MHz vs 7 %, and
twice the system CPU time; to trace).

Costs for the port: a second kernel to qualify (panel and the 22 model
DTBs, rk817 audio/charger/battery gauge, joypad, sleep, the port's
kernel patches incl. the battery fix 0011, rtl8821cu and the M10 USB
Wi-Fi drivers, rumble), a different Mali userspace (licence: the
Rockchip libmali terms, LICENSING), 5.10 modules beside the 4.4 ones.
The boot chain already holds two kernels (main/previous records,
`muos-boot-slot` trials): a 5.10 trial needs no reflash.

Plan (measurement before any decision):
1. Build the DavOS-5.10 kernel + the R36S Panel 0 DTB in the container
   (its `build.yml` as the recipe), modules to `/lib/modules/5.10.*` on a
   trial root; Mali userspace matching g29p1.
2. Trial-kernel boot on test128 (fallback to 4.4 automatic); check
   panel, input, audio, Wi-Fi, battery; then measure under both kernels
   at the same clocks: glmark2, NES/PSX/N64 (Rice)/PSP/DC/Saturn fps,
   menu idle power, sleep current.
3. If GLES gains are real or Vulkan opens PS2/GC/3DS: a kernel
   milestone (dual kernel like arkos4clone, or a full switch); if not,
   stay on 4.4 and take PS2 through malisx2.

Other dArkOSen notes (10152026–11112026) for the emulator items above:
DuckStation standalone rebuilt ("drastically improved performance, 60
fps in some titles"), FlycastSA 2.7 ("30 fps in most titles", ALSA),
Mupen64Plus standalone optimized, DSperate added (Select hotkeys), pirry
YabaSanshiro since 10152026; ports Halo CE (25-32 fps), Bully AE, Super
Mario Galaxy, Minecraft PE (dArkOSen-specific ports, not emulators).

## Order to analyse (suggestion)

1. Saturn pirry (v1.1.3, decided).
2. DSperate vs DraStic (bench A/B; also open source).
   Then arqN64 vs Mupen64Plus, arqGBA vs gpsp/mGBA (proposed 2026-12-23, after the arkos4clone check).
3. Flycast 2021 vs 2022 (cheap A/B, two cores already buildable).
4. Naomi/Atomiswave folders (no new emulator).
5. Amiberry, Hatari, VICE, OpenBOR (new systems, light, open source).
6. GLideN64 per game; DuckStation per game; newer PPSSPP A/B.
7. BigPEmu, hypseus-singe, Doom, Apple II (niche).
8. PS2: ARMSX2 + malisx2 on the current kernel (a milestone of its own:
   Vulkan stack, two source builds, launcher, heat).
9. Vulkan test of malisx2 / libmali on 4.4 (decides 10 and the Vulkan
   backends of PPSSPP and Flycast).
10. Kernel 5.10 measurement trial (above); then GameCube/Wii and 3DS
    if it is adopted.
