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
**v1.3.4.2 is the latest release** (2026-12-28), **m21zb the recovery image**
(round 39 passed).

**v1.3.4.2 published 2026-12-28** (m21zb's rootfs, decision 114; its 8 files
compared with GitHub's digests; details in milestones): the clones' volume
buttons and sticks on 5.10 (#11, #13), the 5.10 kernel with memory compaction
(`-DavOS2`), the Wi-Fi signal in Information (#15), the `ARCHIVE` and
`MUOS/update` folders (#12). The reporters were told. Not confirmed on a
clone: the LED part (`muos-led`).

**Still open from v1.3.4.1:** pirry answered on 2026-12-29 that the N64
core's source comes "soon", and asked to keep the "pirry" tag in its name (we
do). When it is out: check that it matches v1.5.1, then add it to the source
bundle, LICENSING and THIRD-PARTY.

**v1.3.4.3 is prepared, not published** (decision 115; m21zc's rootfs, commit
`59ce088`): every recent user issue but #17. The battery screen for boards that
the charger starts (#11/#19, confirmed by the reporter on 2026-12-29 with the
test package; but he then found 89 % before and after 45 min
switched off on the charger: open, his `battery-history.log` asked for); SDL3 ports under
the volume bar (#16, confirmed); save files hidden from the lists (#11); Design
Capacity follows the setting (#15); Fn+Start lets a port's script end by itself;
`muos-scrappy tether` adds `usb0` to Scrappy's list (#18, seen only as an edited
file: a phone is for T3). Waits for round 40 and the hold below, then the user
publishes with `build/release/publish-v1.3.4.3.sh`.

**On hold by the user (2026-12-29):** v1.3.4.3 isn't published until #19's charging
while switched off is understood. The reporter's logs: it charges, but the % does
not follow (hardware-findings "Charging while switched off"). R35S test still to
do: about 70 %, charger in, shut down, 45 min, on; then read
`MUOS/log/battery-history.log`.

**#17 test:** test128 starts with rkbin's DDR **v2.12** since 2026-12-29
(`t2-ddr.sh`; `restore` puts v1.10 back). T2 passed: 1 GB, 0 errors in 714 MB over
the three memory clocks (as v1.10, same speed), 6 restarts, 3 sleep cycles, NES,
N64, PS1, PSP; on 4.4 672 MB and a sleep cycle. The user's cold
start passed, and so did the reporter's package (`port/packaging/issue-17-ddr` ->
`dist/more-memory-test.zip`, for a spare card): from v1.10 it wrote v2.12,
restarted, 720 MB without errors. To be posted in #17 by the user. If it works
there: the DDR goes into the images' start-up area, which neither `muos-update`
nor the app's Update writes (only a new install).

**Next (decision 115):** the test for #17 (a newer DDR blob: the R35S first, with
the user there, then the reporter); then **2612 Supernova**, which starts with a
plan in Plan mode at high effort (decision 116: enter Plan mode and remind the
user to set the effort). Issues opened during Supernova wait for its release.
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
  the console and runs **m21zc** since 2026-12-29 (installed with
  `muos-update` from m21zb, as users do; m21zb's p2 is in
  `MUOS/trial/p2-previous.img`; the card was reflashed 2026-12-20, p3 restored from
  `build/m21/backup/test128-p3-20261219`): main = 5.10 `Image-6bb2dce1c8ce`,
  DTB `panel0-5346aacd6365`; previous = 4.4 `Image-c00fe5926868`.
- **original32 holds the public image** (v1.3.4.2 since 2026-12-28, exFAT;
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
| `dist/firmware/test128-m21zc.img.zst` (raw `9565a825…`, p2 `eeda401d…`; `build/m3a/test128-m21zc.p2.img`) | m21zb + the v1.3.4.3 hotfix (Current phase) | on test128 since 2026-12-29 (trial-root T2, then `muos-update`); round 40 open |
| `dist/firmware/test128-m21zb.img.zst` (raw `6b40433d…`, p2 `8184119f…`; `build/m3a/test128-m21zb.p2.img`) | m21za + the v1.3.4.2 hotfix (Current phase) | on test128 2026-12-28 to 29; round 39 passed: **recovery since 2026-12-28** |
| `dist/firmware/test128-m21za.img.zst` (raw `4c15338e…`, p2 `c3c83325…`; `build/m3a/test128-m21za.p2.img`) | m21z + the N64 core's border crop off, the left stick as the D-pad | on test128 since 2026-12-27 (trial-root T2, then write-p2); round 36 passed; recovery until m21zb |
| `dist/firmware/test128-m21z.img.zst` (raw `b08d605b…`, p2 `ac516b5e…`; `build/m3a/test128-m21z.p2.img`) | m21y + Vulkan cores in Pickles and Mupen64Plus-pirry as the N64 default | on test128 since 2026-12-26 (trial-root T2, then write-p2, 4.4 as a trial boot); round 35 passed; recovery until m21za |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.3.4.2 public | on GitHub (v1.3.4.2 = latest, 2026-12-28); local files and source zips deleted | T3 ok |

`port/packaging/storage-retention.json`: 5 of 5 versions (M2, m21z, m21za,
m21zb, m21zc; m21z goes next). `build/release` keeps the notes and publish scripts of v1.3.1.1 to
v1.3.4.2 as templates; Portuguese notes in `docs/releases/`.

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

**Round 40 (v1.3.4.3, before publishing): open.** 1 and 2 on test128 (m21zc), 3 on
original32 with the public update files:
1. Scrappy over a phone: take the Wi-Fi adapter out, plug the phone in, turn on USB
   tethering; Aplicativos → Scrappy (it installs itself first): no "Network not
   connected", artwork downloads.
2. A port (Hoopervania or Power Bomberman): play a little, Fn+Start: back to the
   menu in 2-3 s; open it again: the progress is there.
3. original32: copy `MustardOS-R36S-port-v1.3.4.3.p2.img.gz` and `.p2.img.sha256` from
   `dist/firmware` to `MUOS/update` (the app offers only published versions),
   Aplicativos → Ferramentas de sistema → Instalar atualização do sistema; then
   a game, a port and the game lists (no save files in them).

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
