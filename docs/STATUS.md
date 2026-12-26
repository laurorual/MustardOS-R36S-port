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
**v1.3.3 is the latest release** (2026-12-25), **m21u the recovery image**
(round 32 passed).

**Done 2026-12-26 (m21w, unattended; milestones "jokubasver's emulators"):**
his PPSSPP 2.0.2 and Flycast v2.7 are the PSP and Dreamcast defaults
(decision 103), the menu comes up ~6 s sooner, Pocket Native runs. For
**v1.3.4**, after round 33: public image, notes, publish script (not started).

**Next step:** the user's round 33 (below), then the rest of Pocket Native
and "Faster boot" (loader and kernel: the user present), or what the user
picks from emulator-survey "What else is worth porting".

**In parallel: the installer app** (decision 105, roadmap; repository
`/var/home/lauro/dev/MustardOS-R36S-installer`, local only so far). Done
2026-12-26: the engine (12 tests, and v1.3.2.1/v1.3.3 on cards as files:
install, update, way back, 37 models = select-model.sh), the Linux card
access and the window, as an AppImage (opens on this PC, NVIDIA + Wayland).
Not run yet: the Linux access on a real block device
(`scripts/test-linux-card.sh`, asks for the user's password) and any real
card. Next: Windows access, then Android. The card tests with the user come
after round 33; they put a public image on test128 (no SSH), then the
developer image goes back.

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
  the console and runs **m21w** since 2026-12-26 (write-p2; m21u's p2 is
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
  `panvk.env`; `ROMS/Ports/Pocket Native` (Super Mario 3D Land). ROMs for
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
| `dist/firmware/test128-m21w.img.zst` (raw `f82cb897…`, p2 `c3587077…`; `build/m3a/test128-m21w.p2.img`) | m21u + jokubasver's PPSSPP 2.0.2 and Flycast v2.7 as defaults, faster boot, a cache folder and governor fixes for ports | on test128 since 2026-12-26 (trial-root T2, then write-p2); round 33 pending |
| `dist/firmware/test128-m21u.img.zst` (raw `b26c837a…`, p2 `c6111270…`; `build/m3a/test128-m21u.p2.img`) | m21t + Realtek Wi-Fi drivers that stop their command thread at shutdown (5.10), DavStation messages at half size; the rootfs of **v1.3.3** | on test128 2026-12-24 to 12-26; round 32 passed; **recovery since 2026-12-25** |
| `dist/firmware/test128-m21t.img.zst` (raw `0d3c1c8b…`, p2 `9109595f…`; `build/m3a/test128-m21t.p2.img`) | m21q + DavCast and DavStation v1.0.0 as the Dreamcast and PS1 defaults, OpenBIOS, memory cards copied from the cores, the fixes of rounds 29 and 30 (GPU-blended level bar, WirePlumber restart) | on test128 since 2026-12-24 (trial-root T2, then write-p2); round 31 passed; recovery until 2026-12-25 |
| `dist/firmware/test128-m21q.img.zst` (raw `94fd601c…`, p2 `7342cff1…`; `build/m3a/test128-m21q.p2.img`) | m21p + updates that lose no card space, `muos-reclaim-space`; the rootfs of **v1.3.2.1** | on test128 2026-12-24 (trial root, then write-p2; normal start OK); its public p2 on original32, all checks OK; recovery for part of 2026-12-24 |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.3.3 public | on GitHub (v1.3.3 = latest, 2026-12-25); local files and source zips deleted | T3 ok |

`port/packaging/storage-retention.json`: 5 of 5 versions (M2, m21q, m21t,
m21u, m21w; m21q goes when m21w is promoted). `build/release` keeps the notes and publish scripts of v1.3.1.1 to
v1.3.3 as templates; Portuguese notes in `docs/releases/`.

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

The latest answered: 105 (the installer app), 104 (no battery calibration app
in the system), 103 (jokubasver's builds are the defaults).

## T3 queue

Round 33 (m21w, on test128). Menu names in Portuguese (BR).
1. Turn the console on: the menu shows about 17 s after the button (before:
   ~23 s), with its sound and the right volume.
2. Explore → PSP → God of War: plays smoothly in a fight; sound without
   crackling; Fn opens PPSSPP's menu; the volume keys show the bar; Fn+Start goes back.
3. Same game, a save state you had in DavPSP: Fn → load state, slot 1.
4. Explore → Dreamcast → Sonic Adventure 2 or Power Stone 2: smooth, sound OK,
   triggers (L2/R2) work, the memory card has your saves.
5. Explore → Dreamcast → X on a game → Opções de conteúdo → Núcleo do conteúdo:
   DavCast is still in the list and starts (the same in PSP with DavPSP).
6. Explore → Ports → Pocket Native → Super Mario 3D Land: opens in ~12 s;
   sound by ear; A and B are swapped (known: the physical B confirms); Fn tap
   opens its menu; Fn+Start quits.
7. Sleep (power button) and wake inside a PSP game and in Super Mario 3D Land.

Earlier rounds and results: [milestones.md](milestones.md).
