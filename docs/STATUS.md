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
**v2.0.0 is GitHub's latest release** (2026-12-30); **m26e is the recovery
image** (round 47 passed 2027-01-02).

**M25, 2612 Supernova -> v2.0.0: published 2026-12-30** (tag on `f97f040`, the 8 assets
checked against the local files), on MustardOS **2612 Release 2** (decision 122), results in
milestones "M25". Left: the second card (the user has none yet).
- Answered with v2.0.0: #15 (closed), #16 and #19 (their tests are awaited); #10 waits for
  its reporter.
- original32 (v2.0.0 of round 42, made before the last fixes): the user updates it with the
  installer app on this PC, from the release or `dist/firmware/MustardOS-R36S-port-v2.0.0.img.xz`,
  the only public file kept here; delete it afterwards. On Linux the app
  offers the same version again; the console's own online update would say up to date.
- How trials work: `build-frontend.sh build 2` -> `stage-supernova.sh 2` ->
  `build-image.sh prepare; build` (detached: wait for `status` exit=0), `image NAME` -> `t2-supernova-root.sh image
  NAME`, `boot`; a plain reboot returns to p2. Edit the frontend in
  `build/m25/src-sdl2`, then `build-frontend.sh mkpatch`.

**M26, v2.0.1 (decision 124), in test:** `test128-m26e` has the J2ME core (FreeJ2ME-Plus of
2026-12-17; newer ones don't start: `port/patches/cores/README`), the fonts Java needs (`/etc/fonts/conf.d/50-mustardos.conf`)
and Mupen64Plus-pirry 1.5.2, whose source is public now (source bundle: `build/mupen64plus-pirry-src`). T2 passed:
Java installed by the first game, MustardOS's test game at 60 fps (keys, pause, exit, saved data), a real 2006 game;
N64 in emulator-survey. Rounds 46 and 47 passed. Next: round 48 (m26f: decision 125, patch 0013 and `unpack_disc`), then the release files, the
publish script and the replies to the issues.
The new issues, fixed in m26c (details and reply drafts in the local `docs/issues.md`, nothing posted yet):
#22 the left stick moves the menus (`sticknav` 3, migrated once); #24 a model for the friend's clone
(`models.txt` "@panel", never on a real console); #25 DavStation starts `.zip`/`.7z` games (unpacked first) and
no longer takes another system's file for the PS1 BIOS. #23 needs no change (Customisation -> Folders -> Empty Folders).
Round 46 found, fixed in m26e: the menu's SFTP closed after the login (since v2.0.0, public); J2ME sound stopped after
a dozen effects (hardware-findings, Audio), no tone sequences, a jar with a menu or a missing class stayed black.

**Issue #19:** the % after a charge with the console off is confirmed right (cbox93,
2026-12-30). The LED is fixed since m25g; `muos-led` was never seen on a clone by us.
New 2026-12-30: 100 -> 62 % after 7 h off, on a full battery (his log): the counter fell
by itself while off; the R35S does it too. Fix since m25j (kernel 0017 / 5.10 0008): two
hours off on 5.10 kept 47 % (the counter said 19 %); on 4.4 only the replay on the host and a start.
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
  "R36S-V12 2023-08-18 Panel 0"; test128 is in the console and runs **m26c**
  since 2027-01-01 (m26b and m25k before it; `write-p2` after the trial-root T2; m25e came with
  `muos-update` from v1.3.4.3; p3 was then
  formatted by the installer, twice, and put back from a
  backup, the games from the host and the PortMaster ports by harbourmaster): main = 5.10
  `Image-b420e73cc9da`, DTB `panel0-5346aacd6365`; previous = 5.10
  `Image-8447404329a2`. `MUOS/trial/p2-previous.img` is m26b: `muos-root-trial`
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
| `dist/firmware/test128-m26f.img.zst` (raw `d154f4c3…`, p2 `781e85ed…`; `build/m3a/test128-m26f.p2.img`) | m26e + zipped discs: copies stay, the question | on test128 since 2027-01-02; round 48 open |
| `dist/firmware/test128-m26e.img.zst` (raw `3cd107aa…`, p2 `e2b1269c…`; `build/m3a/test128-m26e.p2.img`) | m26c + SFTP, J2ME sound and starts | round 47 passed: **recovery since 2027-01-02** |
| `dist/firmware/test128-m26c.img.zst` (raw `60c612cb…`, p2 `e862c492…`; `build/m3a/test128-m26c.p2.img`) | m26b + the fixes for issues 22, 24, 25 | round 46 passed but for SFTP and J2ME; replaced by m26e the same day |
| `dist/firmware/test128-m25k.img.zst` (raw `35b52828…`, p2 `01221a08…`; `build/m3a/test128-m25k.p2.img`) | m25j + RetroArch's shortcuts and bars, the rootfs of v2.0.0 | round 45 passed; recovery until 2027-01-02 |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v2.0.0 public | on GitHub (v2.0.0 = latest, 2026-12-30, the tree of m25k); local files deleted, but v2.0.0's `.img.xz` until original32 is updated | T3 ok |

`port/packaging/storage-retention.json`: 5 of 5 versions (M2,
m25k, m26c, m26e, m26f; m25k goes next). `build/release` keeps the notes and publish scripts of v1.3.1.1 to
v2.0.0 as templates; Portuguese notes in `docs/releases/`.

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
3. **Kept the archive, deleted it later** (asked 2027-01-02): today the game leaves the lists and its copy goes
   without a word at the next unpacking (`disc_room`). Recommended: ask when the system's list opens, "keep the
   game" (default, the copy takes the archive's place) or "delete the game too"; an archive that only got another
   name (same size and date in `.source`) keeps its copy.
The latest answered: 125 and 124 (M26), 118 to 123 (M25), 117 to 115 (v1.3.4.3), 113 (the installer's
log): decisions.md.

## T3 queue

Round 48 (m26f): the question and the second start work (2027-01-02, seen in the log too). Delete is the
default now (source only, next image).

Round 47 (m26e): J2ME and SFTP passed (2027-01-02).

Round 46 (m26c, 2027-01-01): N64, left stick and PS1 (also a `.7z`) OK. J2ME: Shooter plays (it has no sound of its
own); SFTP did not connect. The user has no J2ME games: free ones only.

When there is a second card: its games appear in Conteúdo and open.

Round 45 (m25k, 2026-12-30): RetroArch's menu, shortcuts and bars OK.
Round 44 (m25j, 2026-12-30): 1 to 5 OK (47 % kept over two hours off); RetroArch's menu did
not open (m25k); no second card yet.
Round 43 (m25i, 2026-12-30): OK but 4 (Doom, fixed in m25j) and the second card.
