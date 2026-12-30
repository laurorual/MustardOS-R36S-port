# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones and T3 rounds: [milestones.md](milestones.md) (M1–M13
in `archive/`); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M22 and the first part of P3 are done;
**v1.3.4.3 is GitHub's latest release** (2026-12-29); **m25f is the recovery
image** (round 42 passed).

**Now: M25, 2612 Supernova -> v2.0.0: round 42 passed but for the second card (the user
has none yet). The open issues (#16, #19) and the false power-loss notice are fixed in
m25g, which waits for the short round 43 (below) and then for the user to publish**
(decisions 115 to 121; results in milestones "M25"). Everything is committed on
`main`, nothing is pushed.
- Test images: `test128-m25g` (developer) and `MustardOS-R36S-port-v2.0.0`
  (public), both in "Images". Publishing: `build/release/publish-v2.0.0.sh`, run
  by the user after the T3 (it pushes `main`, tags and uploads).
- The official 2612 **Release 2** came out on 2026-12-30, after our build: what it
  has is in `docs/upstream-gap.md`; whether v2.0.0 waits for it is decision 3 below.
- After publishing: m25g becomes the recovery image; answer #16 and #19 (drafts in
  `docs/issues.md`); delete the local public files.
- How trials work: `build-frontend.sh build 2` -> `stage-supernova.sh 2` ->
  `build-image.sh prepare; build; image NAME` -> `t2-supernova-root.sh image
  NAME`, `boot`; a plain reboot returns to p2. Edit the frontend in
  `build/m25/src-sdl2`, then `build-frontend.sh mkpatch`.

**Still open from v1.3.4.1:** pirry answered on 2026-12-29 that the N64
core's source comes "soon", and asked to keep the "pirry" tag in its name (we
do). When it is out: check that it matches v1.5.1, then add it to the source
bundle, LICENSING and THIRD-PARTY.

**Issue #19:** the % after a charge with the console off is confirmed right (cbox93,
2026-12-30). What is left is the LED, fixed in m25g; `muos-led` was never seen on a
clone by us.
Kernels of m21zc and older: `build/m23-gauge`.

Next milestone: P3, "What to port next" (Decisions for the user, 1). Later: the
PortMaster submission of Power Bomberman (the user, with help).

**The installer app** (decisions 105, 108 and 113; repository
`/var/home/lauro/dev/MustardOS-R36S-installer`, GitHub
`laurorual/MustardOS-R36S-Installer`): v0.1.2 is the latest (2026-12-27). Tested:
install, update, go back and model change on Linux and on the user's phone; the
Windows version's window and setup never ran on a real PC (experimental). A
phone leaves empty `Android/` and `LOST.DIR/` folders on p1 (harmless).

**M21 leftovers**, fitted in along the way (details: milestones M21):
- a very large transfer over Wi-Fi (several GB) can pause for minutes and
  go on by itself; the watchdog's ARP check apparently passes meanwhile;
- kbase logs 14 "Failed to map memory on GPU" lines once per boot, at the
  first game: no visible effect; trace which allocation.

- Side project, own repository: Power Bomberman port, github.com/laurorual/Power-Bomberman-PortMaster-Edition (state in its `docs/`).

## Device and bench

- **The R35S is the only bench device** (decision 78; the clone unit is
  gone: clone models get DTB-level checks only). Panel 0, DT model
  "R36S-V12 2023-08-18 Panel 0"; test128 is in the console and runs **m25g**
  since 2026-12-30 (`write-p2` after the trial-root T2; m25e came with
  `muos-update` from v1.3.4.3; p3 was then
  formatted by the installer, twice, and put back from a
  backup, the games from the host and the PortMaster ports by harbourmaster): main = 5.10
  `Image-8447404329a2`, DTB `panel0-5346aacd6365`; previous = 4.4
  `Image-3ec6a3fe9b72`. `MUOS/trial/p2-previous.img` is m25f: `muos-root-trial`
  puts it back without a reflash.
- **original32 holds the public image** (v2.0.0 of round 42 since 2026-12-30, exFAT;
  field updates only): never overwrite it. test128 is the only test card.
- **p3 dev state:** `MUOS/init`, copied to `MUOS/hook/startup` (user_init 0): `00-trial-kmods.sh`,
  `50-t2-headphone.sh`, `52-pf-mesa.sh` (acts on `-pf` kernels only),
  `zz-trial-guard.sh` (`51-t3-psp-vk.sh.off`); `MUOS/kernel`: `glmark2/`,
  `mesa/` (Mesa 24.0.9 + libmali.so.1 shim), `lib/modules/5.10.252-DavOS-pf`;
  `MUOS/trial`: `p2-previous.img` (above); PortMaster
  and Hoopervania (32-bit GLES, `ROMS/Ports`) installed; `MUOS/t2`:
  `gow.ppst` (God of War state for `T2_PSP_STATE`), `ctr-race.sav`
  (DavStation resume state, 8-kart start), `sonicr-race.yss` (pirry auto
  state), `davcast/{ct-race,sa2-run,ps2-fight}.state` (Crazy Taxi race,
  Sonic Adventure 2 run, Power Stone 2 fight; DavCast and Flycast v2.7),
  `panvk.env`; `ROMS/3DS` (Super Mario 3D Land, built in `MUOS/port/3ds`). ROMs for
  T2 (more in host `port/roms`): DC Crazy Taxi and Sonic Adventure, Saturn Sonic R, N64 DK64, NES, GBA ROWE, MD Sonic 2, SNES DKC, PSX CTR, N64 SM64, DC Power
  Stone 2, PSP God of War; BIOS in `MUOS/bios`.
- Wi-Fi dongle 0bda:c820 in the only USB-C port (a hub or an LED
  keyboard browns it out). `user_init` is 0 on test128 (set it to 1
  for the trial guard `MUOS/hook/startup/zz-trial-guard.sh`), time zone −03.
- Access, identity, card layout: procedures.md.
- `build/a4c`: a sparse arkos4clone clone (scripts, clone DTBs). Host
  disk: storage.md.

## Images

Developer images are **private** (Wi-Fi PSK, SSH host key,
authorized_keys): never commit or share them. Flashing rewrites the whole
card, bootloader included (procedures.md).

| Image | Content | State |
|---|---|---|
| `dist/firmware/test128-m25g.img.zst` (raw `83edd0b7…`, p2 `2c72770d…`; `build/m3a/test128-m25g.p2.img`) | m25f + the open issues, the rootfs of v2.0.0 | on test128 since 2026-12-30; waits for round 43 |
| `dist/firmware/test128-m25f.img.zst` (raw `a58403b3…`, p2 `c4abeae6…`; `build/m3a/test128-m25f.p2.img`) | m25e + the fixes of round 41 | round 42 passed: **recovery since 2026-12-30** |
| `dist/firmware/test128-m25e.img.zst` | 2612 Supernova as round 41 tested it | replaced by m25f |
| `dist/firmware/test128-m21zd.img.zst` | the rootfs of v1.3.4.3 | the last 2606 image |
| `MustardOS-R36S-port-v2.0.0` public, `dist/firmware` and `build/release` (source zips) | the same tree as m25g | ready to publish, not published |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.3.4.3 public | on GitHub (v1.3.4.3 = latest, 2026-12-29); local files and source zips deleted | T3 ok |

`port/packaging/storage-retention.json`: 5 of 5 versions (M2, m21zd,
m25e, m25f, m25g; m25e goes next). `build/release` keeps the notes and publish scripts of v1.3.1.1 to
v1.3.4.3 as templates; Portuguese notes in `docs/releases/`.

## Open problems

- **WirePlumber ends by itself** ~20 s after the menu comes up (m20b, m21s;
  no message): cause unknown. `muos-headphone` starts it again (from m21t on);
  its log line "is gone" in `MUOS/log/system/headphone.log` counts the cases. If it
  ends inside a standalone, sound returns only when the game is closed.
- **Licences:** Exophase (DraStic) never answered; Hardkernel answered
  without a position (decision 47). LICENSING.md request log.
- **Wi-Fi:** warm-reboot H2C error (1 in 7); the watchdog
  brought back its first real zombie dongle on 2026-12-23 (gateway silent
  for 2 checks, dwc2 rebind). The same day 16:53-17:02 the host could not
  reach the console while its own gateway checks passed (no USB event, no
  sleep, no watchdog action): not the dongle; cause unknown. On 4.4 once
  (2026-12-24, after two sleeps in a game): 20 % ping loss and a few KB/s at
  RSSI -33; gone after the reboot to 5.10, not investigated.
- **DraStic at start** (2026-12-23, bench script only): the first
  5 starts that loaded an auto state ended in its 6-s no-picture
  watchdog; the next 6 were fine, and so were 3 of 3 through the menu's
  path. None in round 27 (the user).
  Cause open; watch for user reports.
- **DavStation's black first start** (round 41, Tekken 3, once): not reproduced in
  15 starts. `muos-start-guard` ends such a start, writes what its threads wait
  for to `frontend.log` and starts it again: look there when it is reported.
- **Fn + Volume (brightness) opens the pause menu** in DavStation, PPSSPP and
  DavPSP, whose menu key is Fn; as before 2612, no complaint yet.
- **Install Java** needs the FreeJ2ME core, which a new card can't get any more
  (Core Management is gone): only cards that have the core gain from it.
- **Picante8** stays at `86236842` (hardware-findings): take a newer one when
  MustardOS/picante8 pull request 1 is in.
- **Heavy systems:** held by heat, not the clock cap; best on battery.
  Saturn's Sonic R: 36-60 fps in a race (pirry).
- **Audio:** occasional PipeWire sink stall (self-healed before each
  game, cause open); 200 % overdrive distorts (as upstream).
- **Panel 4 user (2026-11-26/27):** black screen and B lowering the
  volume on his console; the vfp-16 test build showed no picture; what he
  selected is unknown (hardware-findings "Panel 4 timing variants").
- **Untested in the menu:** Direct Link, Proxy Settings, a static
  address on Wi-Fi (Wired Network's is tested). ADB on 5.10 (MTP works: round 41).
- **Hardware:** the R35S headphone jack contact (deprioritized); DDR
  devfreq not synced to the VOP.
- **Trial root:** p3 can't be unmounted at shutdown while it runs.
- **Bluetooth controllers:** Player 2 until chosen for Port 1 (Pickles);
  turning Wi-Fi back on reconnects them (the combo dongle's USB reset).
- **Menu stalls during an SFTP copy** to an exFAT card (round 14): a known
  issue; on ext4 a write waits at most 750 ms (`t2-io-stall.sh`, 16/4: upstream's
  defaults, kept). Re-measure on exFAT if users report it.
- **SDL Sopwith (PortMaster) shows a black screen** (2026-12-30, v1.3.4.3 too):
  it waits for ever once its sound is open with `SDL_AUDIODRIVER=pipewire`;
  `pulseaudio` and `alsa` work, other ports and a test of nine formats open and
  play fine. Not investigated further.
- One unexplained clean reboot during the m22g trial-root T2 (at a God
  of War quit; not repeated).

## Decisions for the user

1. **What to port next** (emulator-survey "What else is worth porting").
   Recommended: PS2 (ARMSX2 + malisx2) as an optional download, light games
   only; then Naomi and Atomiswave on the new Flycast.
2. **A second emulator in Pickles?** (emulator-survey "Moving the other
   standalones into Pickles"). Recommended: try Flycast as an experiment only;
   it replaces the standalone if it is as fast.
3. **Does v2.0.0 wait for the official Release 2?** Recommended: no. Its main fix for
   us rewrites the menu's input loop hours after it came out, and rounds 41 and 42 had
   no missed presses. Publish v2.0.0, then bring Release 2 in the next version.

The latest answered: 118 to 121 (M25), 117 to 115 (v1.3.4.3), 113 (the installer's
log): decisions.md.

## T3 queue

**Round 43 (v2.0.0, before publishing).** test128 is in the console with m25g;
menu in Portuguese.
1. Menu principal → the power icon (bottom right): turn it off and on again: the menu
   opens without "Perda inesperada de energia". The restart icon beside it: the same.
2. Explorar conteúdo → DOOM → freedoom1: the game opens and plays; Fn+Start, open it
   again: it goes on.
3. Explorar conteúdo → EasyRPG → TestGame: it opens, with sound; B opens its menu, Save;
   Fn+Start, open it again, Load: the save is there.
4. Explorar conteúdo → External - Ports → Blackmoon Prophecy Remake (the engine of In
   Stars and Time): about 40 s black, a "Preparing" screen, then the title; New Game
   plays, with sound; volume shows the bar.
5. When there is a second card: its games appear in Explorar conteúdo and open.

Round 42 (m25f, 2026-12-30): OK but for the second card, now 5 above.
