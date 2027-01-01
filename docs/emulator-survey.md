# Emulator survey

Benches of the emulators the port has tried, and candidates it has not.
Rule (AGENTS.md "Heavy Systems", decision 100): performance first, the
fastest is the default; every entry needs a bench on the R35S before it
replaces anything. What is scheduled: [roadmap.md](roadmap.md) P3; the rest
of this list is not (decision 82). First written 2026-11-28 from
arkos4clone's tree and release notes, the local references
(`refs/darkosen` launchers; ROCKNIX's `virtual/emulators` for the RK3326),
the emulators' pages and the R36S compatibility lists. r/R36S can't be read
by the agent (Reddit refuses its tools): the user pastes or links threads.

## Defaults and options (since m21w; v1.3.3 had DavPSP and DavCast)

| System | Default | Options | Bench |
|---|---|---|---|
| PSP | PPSSPP 2.0.2 (jokubasver) | DavPSP, the libretro core | "jokubasver's PPSSPP and Flycast" |
| Dreamcast | Flycast v2.7 (jokubasver) | DavCast, Flycast VL (Pickles) | "jokubasver's PPSSPP and Flycast" |
| PS1 | DavStation | pcsx_rearmed, swanstation | "DavOS's emulators" |
| Saturn | YabaSanshiro-pirry | dArkOSen's YabaSanshiro | below |
| NDS | DraStic (advanced) | DSperate | "DSperate against DraStic" |
| N64 | Mupen64Plus-pirry in Pickles (5.10); Mupen64Plus standalone, Rice (4.4) | mupen64plus-next, standalone Rice/GLideN64 | "N64", "arqN64", "pirry" |
| GBA | gpSP | arqGBA, mGBA | "arqGBA" |

## jokubasver's PPSSPP and Flycast (2026-12-26, decision 103)

Source: github.com/lcdyk0517/3326_cores_builds `17ad2102` (patches, PGO
profiles), built here from source by `build-ppsspp-jk.sh` and
`build-flycast-jk.sh` (clang 22, ThinLTO, the port's SDK). R35S, 5.10,
Vulkan, CPU held at 1008 MHz, on the charger. Every window is gameplay with
input, its first and last picture looked at; windows in which the thermal
governor cut the clock are left out. "Pictures" = frames shown per second.

| Scene | before | jokubasver's |
|---|---|---|
| PSP, God of War: Chains of Olympus, fight on the ship | DavPSP 67-84 %, 22.6 pictures | PPSSPP 2.0.2 **100 %, 30.5** |
| DC, Sonic Adventure 2, running | DavCast 80 %, 24.8 | Flycast v2.7 **94 %, 36.8** |
| DC, Power Stone 2, four-player fight | DavCast 82 %, 25.0 | **90 %, 53.2** |
| DC, Crazy Taxi, race | DavCast 87 %, 26.5 | **96 %, 28.8** |

- With every frame drawn: 74 against 86 %, 81 against 84-88 %, 88 against
  96 % (same order). On OpenGL (the 4.4 kernel's path), Sonic Adventure 2:
  74 against 91 %.
- The speed counter was checked against the game's own clock (8.21 s real:
  6.27 s in DavCast, 7.10 s in Flycast).
- Settings that won: automatic frame skip 2 (94 % against 84 % without),
  SH4 at its stock 200 MHz (150 brings nothing), vsync on (costs nothing).
- Save states load both ways between DavCast and this Flycast; PPSSPP 2.0.2
  loads the states of DavPSP and 1.12.3.
- jokubasver has no N64 emulator of his own.

**YabaSanshiro-pirry bench (2026-12-23, R35S, 5.10; the console hot and
charging, 80–84 °C, clock throttled to 1008 MHz and below in both runs):**
Sonic R title screen: pirry **60/60 emulated, 58–60 shown**; dArkOSen's
build 32–39/60 emulated, 16–20 shown, with a black strip at the bottom.
Resort Island race, 5 characters, running: pirry 36–60/60 emulated, 22–36
shown. dArkOSen's build was not taken into the race this time (2026-11-28,
same scene: 22.3 shown against 35.5). Menus 60/60. Auto save state on quit
54–71 ms, load ~80 ms; the picture comes ~4 s after the start.

## DavOS's emulators (ported, v1.3.2 and v1.3.3)

DavOS (djparentx; the Patreon release of dArkOSen's successor) replaces
dArkOSen's standalones with its own forks. Seen in its public update
`dArkOSen-updates/12202026` (zip index only; its kernel `Image` is the
DavOS-5.10 `fec2d9b` build of 2026-12-05, i.e. the port's pin; the update
also writes a new U-Boot at sector 16384 and drops the uInitrd):

| System | DavOS default | Source | Port state |
|---|---|---|---|
| PSP | **DavPSP** (PPSSPP 1.20.4 fork: GE thread, ARM64 JIT, texture cache, SoundTouch) | public, GPL-2.0+: github.com/djparentx/DavPSP v1.0.0 | built (`build-ppsspp-sa.sh build dav`), launcher `muos-ppsspp --dav`, `ext-davpsp` |
| PS1 | **DavStation** (replaces DuckStation standalone) | public, GPL-3.0: github.com/djparentx/DavStation v1.0.0 | the default since m21r (`build-davstation.sh`, `ext-davstation`; bench below), with OpenBIOS (`build-openbios.sh`); the "GPL-3.0 OR CC-BY-NC-ND" files are used under GPL-3.0 |
| DC, Naomi, Atomiswave | **DavCast** standalone + a davcast libretro core (replace Flycast) | public, GPL-2.0: github.com/djparentx/Davcast v1.0.0 (Flycast v2.7 fork) | the DC default m21r-m21u, now an option (`build-davcast.sh`, `ext-davcast`), own PGO profile (theirs is for GCC 14); bench below |
| Saturn | yabasanshiro-pirry (kept) | public | the port's default too (above) |

**DavPSP bench (2026-12-22, R35S, 5.10 Vulkan, CPU 1296 / GPU 520 MHz,
FrameSkip 0, `t2-psp-fps.sh` with KMS flips and the emulator's own speed
counter):** God of War beach fight on the ship, `MUOS/t2/gow.ppst`:
DavPSP **27–28/30 (88–93 %)**, 27.8–28.0 flips/s, 85–86 °C; PPSSPP 1.20.4
15.3 flips/s (~51 %) on the same state. PPSSPP 1.12.3 (the default
until v1.3.2; its own state of the same fight, `gow-2021.ppst`, loaded by
key): 16–23/30 (53–74 %) by its counter (its flip count, 40/s, is not
usable). DavPSP was the fastest until 2026-12-26 (above).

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

**Flycast VL (2026-12-30, m25g with the core added, Pickles, CPU at performance):** MustardOS Release 2's
second Dreamcast core, Flycast of 2021-10 with its threaded drawing. Crazy Taxi attract
demo, sound produced against 44100 Hz (`t2-core-ab.sh`, pictures checked): **71–85 %**,
about 20 pictures/s, against 30–49 % for the libretro Flycast, which left the image
(decision 123). The standalone Flycast v2.7 stays the default.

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

## Other candidates for systems the port has

| System | Candidate | Evidence | Assessment |
|---|---|---|---|
| N64 | mupen64plus with **GLideN64** or Glide64mk2 (dArkOSen `n64.sh` offers all three) | community lists: Rice the fastest on RK3326, GLideN64 more accurate and heavier; some games work with one plugin only | a per-game choice for games Rice draws wrongly; not a default change |
| PS1 | **DuckStation standalone** (dArkOSen, ROCKNIX) | more accurate, heavier | superseded: DavStation is a DuckStation fork |
| DC | flycast2021 libretro (ROCKNIX's RK3326 default) | no numbers | superseded |
| DOS | dosbox-staging / DOSBox-X standalone | none for RK3326 | low priority |
| Arcade | MAME 2003-Plus, AdvanceMAME beside FBNeo | — | per-game alternative; low priority |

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

### Mupen64Plus-pirry against Rice (2026-12-26): the default on 5.10 (decision 109)

github.com/pirrypirrypirry/Mupen64Plus-pirry-release v1.5.1: a libretro core
from beebono's mupen64plus-pow2, GLideN64 on Vulkan at 640x480, a CPU timing
step per game, shader lists, PGO. Run in RetroArch 1.22.2 built with Vulkan,
against our default (standalone, Rice): same keys, order alternated, governor
performance, 1008 MHz, on the charger (78-81 C), every picture checked. New
frames/s and game speed:

| Scene | pirry | Rice |
|---|---|---|
| GoldenEye, Dam, standing in the level | 25-29, 85-99 % | 16-17, 55-61 % |
| Majora's Mask, Clock Town attract scenes | 20 (its full rate), 97-99 % | 13-18, 65-89 % |
| Donkey Kong 64 intro | 30, 96-98 % | 24-27, 80-88 % |
| Super Smash Bros. intro | 35-55, 87-97 % | 20-46, 54-98 % |
| Smash "How to Play", Mario Kart 64 demo, Ocarina and Banjo intros, SM64 demo, Pokemon Stadium title | full speed | full speed |

(The last row partly at 1296 MHz and with RetroArch's own clock control still
on: equal within the spread, not a ranking.)

- It costs more CPU where it is ahead (GoldenEye 125-180 % of a core, Rice
  100 %) and heat then cuts its clock to 408 MHz for moments; still faster.
  Not measured on battery. Memory ~340 MB against 110-620 MB.
- Seen once in 8 starts: Rice frozen on Paper Mario's N64 logo (0 % CPU).
- Its picture is closer to the console (Rice loses lighting in SM64).
- RetroArch's `cpu_scaling_mode` 0 sets the `ondemand` governor and lifts our
  clock cap: `"5"` (manual) leaves the clock alone. The author's
  `audio_device = plug:dmix` fails under PipeWire: `default`.

**In Pickles (muxretro patch 0008), same scenes, 1008 MHz, pictures checked:**

| Scene | Speed | New frames/s |
|---|---|---|
| GoldenEye, Dam | 89-96 % | 26-38 |
| Majora's Mask attract scenes | 98-99 % | 20-23 |
| Donkey Kong 64 intro | 98-99 % | 28-30 |
| Super Smash Bros. intro | 89-97 % | 39-56 |

As fast as in RetroArch or faster, 350-370 MB. Fast-forward ~2x in SM64.
Not taken from the author's package: swapped sticks for the Turok games, Rage
Wars, Quake II, Armorines, Forsaken 64 and Daikatana (RetroArch files; the
player can remap in Pickles), and "no memory pak" for Chameleon Twist 1/2.
Not measured on battery.

**1.5.2 against 1.5.1 (2027-01-01, decision 124), in Pickles on m25k, on battery, 81-85 C, order
alternated, pictures checked:** standing in GoldenEye's Dam 37-41 new frames/s and 97-100 % against 35-37 and
94-97 % (two runs each); Donkey Kong 64's intro 30, Majora's Mask and Ocarina of Time attract scenes 20,
Super Smash Bros. intro 43-60: the same on both. Memory +5 to +13 MB. Auto states made with 1.5.1 load in 1.5.2
(Banjo-Kazooie, Mario Kart 64).

### GZDoom on Vulkan (2026-12-27, m21za, 5.10; asked by a Reddit user)

PortMaster's Doom Engines ships GZDoom 4.14.2 (its default) and 4.11.3, both
with the Vulkan renderer; its launcher passes `+vid_preferbackend 3` (GLES), so
a change in `gzdoom.ini` does nothing: edit `Doom Engines.sh`.

- **4.14.2: no.** It asks for `multiDrawIndirect`, which libmali g29p1 on the G31
  doesn't have ("No Vulkan device found supports the minimum requirements"), and
  goes on in GLES. Its own renderer never uses it: only the check is in the way.
- **4.11.3: yes** (log "Vulkan device: Mali-G31"), and slower. 640x480, standing
  at the start of a Freedoom level, 1296 MHz / GPU 520 MHz, 80-85 C, pictures
  checked, fps / CPU (100 % = one core):

| Level | GLES | Vulkan | Vulkan, no bloom | Vulkan, no bloom, 320x240 |
|---|---|---|---|---|
| Phase 1 E1M1 | 56 / 88 % | 23 / 54 % | 29 / 27 % | 53 / 60 % |
| Phase 2 MAP15 | 51 / 77 % | - | 18 / 35 % | 39 / 53 % |

The GPU is the limit on Vulkan (it draws into 16-bit float pictures and copies
them; GLES draws straight to the screen, without bloom); the first seconds of a
level stutter.

**A mod heavy on the CPU: The Legend of Doom 1.1.0** (free, on Freedoom Phase 2;
same conditions), fps / CPU:

| Mode | MAP01, the open overworld | MAP02, a dungeon | MAP15 of Freedoom |
|---|---|---|---|
| 4.14.2, GLES as PortMaster starts it | 5 / 160 % | - | - |
| 4.11.3, GLES | 5 / 150 % | 60 / 64 % | 51 / 77 % |
| 4.14.2, GLES, `+gles_use_mapped_buffer 1` | 13 / 105 % | - | 47-48 / 92 % |
| 4.11.3, GLES, `+gles_use_mapped_buffer 1` | 14 / 103 % | - | - |
| 4.11.3, Vulkan, no bloom | 13 / 71 % | 32 / 23 % | 18 / 35 % |
| 4.11.3, Vulkan, no bloom, 320x240 | 20-21 / 95 % | - | 39 / 53 % |

- Default GLES sends the level's geometry through a copy in main memory
  (`gles_buffers.cpp`), most likely what holds it back in a huge open map.
  Vulkan doesn't, and neither does the mapped buffer in GLES,
  which needs no other version: add it to the GZDoom line of `Doom Engines.sh`
  (the setting isn't saved in the ini). It costs a little in ordinary levels.
- The open map is not smooth in any mode. GLES stays the right choice for
  ordinary levels; Vulkan pays off only in huge maps, at half resolution.
- The mod starts from the launcher (Mods → The Legend of Doom) only after the
  `LoDMusicLoops.pk3` line is deleted from its `.doom` file: the launcher hides
  an entry when any of its files is missing, and the mod's zip lacks that one.

### Moving the other standalones into Pickles (looked at 2026-12-26)

Pickles draws GL and, since patch 0008, Vulkan cores, so the graphics no
longer decide it. What Pickles gives: one pause menu, save states with
pictures, settings per game, cheats, shaders. What it costs: a core
written for libretro runs the emulator and the drawing in turns that the
frontend times, and the gains of our standalones live in their own frontends,
threads and profiles. Only sources were read; nothing was built or measured.

| Emulator | libretro side | Work | Verdict |
|---|---|---|---|
| ScummVM | official core, already in the image | none | selectable today |
| Flycast v2.7 (jokubasver), DavCast | in the same tree (`-DLIBRETRO=ON`), GL and Vulkan | small to build; its threaded drawing and a new PGO profile must be measured | first candidate |
| PPSSPP 2.0.2 (jokubasver), DavPSP | in the same tree, GL and Vulkan | the same; the Vulkan side lets the core create the device (the older negotiation: written in Pickles, never run) | second candidate |
| YabaSanshiro-pirry | upstream's old libretro folder is in the tree, not kept up by pirry | medium: the author's drawing threads aren't wired to it | only if someone needs it |
| DavStation | none (SwanStation is an old DuckStation fork without these gains) | large: a new frontend | no |
| DSperate | none | large: two screens, stylus and its own menu to redo | no |
| DraStic, Pocket Native | closed, or no emulator core at all | not possible | no |

### DSperate against DraStic (2026-12-23, decision 95): an option

`t2-nds-ab.sh`, CPU held at 1296 MHz, every step's picture checked, CPU %
of one core. DSperate v4.6.0 (github.com/beebono/DSperate, GPL-3.0, needs no
BIOS files), the 3D on the CPU:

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
  overlay come for free). No RK3326 numbers of their own:
  - **arqN64** v1.9.3: measured here on 2026-12-23, not adopted (above).
  - **arqGBA** v2.5: recompiler, aimed at the A35/A55. RG353M (A55): 232-549
    fps against mGBA's 148-347. Measured here on 2026-12-23: above.
  - **arqPSX** v1.2.1: Mednafen's hardware model, recompiler, built-in open
    BIOS. Dropped by the user (decision 101): no third PS1 emulator on p2.
  - arqSAT: a Mednafen port, for accuracy; no speed claim for the A35. arqDC
    and arqNDS are work in progress: watch only.
- **DSperate** 4.6.0 (2026-12-13, GPL-3.0): measured, an option (above).
- PS2 (ARMSX2 3.0.3), Dolphin, Azahar: still updated there; the assessment
  below stands (light games at best, 1 GB of RAM).
- Its Flycast 2022 patch only touches the build. Its PPSSPP and Flycast v2.7
  are the port's defaults (above). A MAILBOX present mode for the Vulkan display layer
  (`vulkan-wsi-layer-0002`) is an idea for our FIFO-only one.

## What else is worth porting (repositories read 2026-12-26)

jokubasver's work (lcdyk0517/3326_cores_builds, `17ad2102`), DavOS
(djparentx) and arkos4clone, compared with what the port has. Nothing here
was built or measured by us; the order is the recommendation.

| # | What | Why | Cost and doubts |
|---|---|---|---|
| 1 | **PS2: ARMSX2 3.0.6 + malisx2 0.8.1** (their build: `build_armsx2.sh`) | the only new console within reach; his R36S: Metal Slug Anthology 100 %, Ratchet & Clank 93-97 % (but ~8 pictures/s), God of War 26 % | a second GPU driver, ~50 MB, a real BIOS, sleep must close it: an optional download on p3 (Extras), not in the image; light 2D games only |
| 2 | **Naomi and Atomiswave** on the new Flycast v2.7 | the emulator is in the image already and now ~10 points faster | folders, core assignments, BIOS check; needs test ROMs |
| 3 | **arqGBA**: done 2026-12-30, 2.7 (`1ff6b70f`): same picture as 2.5 from the same state, 7 % less CPU (Metroid Fusion) | | |
| 4 | **Halo: Combat Evolved** (native port, CC0; DavOS's R36S build is a work in progress) | same class as Pocket Native: goes in Ports, needs the user's own disc | nothing to build here; try its release as a port, then a FAQ line |
| 5 | **MAILBOX presenting** in the Vulkan display layer (his `vulkan-wsi-layer` patch) | could show more pictures/s in every Vulkan emulator without tearing | touches the driver stack: only with an A/B on PSP and DC |

Not worth it now: **Dolphin** (GameCube/Wii) and **Azahar** (3DS): too heavy
for 1 GB and four A35 cores (Pocket Native covers 3DS better); **Ymir** and
Mednafen for Saturn (accuracy, slower than pirry's); his **pcsx_rearmed** and
**gpSP** forks (DavStation and gpSP are at full speed here); his arqN64 recipe
(older than the one measured here); DavMP3, Kodi, Ruffle and KrKr2 (not
emulators of systems the port has, no request for them).

DavOS's kernel moved after our pin (`fec2d9be`): `6fc5ffa6` adds a
`rockchip,key` driver for the clones' volume buttons (we carry our own
`/muos-adc-keys` node), `ba197021` restores the MMC card type limits. Take
them with the next kernel build, not alone.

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
- Since v1.3.0 the port has the 5.10 kernel that Dolphin and Azahar ask for
  there, libmali g29p1 with Vulkan 1.3 and the Vulkan loader; ARMSX2 and
  Azahar also need malisx2, which the port does not have.
- RAM: 1 GB with zram; PS2 (32 MB EE + 4 MB VRAM + JIT caches) fits;
  Dolphin and 3DS are tight.

Assessment:
1. **PS2 (ARMSX2 + malisx2): feasible.** Work: malisx2 built from source (meson, rustc
   >= 1.85, bindgen; a cross build like its ROCKNIX recipe), ARMSX2 SDL
   built from source, a `muos-armsx2` launcher (Fn+Start quit by
   SIGTERM or its hotkey, the level bar if it presents through SDL,
   states on exit), ROMS/PS2 + BIOS check. Expect light games only;
   measure fps and heat (performance governor, maybe the overclock
   option). Sleep must stop the emulator first (the driver freezes).
   Licences: GPL-3.0 + MIT + Mesa (MIT): source in the bundle.
2. **GameCube/Wii (Dolphin) and 3DS (Azahar):** the kernel no longer blocks
   them (5.10 is the default); speed and 1 GB of RAM do.

**jokubasver's numbers (2026-12-24, github.com/lcdyk0517/3326_cores_builds
pull requests 2 and 3; his R36S clone, 5.10, Vulkan, 1x; not measured
here),** % of full speed with his tuned builds:
- ARMSX2 3.0.5: Metal Slug Anthology 100, Ratchet & Clank 93–97 (about 8
  pictures/s), Shadow of the Colossus 87 (about 6 pictures/s), Disgaea 76–86,
  Resident Evil 4 41, Call of Duty 3 33, SSX 3 31, God of War 26, Burnout 3 18.
- Dolphin: Super Paper Mario 60, Kirby's Epic Yarn 48, Mario Kart: Double Dash
  44, Paper Mario TTYD 37, Medal of Honor 34, Animal Crossing 32.

So: light PS2 games at best, no GameCube/Wii game at full speed. Not
scheduled.

## Kernel 5.10 measurements (M19, 2026-11-29 to 12-17)

DavOS-5.10 became the default kernel (decisions 77, 79). The gain is Vulkan,
not the kernel or the GLES driver; the plan and the cost estimate written
before the measurement are in Git (before 2026-12-25).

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
twice the system CPU time; traced and fixed, decision 83:
hardware-findings "Menu idle on 5.10").

Other dArkOSen notes (10152026–11112026) for the emulator items above:
DuckStation standalone rebuilt ("drastically improved performance, 60
fps in some titles"), FlycastSA 2.7 ("30 fps in most titles", ALSA),
Mupen64Plus standalone optimized, DSperate added (Select hotkeys), pirry
YabaSanshiro since 10152026; ports Halo CE (25-32 fps), Bully AE, Super
Mario Galaxy, Minecraft PE (dArkOSen-specific ports, not emulators).
