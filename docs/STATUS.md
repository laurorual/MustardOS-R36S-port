# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones and T3 rounds: [milestones.md](milestones.md) (M1–M7
in [archive/](archive/milestones-m1-m7.md)); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M20 done; **v1.1.3 published
2026-11-30** (GitHub's latest). **Now: M22, v1.2.0 (rg351v clone
models, decision 69).** All items done to T3 (rounds 10–13, the last one
clean on 2026-12-01) except item 12, the clones' centre LED (decision
73). **m22i is the recovery image** and the v1.2.0 candidate; after the
LED item: a new image, zips, then the user publishes v1.2.0. Next
milestone: P2 (M19). Plan: roadmap.md.

## Device and bench

- **R35S** (Panel 0, DT model "R36S-V12 2023-08-18 Panel 0"): the bench
  device. Its card state is unknown since round 13 (the public v1.2.0 ran
  on it): check over SSH before using it. Last known dev state (test128,
  2026-11-30): p2 `test128-m22c`, kernel `Image-8ce580b6fbd5` (patch
  0014), main DTB `panel0-fe60c4625ecc` = uv-50-25 with LDO1 on; battery
  capacity learned 2434 mAh. Next dev update: m22i by trial root +
  write-p2.
- **The clone** (R36S-V12 2023-08-18 Variant 1 Panel 3 A, the user's
  second console, decision 70): **original32 being reflashed with
  test128-m22i** by the user (2026-12-01) for the LED T2; after its first
  start: model selected on the host, undervolt off, jack polarity learned
  again. Stock card untouched (read-only copy in `build/clone/stock/`).
  Only one of test128/original32 online at a time (same SSH host key).
- Wi-Fi dongle 0bda:c820 in the only USB-C port (a hub or an LED
  keyboard browns it out). `user_init` = 1 on the dev cards (trial
  guard `MUOS/init/zz-trial-guard.sh`), time zone −03.
- **test128 p3 (T2 data):** ROMs (also `port/roms/`), Wi-Fi profile
  `Home.ini`, six themes, BIOS (PSX, DC, Saturn, Sega CD, PCE CD),
  `MUOS/t2` (God of War and DC states), CTR state, ScummVM test game,
  Extras and Pyxel (milestones M20). original32 after the reflash: none
  yet (God of War, MK64, NSMB, Power Stone 2, SMB3 to copy back for T2).
- Access, identity, card layout: procedures.md.
- `build/a4c`: a sparse arkos4clone clone (scripts, clone DTBs). Host
  disk: storage.md.

## Images

Developer images are **private** (Wi-Fi PSK, SSH host key,
authorized_keys): never commit or share them. Flashing rewrites the whole
card, bootloader included (procedures.md).

| Image | Content | State |
|---|---|---|
| **`dist/firmware/test128-m22i.img.zst`** (raw `91529a85…`, p2 `dedf2a3f…`; `build/m3a/test128-m22i.p2.img`) | v1.2.0 candidate (M22 through PPSSPP patch 011) | **recovery since 2026-12-01** (round 13 clean) |
| `dist/firmware/test128-m22h.img.zst` (raw `ebcaef17…`, p2 `8b6fbece…`) | m22i without patch 011 | previous (God of War opening OOM) |
| `dist/firmware/MustardOS-R36S-port-v1.2.0.img.xz` + p2 update assets (raw `283d4d71…`, p2 `be010312…`) | public v1.2.0 candidate (m22i) | T3 ok (round 13); rebuilt after item 12 |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.1.3 public | on GitHub (v1.1.3 = latest); local files deleted | T3 ok |

`storage-retention.json`: 4/5 (M2, m22h, m22i, v1.2.0-public).
`build/release`: notes and publish scripts (v1.1.1–v1.2.0),
`v1.2.0-notes.md` (Portuguese in `docs/releases/v1.2.0.pt-BR.md`),
`publish-v1.2.0.sh` (commit `a4bd5e1`) and the v1.2.0 source zips
(1.9 + 1.1 GB). Item 12 means a new image, zips and commit in the
script.

## Open problems

- **Licences:** Exophase (DraStic) never answered; Hardkernel answered
  without a position (decision 47). LICENSING.md request log.
- **Wi-Fi:** warm-reboot H2C error (1 in 7); a real zombie dongle is
  unverified (watchdog tested with injected errors only).
- **Heavy systems:** held by heat, not the clock cap; best on battery.
  Saturn too heavy for Sonic R.
- **Audio:** occasional PipeWire sink stall (self-healed before each
  game, cause open); 200 % overdrive distorts (as upstream).
- **Panel 4 user (2026-11-26/27):** black screen and B lowering the
  volume on his console; the vfp-16 test build showed no picture; what he
  selected is unknown (hardware-findings "Panel 4 timing variants").
- **Untested in the menu:** Direct Link, Proxy Settings, static
  addresses; USB Function (MTP/ADB) on a PC.
- **Hardware:** the R35S headphone jack contact (deprioritized); DDR
  devfreq not synced to the VOP.
- **Trial root:** p3 can't be unmounted at shutdown while it runs.
- **p2 space:** 1 GiB, ~84 MB free.
- **Root rw at runtime (confirmed on m22i, 2026-12-01):** S85 logs
  "root: stays rw (busy)" every boot, so p2 is rw all along (it let
  PPSSPP 2021 fill p2). A later `mount -o remount,ro /` also fails
  (EBUSY) with no process holding a root file for write, no shared
  writable mapping, no deleted-open file, no loop/swap on p2 (checked:
  fds, maps, losetup); the two `muos-cores` bind mounts of `/` are rw.
  Next: test the remount with the binds/`muos-cores` undone, and S85's
  timing against S40bluetoothd (writes /var/lib/bluetooth on p2 before
  S76 mounts the loop over it).
- **THIRD-PARTY generator:** `third-party.sh` lags the hand-edited M20
  lines of THIRD-PARTY.txt; bring it up to date before regenerating.
- **Bluetooth controllers:** Player 2 until chosen for Port 1 (Pickles);
  turning Wi-Fi back on reconnects them (the combo dongle's USB reset).
- One unexplained clean reboot during the m22g trial-root T2 (at a God
  of War quit; not repeated).

## Decisions for the user

- Which [emulator-survey.md](emulator-survey.md) items go into P3
  (decision 53, after P2).
- Answered recently: 71 (N64 buttons as upstream), 72 (README and
  release notes layout), 73 (the clone LED before v1.2.0).

## T3 queue

Rounds up to 13 done (results in milestones.md). Next: the clone's
centre LED (item 12), with the user watching while the GPIOs switch.

## Current milestone: M22 — rg351v clones, v1.2.0

Plan and per-item results: milestones.md M22. Open:

12. **The clones' centre LED** (decision 73). dArkOSen has nothing for
    the clones; arkos4clone's kernel driver `leds-arkos4clone` reads a DT
    node `arkos4clone-leds` that all 14 of its clone DTBs (types 1 and 2,
    every panel) carry: red = GPIO0_C1 (17), blue = GPIO0_A0 (0), active
    high; red while charging or under a battery threshold, blue when full
    or above it. The port drives GPIO 77 (R35S) from `muos-lowbattery`,
    which does nothing on the clones. Next: T2 of GPIO 0/17 on the clone
    (the user watching), then `muos-lowbattery` per model, image m22j,
    T2, public v1.2.0 and zips. The LED lines of CHANGELOG, known-issues
    and the v1.2.0 notes (EN, pt-BR) change with it; also check S85 (root
    rw) on the clone.

Then: the user runs `build/release/publish-v1.2.0.sh`; the bench R35S
onto the new image when it is back on SSH.

## Next milestone: M19 (P2, started 2026-11-29, paused)

Plan and progress: roadmap.md "M19". Test data: `build/logs/m19`,
`build/m19/out`, `build/m19/libmali`.
