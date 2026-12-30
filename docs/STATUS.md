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
**v1.3.4.3 is the latest release** (2026-12-29), **m21zd the recovery image**
(round 40 passed).

**Still open from v1.3.4.1:** pirry answered on 2026-12-29 that the N64
core's source comes "soon", and asked to keep the "pirry" tag in its name (we
do). When it is out: check that it matches v1.5.1, then add it to the source
bundle, LICENSING and THIRD-PARTY.

**v1.3.4.3 published 2026-12-29** (m21zd's rootfs, tag `704cc53`, decisions 115 and 117;
its 8 files compared with GitHub's digests; details in milestones): every recent user
issue but #17. The reporters were told; #15 and #18 closed. **#19 stays open:** cbox93 is asked
to repeat a charge with the console off (fixed on the R35S with 5.10: 79 -> 86 % after
10.9 min; on 4.4 only started; not seen on their R36S-V20). The port
of Supernova doesn't wait for it (decision 118). Not confirmed on a clone: the LED part of v1.3.4.2 (`muos-led`). Kernels of
m21zc and older: `build/m23-gauge`.

**#17 closed as not ours (2026-12-29):** with DDR v2.12 the reporter's board still
finds 768 MB: most likely what it has (hardware-findings "Memory"). No bootloader
change for users. test128 is back on the shipped v1.10 (2026-12-29).

**Now: M25, 2612 Supernova -> v2.0.0** (decisions 115 to 121; plan approved
2026-12-29). Pins: frontend `95a0250522`, internal `d6fe7afd8c`, in
`build/m25/upstream` (refs stays at 2606); moved once, to the newest official 2612
patch, before the final image. Steps, each with its commits:
1. **Proof of concept: passed (2026-12-29), SDL2 chosen.** Menu, buttons and NES,
   SNES, GBA, PS1, N64 run at full speed on test128 (trial root,
   `t2-supernova-root.sh`); idle menu 0 % CPU (v1.3.4.3: 8 %). SDL3 was a tie (2D
   and PS1 2 to 6 points of a core less, the N64 race 78 % against 69 %), so SDL2, as
   planned. N64 costs a little more than on v1.3.4.3 (69 % against 65 %): step 4.
2. Input profile (R35S, 13 clones, Fn stand-in), board and device config.
   **In progress.** Done: patches 0002 and 0003, the new device keys in
   `rootfs/opt/muos/device/config`, `t2-clone-input.sh` (5.10) and
   `t1-model-input.py` over the 37 shipped DTBs (take them from the console's
   `/usr/share/muos-r35s/boot` with `dtb-variants.txt`; `build/m22/models` is stale).
   Left: compare the device keys with `roux/device/{common,rk-g350-v}/settings.json`
   key by key (`board/hotkey`, `storage/*/dev`, `gpu/*`), the Fn stand-in on the
   console, volume and brightness bars, sleep on the trial root.
3. Screen patches: reapply, redo on `mux/`, replace by capabilities, or drop.
4. Pickles: Vulkan (upstream's or ours), level bar, speed patches, pirry; cores
   keep their versions (save states).
5. Scripts: launch loop, new binary paths, performance levels, share lists.
6. New features (menu styles, Chutney, hooks, savers, dashboard, language pack).
7. Update: settings backed up, options/levels/init scripts/themes migrated. Also:
   `config/system/used_reset` to 0 (2606 leaves it at 1: a false power loss warning at
   the first start); `danger/cpu_max` 0 now means the default, not the top clock.
8. Newest patch, licences, docs, images, T3.

How the trial works: `build-frontend.sh build 2` -> `stage-supernova.sh 2` ->
`t2-supernova-root.sh make 2`, `boot`; a plain reboot returns to m21zd. The p3
settings of before the first trial are in `MUOS/t2/pre-m25.tar` (`back` restores
them). Edit the frontend in `build/m25/src-sdl2`, then `build-frontend.sh mkpatch`.
`t2-shots.sh` presses keys and shows the screens; `t2-m25-ab.sh LABEL` measures against
`build/logs/m25/m21zd.txt`. Seen so far: texts missing in pt-BR (step 6); Pickles
skips repeated pictures, so fewer flips in a still scene are no slowdown.

Tests: T2 by trial root; no system slower than v1.3.4.3, nor the menu; the button
tests of all models weigh more (no beta). Expected T3: menu styles, a game per
system, volume bar, reader, sleep, headphones, an update with a full card.
Issues opened during M25 wait for its release.
Later: the PortMaster submission of Power Bomberman (the user, with help) and P3,
"What to port next".

**The installer app v0.1.2** (2026-12-27): v0.1.1's log
(`MustardOS-R36S-Installer-log.txt` in Downloads; round 38 passed) now keeps the
last five operations (decision 113). Committed (`a03da5f`); tested on Linux (unit
tests, the app's own update over a log of six); the Android change (the file
opened to read and write) only compiled. Published 2026-12-27 (GitHub's
latest).

**In parallel: the installer app** (decisions 105 and 108, roadmap; repository
`/var/home/lauro/dev/MustardOS-R36S-installer`, GitHub
`laurorual/MustardOS-R36S-Installer`): **v0.1.0 published 2026-12-26**, with
this repository's docs written around it (READMEs, install guides, FAQ, v1.3.4
notes). Tested: install, update, go back and model change on a loop device
(Linux) and in an Android emulator (byte-exact), the last three on the user's
phone with test128; Windows' card access on a virtual disk in GitHub Actions
(its window and setup never ran on a real PC: experimental); the app's own
update on Linux and the phone.
A phone mounts p1 when the card goes in and leaves empty `Android/` and
`LOST.DIR/` folders there (harmless; seen on test128).

**M21 leftovers**, fitted in along the way (details: milestones M21):
- a very large transfer over Wi-Fi (several GB) can pause for minutes and
  go on by itself; the watchdog's ARP check apparently passes meanwhile;
- kbase logs 14 "Failed to map memory on GPU" lines once per boot, at the
  first game: no visible effect; trace which allocation;
- Bluetooth's copy-back at Install: `cp: can't create directory
  MUOS/port/bluetooth/<MAC>` (a ':' on exFAT); cosmetic, no pairing lost;
- USB Function (MTP, ADB) on 5.10: never tested (stable on 4.4).

- Side project, own repository: Power Bomberman port, github.com/laurorual/Power-Bomberman-PortMaster-Edition (state in its `docs/`).

## Device and bench

- **The R35S is the only bench device** (decision 78; the clone unit is
  gone: clone models get DTB-level checks only). Panel 0, DT model
  "R36S-V12 2023-08-18 Panel 0"; test128 is in
  the console and runs **m21zd** since 2026-12-29 (installed with
  `muos-update`, as users do; the p2 before it is in
  `MUOS/trial/p2-previous.img`; the card was reflashed 2026-12-20, p3 restored from
  `build/m21/backup/test128-p3-20261219`): main = 5.10 `Image-8447404329a2`,
  DTB `panel0-5346aacd6365`; previous = 5.10 `Image-6bb2dce1c8ce`.
- **original32 holds the public image** (v1.3.4.3 since 2026-12-29, exFAT;
  field updates only): never overwrite it. test128 is the only test card.
- **p3 dev state:** `MUOS/init` (user_init 1): `00-trial-kmods.sh`,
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
  for the trial guard `MUOS/init/zz-trial-guard.sh`), time zone −03.
- Access, identity, card layout: procedures.md.
- `build/a4c`: a sparse arkos4clone clone (scripts, clone DTBs). Host
  disk: storage.md.

## Images

Developer images are **private** (Wi-Fi PSK, SSH host key,
authorized_keys): never commit or share them. Flashing rewrites the whole
card, bootloader included (procedures.md).

| Image | Content | State |
|---|---|---|
| `dist/firmware/test128-m21zd.img.zst` (raw `f2b30cd0…`, p2 `f7d2d711…`; `build/m3a/test128-m21zd.p2.img`) | m21zc + the gauge fix (Current phase) | on test128 since 2026-12-29 (trial-root T2, then `muos-update`); round 40 passed: **recovery since 2026-12-29** |
| `dist/firmware/test128-m21zc.img.zst` (raw `9565a825…`, p2 `eeda401d…`; `build/m3a/test128-m21zc.p2.img`) | m21zb + the v1.3.4.3 hotfix (Current phase) | on test128 2026-12-29 (trial-root T2, then `muos-update`); replaced by m21zd |
| `dist/firmware/test128-m21zb.img.zst` (raw `6b40433d…`, p2 `8184119f…`; `build/m3a/test128-m21zb.p2.img`) | m21za + the v1.3.4.2 hotfix (Current phase) | on test128 2026-12-28 to 29; round 39 passed; recovery until m21zd |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.3.4.3 public | on GitHub (v1.3.4.3 = latest, 2026-12-29); local files and source zips deleted | T3 ok |

`port/packaging/storage-retention.json`: 4 of 5 versions (M2, m21zb,
m21zc, m21zd; m21zb goes next). `build/release` keeps the notes and publish scripts of v1.3.1.1 to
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
- **Heavy systems:** held by heat, not the clock cap; best on battery.
  Saturn's Sonic R: 36-60 fps in a race (pirry).
- **Audio:** occasional PipeWire sink stall (self-healed before each
  game, cause open); 200 % overdrive distorts (as upstream).
- **Panel 4 user (2026-11-26/27):** black screen and B lowering the
  volume on his console; the vfp-16 test build showed no picture; what he
  selected is unknown (hardware-findings "Panel 4 timing variants").
- **Untested in the menu:** Direct Link, Proxy Settings, a static
  address on Wi-Fi (Wired Network's is tested). USB Function: MTP and ADB stable on 4.4 (the user,
  2026-12-05 and later; confirmed 2026-12-20), not yet tested on 5.10.
- **Hardware:** the R35S headphone jack contact (deprioritized); DDR
  devfreq not synced to the VOP.
- **Trial root:** p3 can't be unmounted at shutdown while it runs.
- **Bluetooth controllers:** Player 2 until chosen for Port 1 (Pickles);
  turning Wi-Fi back on reconnects them (the combo dongle's USB reset).
- **Menu stalls during an SFTP copy** (round 14, the public image on the
  R35S): ~3 MB/s to exFAT, CPU 60–89 % idle, iowait ~25 %; dirty 16 % /
  background 4 % (upstream's Danger defaults). Known issue. M21
  `t2-io-stall.sh` (test128, ext4 p3, 512 MB over Wi-Fi at 4.5–5 MB/s): a
  small write waits at most 750 ms at 16/4, 250 at 5/2, 130 at 2/1 (p95
  20–30 ms, O_DIRECT reads ≤ 40 ms in all); not the multi-second stalls
  seen on exFAT, which test128 can't show. Default kept (upstream's);
  re-measure on an exFAT card if users report it.
- One unexplained clean reboot during the m22g trial-root T2 (at a God
  of War quit; not repeated).

## Decisions for the user

1. **What to port next** (emulator-survey "What else is worth porting").
   Recommended: PS2 (ARMSX2 + malisx2) as an optional download, light games
   only; then Naomi and Atomiswave on the new Flycast.
2. **A second emulator in Pickles?** (emulator-survey "Moving the other
   standalones into Pickles"). Recommended: try Flycast as an experiment only;
   it replaces the standalone if it is as fast.

The latest answered: 116 and 115 (the order of work, above), 113 (the installer's log keeps five operations), 112 (N64 buttons stay; left stick = D-pad), 111 (the next
release is v1.3.4.1), 110 (it ships in the public image, source or not; the
user posted the request for the source), 109 (pirry's N64 core in Pickles), 107 (3DS in `ROMS/3DS`), 106 (Flycast 2022 and PPSSPP
1.12.3 out), 105 (the installer app).

## T3 queue

Round 40 (v1.3.4.3, before publishing): 3/3 OK, 2026-12-29: Scrappy over a phone's
USB tethering and Fn+Start on a port on test128; original32 updated from v1.3.4.2 with
the installer app (much faster than on the console, the user's preference), a game and
a port opened. Its card read over the menu's SSH: p2 equals the release but for what the
first start creates (seedrng, `crond.reboot`), p3 clean, no errors, the new kernel taken
over on the second start. The user never saw save files in the lists, so that change was
seen only in T2.

Round 39 (v1.3.4.2, before publishing): 6/6 OK, 2026-12-28; the logs of both
cards read, no errors. original32 updated from v1.3.4.1 with the two files in
`MUOS/update` (12 minutes, exFAT), new kernel promoted, one NES game checked.
Item 4 (the long game) by the agent on test128: Power Bomberman, 31 min of
battles with a plain `dmesg` every 30 s (64 times): mean 29.6 fps, no OOM kill,
memory in use level (707 -> 720 MB), at most 87 C.

Round 38 (the installer app v0.1.1 and its log, PC and phone): 3/3 OK,
2026-12-27.

Round 37 (the public v1.3.4.1 on original32, updated from the installer app):
5/5 OK, 2026-12-27; its logs read over the menu's SSH: no errors, disk check
clean, 5.10 as main. The card had no older N64 save, so the save takeover
wasn't seen there (T2 on m21z covers it: Super Mario 64).

Left over from round 34 (the user has no other 3DS game at hand):
1. Copy another 3DS game to `ROMS/3DS` and open it (Explorar conteúdo →
   Nintendo 3DS → the game): a progress window, then it opens by itself.

Earlier rounds and results: [milestones.md](milestones.md).
