# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones and T3 rounds: [milestones.md](milestones.md) (M1–M7
in [archive/](archive/milestones-m1-m7.md)); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M22 done; **v1.2.1 published**
2026-12-02 (Scrappy, threaded core run, audio fixes; round 15 T3 clean;
the R35S's public card updated online from v1.2.0 and verified over SSH).
**m22k is the recovery image** (v1.2.1 is a public build: no developer
SSH, so it is not a recovery image).
Current milestone: **M19 (P2)**: DavOS-5.10 with Vulkan (decision 77).

## Device and bench

- **The R35S is the only bench device** (decision 78; the clone unit is
  gone: clone models get DTB-level checks only). Panel 0, DT model
  "R36S-V12 2023-08-18 Panel 0"; test128 in slot 1, **reflashed with
  m22k 2026-12-16** (fresh p3), main kernel `Image-c00fe5926868`
  (4.4, patch 0015), main DTB `panel0-5346aacd6365`; battery capacity
  learned 2434 mAh (before the reflash). p1 also holds the 5.10 trial
  Image `Image-ecba124b3b28` (50 MB free).
- **M19 state on test128 (p3):** `MUOS/kernel` (5.10 modules, libmali
  g29p1, `vulkan/`: loader, vulkaninfo, ICD json, SDL2 with Vulkan,
  `ppsspp-vk.env`; `ppsspp-vk/`), `MUOS/init` (user_init 1):
  `00-trial-kmods.sh`, `zz-trial-guard.sh`, `50-t2-headphone.sh` (runs
  `MUOS/t2/muos-headphone` in place of p2's until the image has it).
  Each 5.10 boot is a one-shot trial (`muos-boot-slot install-trial`;
  the next reboot is 4.4). ROMs for T2: NES, GBA ROWE, MD Sonic 2, SNES
  DKC, PSX CTR, N64 SM64, DC Power Stone 2, PSP God of War; BIOS in
  `MUOS/bios`. `MUOS/PPSSPP/.../ppsspp.ini` has `iShowStatusFlags = 6`
  (fps + speed overlay).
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
| **`dist/firmware/test128-m22k.img.zst`** (raw `dd8897c1…`, p2 `f44c01c7…`; `build/m3a/test128-m22k.p2.img`) | v1.2.0: m22j + the Power rows per LED hardware | **recovery since 2026-12-01** (round 14 clean; m22i retired); on the R35S |
| `dist/firmware/test128-m22j.img.zst` (raw `dfc48571…`, p2 `e1c656cf…`) | m22i + the centre LED (muos-led, Power rows, kernel 0015) | the R35S's p2-previous; the user found Off/Both meaningless on the R35S |
| `dist/firmware/MustardOS-R36S-port-v1.2.1.img.zst` (public build; raw `dff02fba…`, p2 `e870f121…`) | v1.2.0 + the v1.2.1 items below | round 15 T3 clean; **published** (the .img.xz, p2 update assets and source zips are on GitHub only) |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.2.1 public | on GitHub (v1.2.1 = latest, 2026-12-02, 8 assets checked); local files and source zips deleted | T3 ok |

`storage-retention.json`: 4/5 (M2, m22j, m22k, v1.2.1; v1.2.0.1 retired, renamed). `build/release`: notes
and publish script of v1.2.1 (template; Portuguese notes in
`docs/releases/`).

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
  addresses; ADB on a PC (MTP works: the user copied a game from a PC,
  reported 2026-12-05).
- **Hardware:** the R35S headphone jack contact (deprioritized); DDR
  devfreq not synced to the VOP.
- **Trial root:** p3 can't be unmounted at shutdown while it runs.
- **p2 space:** 1 GiB, ~84 MB free (~66 MB usable after the update
  reserve).
- **5.10 trial:** idle draw +33 mA vs 4.4 (more time at 1296 MHz, twice
  the system CPU time; not traced yet).
- **Root rw at runtime (confirmed on m22i, 2026-12-01):** S85 logs
  "root: stays rw (busy)" every boot, so p2 is rw all along (it let
  PPSSPP 2021 fill p2). A later `mount -o remount,ro /` also fails
  (EBUSY) with no process holding a root file for write, no shared
  writable mapping, no deleted-open file, no loop/swap on p2 (checked:
  fds, maps, losetup); the two `muos-cores` bind mounts of `/` are rw.
  Also on the R35S (m22j). Still busy with S99 (UI), S98, S97, S95 and the
  `muos-cores` binds stopped/undone (2026-12-01). Left: S91, S90, S89,
  S77 gadget, S76/S40 Bluetooth (bluetoothd writes /var/lib/bluetooth on
  p2 before S76 mounts the loop over it), S50 crond, S41 network (cuts
  SSH: test from a user-init script or at S85 with a boot log).
- **THIRD-PARTY generator:** `third-party.sh` lags the hand-edited M20
  lines of THIRD-PARTY.txt; bring it up to date before regenerating.
- **Bluetooth controllers:** Player 2 until chosen for Port 1 (Pickles);
  turning Wi-Fi back on reconnects them (the combo dongle's USB reset).
- **Menu stalls during an SFTP copy** (round 14, the public image on the
  R35S): ~3 MB/s to exFAT, CPU 60–89 % idle, iowait ~25 %; dirty 16 % /
  background 4 % (upstream's Danger defaults). Known issue; smaller
  dirty limits could shorten the stalls (to measure after v1.2.0).
- **First-boot clock:** the public card's first boot ran at 2026-01-01
  until NTP stepped it 335 days at 22:30 (RTC written then); check
  whether muxinstall's date screen sets the RTC from its default.
- One unexplained clean reboot during the m22g trial-root T2 (at a God
  of War quit; not repeated).

- **CTR (pcsx_rearmed, HLE BIOS) on the R35S** (round 15 T3, 15 s
  windows): 7–12 % missed vsyncs with or without a shader (core 16–18 ms,
  p95 25–29 ms; the core is already threaded); CRT Dreams adds ~1 ms of
  core time and most audio underruns (+150–250 per window vs ~3 without).
  Not a v1.2.1 regression; next: real BIOS on the test card, the core's
  `gpu_thread_rendering` mode, audio queue under a shader.

## Decisions for the user

- **How 5.10 reaches users (M19 item 5).** Recommendation: **an opt-in
  "Kernel 5.10 (experimental)" beside 4.4**: the 5.10 Image on p1
  (17.7 MB; p1 has room), a "5.10 pack" (modules 14 MB, libmali g29p1
  60 MB, Vulkan loader, SDL2 and PPSSPP with Vulkan, ~80 MB) installed to
  p3 by Task Toolkit → Extras from a release asset, a Danger setting
  that boots 5.10 through the trial record (automatic fallback to 4.4)
  and promotes it when it came up; on 5.10 the PSP runs PPSSPP 1.20.4
  Vulkan. p2 gets only the small hooks (its ~66 MB usable can't hold
  libmali + modules without squeezing later updates). Alternatives:
  ship it all on p2 (no download, p2 nearly full), or wait for M21 and
  switch everyone at once.
- Which [emulator-survey.md](emulator-survey.md) items go into P3
  (decision 53, after P2).
- Answered recently: 77 (P2 = DavOS-5.10 with Vulkan), 78 (bench = the
  R35S only).

## T3 queue

**Round 16 (M19, the 5.10 trial on the R35S; test128).** The console is
booted in 5.10 now: a reboot or power-off goes back to 4.4 (say so and
the agent re-arms it); suspend is fine. Do item 9 last.

1. Main menu: colours, brightness steps (Fn + Vol), no flicker or haze.
2. Menu Principal → Informações → Teste de botões: every button, both
   sticks, Vol +/−, the Power key shown.
3. Speaker sound (menu sounds; then in a game); Vol +/− change it.
4. Power key short press: suspends; again: image and sound come back
   (menu and in a game).
5. Menu Principal → Conteúdo → PSP → God of War - Chains of Olympus:
   runs on PPSSPP 1.20.4 **Vulkan**; the counter at the top right reads
   ~30/60 (~100 %); picture correct (sky, effects, no corruption) into
   the first fight; Fn → pause menu works; Fn + Start quits to the menu.
6. Conteúdo → SNES → Donkey Kong Country and Conteúdo → N64 → Super Mario
   64: smooth, with sound; quit back to the menu.
7. Conteúdo → DC → Power Stone 2: starts (intro, a fight), report the
   smoothness.
8. Charger plugged in with the console on: the battery icon shows
   charging; the centre LED (no 5.10 charge-LED patch yet: report what it
   does); unplug: back to battery.
9. Menu Principal → Desligar: powers off cleanly; the next power-on is
   4.4 (normal).

## Last milestone: M22 — rg351v clones, v1.2.0 (published 2026-12-02)

Plan, items and T3 rounds 10–14: milestones.md M22. Left over: the clone
onto m22k when it is back on SSH (it runs m22i + hand-deployed LED files
+ kernel 0015).

## Current milestone: M19 (P2): DavOS-5.10 with Vulkan (decision 77)

Plan and progress: roadmap.md "M19" (items 1–4 done to T2; 5 waits for
the decision above; 6 open; 7 = T3 round 16). Commits e024304, 236eeba,
0325288 and the docs commit. Test data: `build/logs/m19`, `build/m19/out`
(kernel), `build/m19/libmali-next`, `build/m19/vulkan`, `build/m19/sdl2-vk`,
`build/m8/ppsspp-vk`. Next without the decision: item 6 (idle +33 mA,
charger/gauge over a charge, Flycast/N64/NDS on Vulkan), then the image
side of item 5 that every option needs (SDL2 with Vulkan in the image,
`muos-ppsspp` picking the backend per kernel, the 5.10 model DTB check).
