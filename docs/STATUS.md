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
**v1.3.4 is the latest release** (2026-12-26), **m21y the recovery image**
(round 34 passed).

**Now: N64 on Mupen64Plus-pirry in Pickles** (decision 109, milestones
"Mupen64Plus-pirry in Pickles"): done to T2 as **m21z**, on test128; round 35
(T3 queue) decides whether it becomes recovery and v1.3.5 (changelog written).
For the release: N64 in the READMEs' games and thanks rows, both languages
(pirrypirrypirry, beebono), and the licence question below.

**v1.3.4 published 2026-12-26** (m21y's rootfs; its 8 files compared with
GitHub's digests).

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

## Device and bench

- **The R35S is the only bench device** (decision 78; the clone unit is
  gone: clone models get DTB-level checks only). Panel 0, DT model
  "R36S-V12 2023-08-18 Panel 0"; test128 is in
  the console and runs **m21z** since 2026-12-26 (write-p2; m21y's p2 is
  in `MUOS/trial/p2-previous.img`; the card was reflashed 2026-12-20, p3 restored from
  `build/m21/backup/test128-p3-20261219`): main = 5.10 `Image-81ec4dd51147`,
  DTB `panel0-5346aacd6365`; p1 also holds 4.4 `Image-c00fe5926868`
  (the M24 Panfrost trial kernel is gone with the reflash; its
  `MUOS/kernel` files are back from the backup); previous = 4.4
  `Image-c00fe5926868`.
- **original32 holds the public image** (v1.3.2.1 since 2026-12-24, exFAT;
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
  keyboard browns it out). `user_init` = 1 on the dev cards (trial
  guard `MUOS/init/zz-trial-guard.sh`), time zone −03.
- Access, identity, card layout: procedures.md.
- `build/a4c`: a sparse arkos4clone clone (scripts, clone DTBs). Host
  disk: storage.md.

## Images

Developer images are **private** (Wi-Fi PSK, SSH host key,
authorized_keys): never commit or share them. Flashing rewrites the whole
card, bootloader included (procedures.md).

| Image | Content | State |
|---|---|---|
| `dist/firmware/test128-m21z.img.zst` (raw `b08d605b…`, p2 `ac516b5e…`; `build/m3a/test128-m21z.p2.img`) | m21y + Vulkan cores in Pickles and Mupen64Plus-pirry as the N64 default | on test128 since 2026-12-26 (trial-root T2, then write-p2, 4.4 as a trial boot); round 35 open |
| `dist/firmware/test128-m21y.img.zst` (raw `5871ae0e…`, p2 `abb7d23e…`; `build/m3a/test128-m21y.p2.img`) | m21x + `ROMS/3DS` listed as Nintendo 3DS | on test128 since 2026-12-26 (trial-root T2, then write-p2, 3DS checked after a normal start); **recovery since 2026-12-26** |
| `dist/firmware/test128-m21x.img.zst` (raw `22a7fea7…`, p2 `f42b9895…`; `build/m3a/test128-m21x.p2.img`) | m21w + 3DS games from `ROMS/3DS`, without Flycast 2022 and PPSSPP 1.12.3 | on test128 since 2026-12-26 (trial-root T2, then write-p2); round 34 passed |
| `dist/firmware/test128-m21w.img.zst` (raw `f82cb897…`, p2 `c3587077…`; `build/m3a/test128-m21w.p2.img`) | m21u + jokubasver's PPSSPP 2.0.2 and Flycast v2.7 as defaults, faster boot, a cache folder and governor fixes for ports | on test128 2026-12-26 (trial-root T2, then write-p2); round 33 passed; recovery until m21y |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.3.4 public | on GitHub (v1.3.4 = latest, 2026-12-26); local files and source zips deleted | T3 ok |

`port/packaging/storage-retention.json`: 5 of 5 versions (M2, m21w, m21x,
m21y, m21z; m21w goes next). `build/release` keeps the notes and publish scripts of v1.3.1.1 to
v1.3.4 as templates; Portuguese notes in `docs/releases/`.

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
2. **Before v1.3.5: the source of Mupen64Plus-pirry** (LICENSING): pirry's
   permission doesn't cover the GPL parts by others (Mupen64Plus, GLideN64), and
   the release has no source. Recommended: ask pirry for it on their GitHub
   (needs the user's OK); otherwise download the core on the console instead of
   shipping it, or ship it as it is and accept the risk.
3. **A second emulator in Pickles?** (emulator-survey "Moving the other
   standalones into Pickles"). Recommended: try Flycast as an experiment only;
   it replaces the standalone if it is as fast.

The latest answered: 109 (pirry's N64 core in Pickles), 107 (3DS in `ROMS/3DS`), 106 (Flycast 2022 and PPSSPP
1.12.3 out), 105 (the installer app).

## T3 queue

**Round 35, m21z (already on test128):**
1. Explorar conteúdo → Nintendo N64 → Super Mario 64: opens in a few seconds
   (the first time a little longer) and your file with 5 stars is there.
2. In the game: sound clean, left stick, A, B, Z = L2, R = R1, right stick =
   camera (C buttons).
3. Fn → Estado do jogo → Y (save), play on, Fn → Estado do jogo → A → Carregar:
   back at the saved point.
4. Fn+Start, open the game again: it goes on where it stopped.
5. GoldenEye 007, first level (Dam), a few minutes: smoother than before; no
   crash, sound without cuts most of the time.
6. Another heavy one for 10 minutes on battery (Donkey Kong 64, Majora's Mask):
   no crash, no sudden slowdown.
7. In a game, Power (sleep), wait a few seconds, Power: it goes on with sound.
8. X on Mario Kart 64 → Opções de conteúdo → Núcleo do conteúdo: the list has
   "Mupen64Plus - Pirry" and the standalone Rice, and the choice works.
9. One NES or SNES and one GBA game: as before.

Left over from round 34 (the user has no other 3DS game at hand):
10. Copy another 3DS game to `ROMS/3DS` and open it (Explorar conteúdo →
   Nintendo 3DS → the game): a progress window, then it opens by itself.

Earlier rounds and results: [milestones.md](milestones.md).
