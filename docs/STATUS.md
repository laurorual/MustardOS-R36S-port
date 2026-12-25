# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones and T3 rounds: [milestones.md](milestones.md) (M1–M7
in [archive/](archive/milestones-m1-m7.md)); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M22 done; **v1.3.1 published**
2026-12-20 (Fn stand-in, wired network settings, phone tethering, Wi-Fi
power save, combo-dongle Bluetooth without Wi-Fi; issues #1–#4 answered
the same day; local release files deleted, on GitHub).
**v1.3.1.1 (hotfix) published 2026-12-21** (issues #3 and #6 answered and
closed, #7 asked to test the built-in RTL8723DU driver); local release
files deleted. **m21q is the recovery image** since 2026-12-24 (m21p before it)
(round 28 passed; m21o before).
Current milestone: **M21 (P2)**: 5.10 requalification; its release
v1.3.1 is out; left: the field update on original32 (round 22 items
5–6), the backup stall, the exFAT Bluetooth copy-back nit.
**P3 (v1.3.2), decision 93's order plus DavCast, done to T2 2026-12-23:**
- **YabaSanshiro-pirry** (Saturn) built from source, the Saturn default
  (S91 `p3-pirry`): Sonic R title 60/60 against 32–39/60, race 36–60/60 on
  a hot console; auto save state; dArkOSen's build stays selectable.
- **DavStation** (PS1) built from source, an option
  (`ext-davstation`): CTR 8-kart race 100 % on Vulkan 1x and 2x; resume
  state, Fn menu, volume bar; without a PS1 BIOS pcsx_rearmed runs.
- **Mupen64Plus** with dArkOSen's flags: no gain (DK64 55.0 against
  54.5–55.1 VI/s); the shipped build stays.
- **DavCast** (Dreamcast) built from the public snapshot with our own PGO
  profile, an option (`ext-davcast`, Vulkan): Crazy Taxi race 58–82 %,
  Power Stone 2 intro 88–97 %; Flycast 2022 (~78 % against ~63 % in Crazy
  Taxi's demo) stays the default. Fixed on the way, in Flycast v2.7 too:
  digital L2/R2 did nothing; Fn+Start could cut the auto state; the face
  buttons went by label (A right), now by position (A bottom). The user
  (T3): 2022 slightly faster but its sound skips, DavCast's slows instead.
- **DSperate** (NDS) built from source with our own PGO profile, an option
  (`ext-dsperate`): Mario Kart DS race 50-60 fps against DraStic's 38-40,
  but twice the CPU, and slower in Zelda; DraStic stays the default.
  Battery saves shared both ways, save states not.
- **arqGBA** (GBA), an option: 60 fps at the CPU cost of gpSP; gpSP
  stays the default. **arqN64** measured, not adopted (slower than Rice).
Benches: emulator-survey. DavPSP (decision 91) is the PSP default since
m21l. **Decision 95's list is done (rounds 27 and 28 passed). v1.3.2 was published 2026-12-23 with
`build/release/publish-v1.3.2.sh`.**

**Dav v1.0.0: done to T2 2026-12-24, round 31 (T3 queue) pending (user, 2026-12-24; decision 99).** The official
repositories github.com/djparentx/{Davcast,DavStation,DavPSP} are public.
1. DavPSP: the port already ships the official v1.0.0 (`e6e36db7`; only
   the README changed after it). Nothing to do.
2. DavCast v1.0.0 (`4b55f997`) over the snapshot: patches rebased, own PGO
   profile (theirs needs GCC 14), folders and states shared with Flycast
   v2.7; A/B against the snapshot and Flycast 2022.
3. DavStation v1.0.0 (`269e2b65`) over the snapshot, with OpenBIOS built from
   source (`build-openbios.sh`): it runs without a BIOS file; A/B in CTR.
4. Defaults (decision 100): DC → DavCast, PSX → DavStation (S91 migrations
   `p3-davcast`, `p3-davstation`; per-game choices stay). The libretro
   cores' memory cards are copied when the new emulator has none in use.
5. Licences, source bundle, texts, image m21t (m21r before round 29, m21s before round 30), trial-root T2, write-p2.
Tests: T1 ELF deps; T2 A/B, resume, sleep, volume bar, quit, old states and
settings. T3: one short round (Dreamcast, PS1 with and without a BIOS).

## Device and bench

- **The R35S is the only bench device** (decision 78; the clone unit is
  gone: clone models get DTB-level checks only). Panel 0, DT model
  "R36S-V12 2023-08-18 Panel 0"; test128 is in
  the console and runs **m21t** since 2026-12-24 (write-p2 over m21s, which is
  kept in `MUOS/trial/p2-previous.img`; the card was reflashed 2026-12-20, p3 restored from
  `build/m21/backup/test128-p3-20261219`): main = 5.10 `Image-81ec4dd51147`,
  DTB `panel0-5346aacd6365`; p1 also holds 4.4 `Image-c00fe5926868`
  (the M24 Panfrost trial kernel is gone with the reflash; its
  `MUOS/kernel` files are back from the backup); previous = 4.4
  `Image-c00fe5926868`.
  A promote of a trial with main's own files had copied main into
  previous (lost the 4.4 fallback); fixed in `muos-boot-slot` (keeps
  previous; T2 2026-12-17, in m19b).
- **p3 dev state:** `MUOS/init` (user_init 1): `00-trial-kmods.sh`,
  `50-t2-headphone.sh`, `52-pf-mesa.sh` (acts on `-pf` kernels only),
  `zz-trial-guard.sh` (`51-t3-psp-vk.sh.off`); `MUOS/kernel`: `glmark2/`,
  `mesa/` (Mesa 24.0.9 + libmali.so.1 shim), `lib/modules/5.10.252-DavOS-pf`;
  `MUOS/trial`: `p2-previous.img` (above); PortMaster
  and Hoopervania (32-bit GLES, `ROMS/Ports`) installed; `MUOS/t2`:
  `gow.ppst` (God of War state for `T2_PSP_STATE`), `ctr-race.sav`
  (DavStation resume state, 8-kart start), `sonicr-race.yss` (pirry auto
  state), `davcast/ct-race.state` (Crazy Taxi race start, DavCast and
  Flycast v2.7), `panvk.env`. ROMs for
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
| `dist/firmware/test128-m21t.img.zst` (raw `0d3c1c8b…`, p2 `9109595f…`; `build/m3a/test128-m21t.p2.img`) | m21q + DavCast and DavStation v1.0.0 as the Dreamcast and PS1 defaults, OpenBIOS, memory cards copied from the cores, the fixes of rounds 29 and 30 (GPU-blended level bar, WirePlumber restart); **v1.3.3 candidate** | on test128 since 2026-12-24 (trial-root T2, then write-p2) |
| `dist/firmware/test128-m21q.img.zst` (raw `94fd601c…`, p2 `7342cff1…`; `build/m3a/test128-m21q.p2.img`) | m21p + updates that lose no card space, `muos-reclaim-space`; the rootfs of **v1.3.2.1** | on test128 2026-12-24 (trial root, then write-p2; normal start OK); its public p2 on original32, all checks OK; **recovery since 2026-12-24** |
| `dist/firmware/test128-m21p.img.zst` (raw `a2951cd8…`, p2 `d22f32c0…`; `build/m3a/test128-m21p.p2.img`) | m21o + DraStic's left stick as the d-pad, DSperate without the lid pulse after a sleep; **v1.3.2 candidate** | on the R35S since 2026-12-23 (trial-root T2: stick in four directions, volume bar, DSperate answers the first press after a sleep, NES 60.01, root ro; then write-p2); round 28 passed; recovery 2026-12-23 to 24 |
| `dist/firmware/test128-m21o.img.zst` (raw `f620bc2c…`, p2 `d7e02f09…`; `build/m3a/test128-m21o.p2.img`) | m21n + DSperate (NDS option), arqGBA (GBA option), Dreamcast face buttons by position | on the R35S since 2026-12-23 (trial-root T2: DSperate sleep/wake with sound and buttons back, quit 0.4 s, auto state resumed; DraStic resume 3/3; arqGBA resume, 60 fps in a level on schedutil; DavPSP with the volume bar; NES 60.00; root ro; then write-p2); round 27 passed; recovery for part of 2026-12-23; its p2 in `MUOS/trial/p2-previous.img` |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.3.2.1 public | on GitHub (v1.3.2.1 = latest, 2026-12-24); local files and source zips deleted | T3 ok |

`storage-retention.json`: 5/5 (M2, m21o, m21p, m21q, m21t; m21o goes when m21t is promoted; m21s retired 2026-12-24, never promoted; m21r retired 2026-12-24, never promoted; m21n retired 2026-12-24; m21m, m21l, m21j and m21i retired 2026-12-23, m21k 2026-12-22; m21g and the v1.3.1.1 public files retired 2026-12-21; m19f, m21h-firstboot and the
v1.3.1 public files retired 2026-12-20). `build/release`: notes and
publish scripts of v1.3.1.1 (templates) and v1.3.2 (Portuguese notes in
`docs/releases/`).

## Open problems

- **WirePlumber ends by itself** ~20 s after the menu comes up (m20b, m21s;
  no message): cause unknown. `muos-headphone` starts it again (from m21t on);
  its log line "is gone" in `MUOS/log/system/headphone.log` counts the cases. If it
  ends inside a standalone, sound returns only when the game is closed.
- **Wi-Fi driver oops at shutdown** (twice in the reboots of 2026-12-24,
  5.10, both from m21s; `MUOS/log/pstore`): 8821cu's `RTW_CMD_THREAD` runs the
  Bluetooth coexistence timer (`_rtw_read8/16`) after `rtw_dev_shutdown`
  deinitialised the hardware without stopping that thread. Panic, so a power-off can end in a restart. Not in p2 or
  p3 data so far. Idea: take the link down and unload 8821cu in
  `S41muos-network stop`; to do before v1.3.3's public image.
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
- **Untested in the menu:** Direct Link, Proxy Settings, static
  addresses. USB Function: MTP and ADB stable on 4.4 (the user,
  2026-12-05 and later; confirmed 2026-12-20), not yet tested on 5.10.
- **Hardware:** the R35S headphone jack contact (deprioritized); DDR
  devfreq not synced to the VOP.
- **Trial root:** p3 can't be unmounted at shutdown while it runs.
- **p2 space:** solved in m19d (decision 86): the cores and standalone
  emulators are gzip squashfs packs, 336 MB free (m19c: 26.5 MB).
- **Root rw at runtime: fixed in M21 (m21a + S75bluetooth fix).** Cause:
  S76 starts S75bluetooth.sh in the background before S89 mounts p3, so
  its pairing store (`MUOS/port/bluetooth.img`) was made in p2's empty
  `/userdata` and loop-mounted rw: the loop driver held p2 open for write
  and S85's remount ro failed (EBUSY, no process fd; it raced, so a boot
  could still go ro). The store now waits for p3 on /userdata. Device
  T2 (m21a p2, fix installed by hand, the stale p2 file removed): 3/3
  boots "root: ro", Bluetooth ready, store bound from p3. In the image
  from m21b.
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
- **First-boot clock: fixed in M21 (frontend 0020, in the image from
  m21c).** Upstream's Timezone screen sets 2026-01-01 and writes the RTC
  on a factory-reset boot; the port keeps a clock already past
  2026-12-01 (the RK817 RTC holds time while off). T3: a first boot.
- One unexplained clean reboot during the m22g trial-root T2 (at a God
  of War quit; not repeated).

- **CTR (pcsx_rearmed, HLE BIOS) on the R35S** (round 15 T3, 15 s
  windows): 7–12 % missed vsyncs with or without a shader (core 16–18 ms,
  p95 25–29 ms; the core is already threaded); CRT Dreams adds ~1 ms of
  core time and most audio underruns (+150–250 per window vs ~3 without).
  Not a v1.2.1 regression; next: real BIOS on the test card, the core's
  `gpu_thread_rendering` mode, audio queue under a shader.

## Decisions for the user

None open.

- Answered recently: 100 (DavCast and DavStation become the defaults), 101 (no
  weekly watch, no arqPSX), 85 (PSP: manual states only, quick quit), 86 (p2
  space: cores and emulators packed), 82 (P3: keep the current emulators; DavOS's R36S
  emulators first when released), 83 (menu governor: the menu alone on
  interactive, done in m19c), 84 (libmali stays; Mesa 25.x not tested),
  81 (4.4 stays switchable, no new 4.4 work), 77 (P2 = DavOS-5.10 with
  Vulkan), 79 (5.10 the default, 4.4 an option).

## T3 queue

**Round 29 (m21r):** done 2026-12-24, 7 items play; three findings fixed in
m21s (milestones "Dav v1.0.0"). It ran on OpenGL by accident, so:

**Round 30 (m21s):** done 2026-12-24, 3/3 OK; one finding (PS1 slowed down
while the bar showed) and the silent menu are fixed in m21t.

**Round 31 (m21t):**
1. In the main menu, move around: the navigation sounds play.
2. Explorar → PSX → Tekken 3, in a fight (Start leaves the pause): change the
   volume and the brightness (Fn+volume): no slowdown, both bars look as before.
Clean result: m21t becomes recovery, m21o is retired, v1.3.3 is prepared.

**v1.3.2.1 (hotfix, user request 2026-12-23) is published** (2026-12-24, by
the user; 9 assets checked against the local files, which are deleted). Updates up to
v1.3.2 (published 2026-12-23) lose 1 GiB per update on exFAT cards:
`rootfs.img` was deleted while it was the running root. original32 had
lost 3072 MB; repaired over SSH (user OK), all files intact.
- `muos-update`: deletes it at the next start, asks for 1.8 / 1.3 GB
  (public cards), removes what failed updates left (T1 stubs).
- `muos-reclaim-space` (S89, once per exFAT card; FAT32: the 1 GiB
  `FSCKnnnn.REC`): T2 OK on test128 (simulated cards).
- `port/packaging/free-update-space.sh` (release asset, for v1.2.0 to
  v1.3.2, through `MUOS/init`): **T2 on original32 (v1.3.1.1, exFAT) OK**: a
  recreated 100 MB loss came back, files identical. First try hit "busy"
  (an orphaned `sleep 20` of the battery service holds a log): it now waits.
  FAT32 path not tested on a card.
- **Image test128-m21q** (p2 `7342cff1...`; dev, on test128 through the
  trial root, then write-p2): T2 `t2-reclaim-space.sh` (exFAT, FAT32) and
  `t2-reclaim-boot.sh` OK, NES 59.97. The first m21q build had S89 at 230 s,
  over `muos-run-bounded`'s 120 s maximum (exit 125: the card would not
  have been mounted on a normal start); caught on the trial root, fixed,
  checked by the post-build script now.
- **Public v1.3.2.1** built from the same rootfs (p2 `cd2c3fa5...`), checks
  and hashes OK. **Field update on original32 OK** (2026-12-24, v1.3.1.1 to
  v1.3.2.1 through Install Firmware Update, public p2): free space 5289 MB
  before and after (no loss), rootfs.img gone at the next start, all 95
  save/state files identical, no failed service, NES 60 fps with sound
  running, one sleep/wake in a game, Wi-Fi back.

**Next after "Dav v1.0.0" (above):** the P3 to-do in the roadmap (Pocket
Native).

**Round 28 (m21p):** 2/2 OK 2026-12-23: DraStic's left stick as the d-pad,
DSperate's controls right after a sleep. m21p promoted.

**Round 27 (m21o; NDS, GBA, Dreamcast buttons):** 10/10 OK 2026-12-23
(milestones "P3"), no DraStic crash. DraStic stays the NDS default
(the user: faster; one glitch in Mario Kart's course intro that DSperate
does not have). Both findings fixed in m21p.

**Round 26 (m21n; Saturn, PS1, Dreamcast):** 12/12 OK 2026-12-23
(milestones "P3"), round 25's item 6 included. m21n promoted, m21j retired.
Open for the next round: face buttons in DavCast and Flycast v2.7 (A =
the bottom button, as on a Dreamcast pad; fixed after the round, T2 OK).

**Round 25 (m21l, DavPSP):** done 2026-12-23 (all OK, item 6 in
round 26). m21l promoted to recovery, m21i retired.

**Round 24 (v1.3.1.1, m21i on the R35S):**
Results 2026-12-21: 1 and 3 OK. 2 (forget and join a network) can't be
tested on a developer image (its private Wi-Fi config is not in the menu):
on the public image. 4: Bluetooth audio, game and sleep OK, but a headset
that reconnected after the wake (at the game's exit, by design) had no
sound until reconnected by hand; in a longer sleep it did not reconnect at
all. Causes and fix: hardware-findings "Bluetooth after a sleep". On the
user's request the dongle now comes back **during the game**
(`muos-game-wake`, Wi-Fi and Bluetooth). User retest OK 2026-12-21, but
23 s to the sound; now 8-11 s (fixed waits gone, settle 2.5 s, Bluetooth
services on CPU3; NES 0-4 slow frames per wake). 5: original32 already runs v1.3.1; it
takes the hotfix when the rest is OK.
Released as a **hotfix, v1.3.1.1** (user, 2026-12-21; v1.3.1's updater
orders it); the user approved it 2026-12-21, with original32's update
(item 5) and the forget/join test (item 2) on the published version.
T2 of m21i (trial root, 2026-12-21): NES 60.0, PSP 14.3 (Vulkan, frame
skip 1), sleep 2/2, liveness rxmoving, 8723du/8188eu/r8188eu/8723bu/8821au/
8812au load+unload, detection (4 misses are the 4.4 names), root ro.

Rounds 16–21 (M19, v1.3.0): done (milestones.md M19). Round 22 (M21,
on m21c, 2026-12-19): items 1–4 OK (both of the user's TP-Link dongles
on 5.10, Archer T4U included, connect and answer SSH; Bluetooth pairing
kept after a reboot; sleep/wake). Items 5–6 (original32 field update)
deferred by the user to the next release (it will carry the tethering
and Fn stand-in work), done then on that release.
Round 23 results (m21e, 2026-12-19): 1–3 OK (Fn stand-in: hold Select,
L3, R3 in menu and game), 6–8 OK (unplug, row order/icon/dimming, Power
Saving off/on). 4 failed (phone plugged in at power-on: ether ran at
~3 s, before S91, the menu kept wlan0); fixed in m21g (ether waits for
S91), the user's retest on m21g OK (connected when the menu loaded).
5 failed (static save "storage full or read only" = upstream's
all-four-fields check with DNS empty); fixed in m21g (address + subnet
required, the right toast, fields prefilled from the lease, the type
alone counts as a change; Save row without the IP the user took for
its name), retest on m21g OK (2026-12-19, also the Save row). Items 9–10 (field update on original32): on the v1.3.1 release. Battery note: the phone charges from the
console over OTG (~0.9 A at boot, 24 → 9 % in ~12 min).
Release v1.3.1 (2026-12-19): public image built from the m21g tree
(7d9322a after the install-loop fix; public checks pass; p2 vs m21g: identity, release name,
shadow, factory_reset, build, S75bluetooth.sh), notes `build/release/v1.3.1-notes.md`,
pt-BR `docs/releases/v1.3.1.pt-BR.md`, `build/release/publish-v1.3.1.sh`
(the user runs it after the T3). First release T3 failed at item 1: the
first boot's Install looped (p3 busy: S76 Bluetooth mounted its store on
p3 during S89's apply when a Bluetooth adapter was present). Fixed in
a36cb4b (S75bluetooth waits for S91's ready file); T2 on the first-boot
image test128-m21h-firstboot with the c820 dongle: pre PASS, install
exfat PASS, Bluetooth ready after. Public image rebuilt from that tree.
Release T3 (sent on Telegram, 9 items):
first boot, Wi-Fi and row order, Power Saving row, Fn stand-in, online
update check, NES/PSP, sleep, tethering at power-on, shutdown. Result
2026-12-19: 9/9 OK; item 2 noted the c820's Bluetooth appeared only
after a Wi-Fi network was saved (the dongle stays in CD-ROM mode 1a2b
until the radio's switch). Fixed in 5c6b713 (the worker's idle paths and
hotplug with Wi-Fi off do the switch without the Wi-Fi driver); T2 on the
user's public card (bind mounts, Wi-Fi off, RTC-woken sleep): Bluetooth
ready 6 s after the wake, also by the worker path alone; Wi-Fi back on
without a USB reset. Public image rebuilt at 141f758 (raw `ef07b468…`, p2 `daabf44e…`; worker and hotplug checked in its p2); the user's T3 of
that fix (a new card without a saved network: Bluetooth row usable) and
then publish. **Result 2026-12-20: OK** (the user reflashed the public
image on test128: Bluetooth available from the first boot). Logs by
password SSH (port 22): v1.3.1, 5.10, root ro, p3 exFAT, hci0 up, the
store loop-mounted from p3, no new dmesg errors, watchdog quiet. Minor:
Install's copy-back logged `cp: can't create directory
MUOS/port/bluetooth/<MAC>` (a ':' on exFAT; the pre-install adapter dir,
no pairings lost; bluetoothd recreates it): cosmetic, fix later. FAQ
added (`FAQ.md`, `docs/FAQ.pt-BR.md`, linked from both READMEs).
Published 2026-12-20 by the user's script; issues #1–#4 answered (PR #5 open: the user's call). Field update
on original32 (v1.2.1, 2026-12-20): Check for Online Update failed with
"Download failed: update …: need 2.8 GB free on the card (have 2767 MB)"
(33 MB short; the user read it as no network). For the next release:
`muos-update short fetch|stage` (thresholds in one place, a partial
download counted) and both tasks stop first with a translated "Not
enough free space on the card. Free up at least: N MB" (T0 shellcheck,
T1 fake df and stubbed task). The user freed space; the download ran.
Then the
field update on original32 (round 22 items 5–6). test128's test data
backed up first (one tar per folder, 82 folders, 4.1 GB,
`build/m21/backup/test128-p3-20261219/`, restore onto m21g after the T3).
Item 1 came back during that backup: a single 4 GB tar over SSH stalled
at 1.5 GB for minutes and recovered alone (no reboot, no watchdog
rebind); per folder, ROMS/PSP (the largest) stalled twice and passed on
the third try. Investigate after the release (the watchdog's gateway
ARP check apparently still passes during such a stall).
Round 23 (M21, now on m21g; the phone over the OTG adapter, the Wi-Fi
dongle elsewhere or unplugged):
1. Configurações → Geral → Substituto do botão Fn = Segurar Select. In a
   menu list, hold Select ~0.5 s: acts as Fn (the row's help opens);
   a quick Select tap still does Select's job.
2. In a game (any core): hold Select alone → the in-game menu as with
   Fn; Select+Start and other Select combos still work as before.
3. The same row = L3, then R3: that stick click acts as Fn (menu and
   game); back to Desativado: Fn and L3/R3 are normal again.
4. Phone tethering from a clean boot: power on with the phone plugged
   in, USB tethering on → status-bar network icon within ~30 s;
   Conectividade → Rede cabeada shows the IP.
5. Conectividade → Rede cabeada → Estático with the same IP, subnet,
   gateway and DNS the phone gave (Network info or the row's value) →
   Salvar: still online (theme list in Personalização opens); back to
   DHCP → Salvar: online again.
6. Unplug the phone: Rede cabeada = Não conectado; plug the Wi-Fi dongle
   back: Wi-Fi connects, status icon on.
7. Conectividade: order Wi-Fi, Rede Wi-Fi, Bluetooth, Rede cabeada…;
   Rede cabeada shows a cable/port icon, is dimmed and does nothing on A
   without the phone/adapter, and opens with it plugged in.
8. Conectividade → Configurações de rede → Economia de energia (first
   row): Desativado → B → Salvar: Wi-Fi reconnects within ~30 s; reopen
   shows Desativado; back to Ativado the same way.
9–10. The original32 field update (round 22 items 5–6) on the release
   build.

## Last milestone: M19 — DavOS-5.10 with Vulkan, v1.3.0 (published 2026-12-18)

Plan and items: roadmap.md "M19"; steps, T3 rounds 16–21: milestones.md
M19. Test data: `build/logs/m19`, `build/logs/m24`, `build/m19/out`
(kernel), `build/m24/{out,mesa,glmark2}`. GitHub issues #1–#3 wait for
the reporters (local triage: `docs/issues.md`).

## Current milestone: M21 — 5.10 requalification (started 2026-12-18)

Goal: close what v1.3.0's move to 5.10 left open, so 5.10 holds on every
model and adapter the port lists. Items:
1. Wi-Fi stall on a long upload from the device (3 GB over SSH,
   2026-12-18): reproduce with a bulk-transfer T2 both ways, find the
   cause (8821cu on 5.10, power save, USB, the worker's liveness check),
   fix, T2.
2. kbase "Failed to map memory on GPU": count dmesg warnings and errors
   in the T2 game/sleep suites; a soak (menu, games, sleeps) to measure
   how often it happens; trace the caller if it comes back.
3. USB Wi-Fi driver matrix on 5.10: every module the worker can pick
   loads and unloads, its firmware files ship (`modinfo -F firmware`), the
   README's chips map to a module by USB ID.
4. Model DTBs on 5.10: re-check all 49 against 5.10's drivers (compatible
   strings, regulators, the `/muos-adc-keys` node vs 4.4's key map) with a
   T1 script kept in the repo.
5. Sleep on 5.10: suspend draw over a long sleep (5.10 only, decision
   81), wake by the
   power key and RTC; the charger path in sleep.
6. The field update path: the user's original32 (v1.2.1 public, 4.4) takes
   Check for Online Update to v1.3.0 (the user's own action): the kernel
   trial promotes 5.10, games/saves/settings stay (T3; SSH read-only
   checks if its SSH is on).
7. Leftovers from the M19 findings: the menu stall during SFTP copies
   (dirty limits: measured, default kept), Root rw at runtime (found:
   the Bluetooth store; fixed), docs.
8. Issues #1–#4 as answers arrive (#4: item 12). #3: the V30's r8188eu is wext-only
   (fix 404c775; T2 on the R35S: 8821CU still ready in 5 s); in this
   release. 2026-12-20 (v1.3.1): it scans and joins a phone hotspot, but
   the reporter's WPA3/WPA2 router drops it 0.1 s after each
   association (works on dArkOSen: vendor 8188eu, cfg80211). 5.10 now
   builds the vendor driver too (`extra/8188eu.ko`, aircrack-ng
   rtl8188eus; wifi_pref prefers it) and `network-last.log` gets a
   masked `== wpa` section; T0/T1 done. T2 (2026-12-20, test128
   reflashed with m21g, p3 data restored from the 12-19 backup with
   `tar -k`): `8188eu.ko` loads from /tmp with no unknown symbols and
   unloads cleanly, the 8821CU stays up; on the device the chip's alias
   resolves to r8188eu and 8188eu, and wifi_pref picks 8188eu; the
   `== wpa` section written by a real shutdown (new S89muos-data
   bind-mounted, reverted by the reboot) with BSSID/SSID/profile masked;
   8821CU ready 19 s after the reboot. p3 restore: 82/82 folders. Next image carries both. The reporter was asked to
   test 4.4 (has the vendor 8188eu) to confirm the driver as the cause.
   #4 confirmed by the reporter (closed).
   2026-12-21: on 4.4 (vendor 8188eu) the same 0.13 s drop, so not the
   driver alone; plus our bug: with the V30 DTB on 4.4 dwc2 is USB bus 3
   and the USB watchdog (fixed `1-1`) rebound it every ~38 s. Fixed in
   `muos-usb-watchdog` and `muos-usb-role` (dwc2's own bus; T0, T1 fake
   sysfs for bus 3, T2 on the R35S: finds 1-1, no rebinds). Next lead:
   Power Saving off: no change (2026-12-21 log). Cause found (T1): both
   kernels' 8188eu drivers are wext-only and hide the router's RSNXE, so
   wpa_supplicant drops the handshake itself (hardware-findings "WPA2/WPA3
   routers"). Test package `dist/issue3-wifi-test.zip` (decision 89,
   `build-issue3-package.sh`): T2 on the R35S (normal boot, Wi-Fi already
   up, truncated copy, other firmware version, log, removal); the V30
   result decides. Next image: the same patch is in
   `port/patches/phase4-graphics/wpa_supplicant`, build it with
   `GOAL="wpa_supplicant-dirclean"`.
   Issue #6 (Dipen425, R36H, v1.3.1): Fn substitute, tethering and the
   online update confirmed; bug: on Configuration → General page 2 every
   row opened the next row's screen (the Fn row had no entry in the
   menu table). Fixed: frontend patch 0024 (T0 build; T2 on the R35S:
   reproduced with the v1.3.1 library, then Date and Time, Device
   Lights (unavailable notice) and Input Remap open the right screens;
   release libmuxmod pinned, `c914b288…`).
   Issue #3 (2026-12-21, their package test): the RSNXE fix is confirmed
   on the V30; left: DHCP took ~90 s and downloads are slow, with power
   save on. Power Saving off: the same (ruled out). Test package 2
   (`dist/issue3-wifi-test2.zip`, T2 passed on the R35S) swaps the staging
   r8188eu for Realtek's 8188eu, which the next image already prefers, and
   logs signal, loss and speed. **Confirmed on the V30**: address in 3 s,
   0 % loss, 3-6 MB/s. Both fixes are in the tree for the next image.
   Issue #7 (Dipen425, RTL8723DU 0bda:d723): Bluetooth works, no Wi-Fi
   driver. Next version (user's OK 2026-12-21): lwfinger/rtl8723du
   `ae03b086` as `extra/8723du.ko` (in the v1.3.1.1 candidate). Test package
   `dist/issue7-wifi-test.zip` for v1.3.1 (`build-issue7-package.sh`, T2 passed
   without the chip); the reporter tests.
9. Menu without a Fn button (decision 87, issue #1): Settings → General
   gets "Fn Button Substitute" (frontend 0009): Off / Hold Select / L3 /
   R3. Done in muinput (patch 0017 on the core source, built with the
   image's muos-core: `GOAL=muos-core-dirclean`): Select held 0.4 s alone
   becomes BTN_MODE while held (a tap or a Select combo stays Select);
   L3/R3 = that button is BTN_MODE. Every consumer (menu, muhotkey,
   RetroArch, standalones) reads the virtual pad, so all see Fn. Setting
   file config/settings/hotkey/fn_substitute, re-read every second. T2
   (injected presses, `t2-fn-substitute.log`; the row saved from the menu;
   held Select opened a row's help): PASS.
11. Wired network settings (user request 2026-12-19): Connectivity gets a
   "Wired Network" row under Wi-Fi Network (frontend 0001; value: the
   wired IP or not connected; the ethernet glyph) that opens upstream's
   wired editor (frontend 0022: muxnetprofile's wired_mode, until now
   only for ethernet devices): DHCP/Static, address, subnet, gateway,
   DNS, Save. Stored apart from Wi-Fi (config/network/wired_*); `ether`
   honours it, `ether apply` re-applies on Save. T2: editor screens,
   back focus, static 10.77.0.5/24 on a bridge stand-in then DHCP again,
   apply without a wire refused, Wi-Fi untouched: PASS. Wire + static is
   T3.
12. Issue #4 / PR #5 (decision 88): power save off by default for the
   RTL8821CU 0bda:c811, a Power Saving row first in Connectivity →
   Network Settings (frontend 0023; settings/network/power_save, missing
   = the dongle's default from the worker; a change runs `worker
   power-save` = radio off/on), c811 in the warm-reboot reset. Also:
   Wired Network dimmed and closed without a wired interface, Bluetooth
   dimmed while not ready and moved below Wi-Fi Network (frontend 0001).
   T2 (R35S, bind mounts): order, dimming with a bridge stand-in and a
   faked Bluetooth state, A refused on dim rows; power save off → 8821cu
   0/0, Wi-Fi back; on → 1/1; c811 default shown as Desativado, nothing
   written without a change; power_save_args for c811/c820/88x2bu/mt7601u.
10. Phone USB tethering (issue #2): done 2026-12-19 by T2 with the
   user's hands (POCO X7 Pro, RNDIS, phone on Wi-Fi): three fixes,
   8cb9c1f (udev ran `ether` without PATH: no udhcpc; usb0 reported
   through `ether-operstate`, the device config follows the wire when
   Wi-Fi is down) and b20694e (frontend 0021: the menu re-reads
   iface/state). Final run: status icon on, theme list, a theme
   downloaded and applied. Left: the issue reply; m21d image T2.
Tests: T0 shellcheck; T1 scripts (drivers, DTBs); T2 bulk transfer,
soak, sleep; expected T3: item 6 and any fix that touches the menu.

Progress (logs: `build/logs/m21`):
- Item 1: the stall did not come back: `t2-bulk-transfer.sh` up 4×1 GB
  (11–15 MB/s) and down, 3 p3 tars of 3.8 GB (charger, and on battery
  with the screen on, 90→84 %) all finished. The real gap was that
  nothing reacted for ~9 min: `muos-usb-watchdog` took any rise of
  `rx_packets` as alive, and that counter includes the LAN's broadcasts
  (the 8821cu's `multicast` count stays 0), which still arrive with a
  stuck send path. Fixed: every check now needs an ARP answer from the
  gateway, two silent checks → rebind. T2 `t2-wifi-liveness.sh` rxmoving
  (new; counter rising, gateway silent) and silent PASS; a dry-run
  watchdog checking every 4 s through 2 GB up + 2 GB down: 133/133
  answered, no false alarm. In the image from m21a.
- Item 3: 8821au and 8723bu (patched) built for 5.10, load/unload on the
  device; 8812au/8821au/r8188eu/rtl8188fu in the worker's list; AR9271/
  AR7010 open firmware ships (experimental). Left: the m21a image T2,
  the Archer T4U (8812AU) in the T3 list.
- Item 4: `t1-dtb-510.py` (baseline: Panel 0's live DT from
  `/sys/firmware/fdt`; the 5.10 Image and shipped modules): 36/36 model
  DTBs (the 13 others are U-Boot control DTBs) have no unbound compatible,
  no supply on a disabled/unserved node, beyond Panel 0's; the 13 rk_keys
  models carry both volume keys in /muos-adc-keys; the V30's
  `rockchip,uboot-charge` is U-Boot's. Negative checks (an M10-era DTB
  without adc-keys, an empty kernel) fail as they should. Done.
- Item 2: `t2-soak.sh` on m19f (5.10), 2 runs (the second with
  `--only games,psx,n64` after restoring test ROMs; the CTR race state was
  lost with the reflash, so PSX ran from boot): NES, SNES, GBA, MD, 32X,
  PCE, PSX 10 min each at 59.89–59.95 min fps; MK64 (Rice) 10 min, 61.8
  VI/s, autosave on Fn+Start; sleep 5/5 in a game and 5/5 in the menu;
  **0 kbase/Mali warning lines** in either run. 32X touched 85 °C (the
  test's limit = the 85 °C passive trip) in one sample, 81.9 °C the next
  minute, fps unchanged (M7 on 4.4: 83 °C max). Battery 76 → 20 % over
  the two runs (~2 h 50 of play and sleeps). The field warning stays a
  one-off; closed unless it comes back. 2026-12-19, m21d trial root: one
  burst of 14 "Failed to map memory on GPU" within 70 ms at the first
  NES launch after boot (t2-nes-fps.sh, 59.99 fps, no visible effect); a
  second launch and the PSP run added none. m21e: the same 14 lines at
  the first launch after boot (134 s): reproducible, once per boot.
  Next: trace which allocation (first GLES context of muxretro?).
- Item 5: a 1-h sleep on battery (m21b, 5.10, deep, RTC wake): ~21 mA
  asleep (`charge_now` −25.1 mAh over 3630 s, ~4 of it awake); resumed,
  Wi-Fi/SSH back (the test's backlight check failed only because the
  backlight had been set to 0 by hand; the resume restores the configured
  value). Wake by RTC: T2 every cycle; by the power key and the charger
  path in sleep: T3 (round 22).
- First-boot clock (an M22 leftover): upstream's Timezone screen reset the
  RTC to 2026-01-01 on a factory-reset boot; frontend 0020 keeps a clock
  past 2026-12-01. In m21c.
- Image **test128-m21a** (`92ac776`, p2 `c7826a91…`): trial-root T2
  (NES 59.95, PSP 15.0 swaps/s, sleep 2/2, liveness c2h + rxmoving with
  the S97 watchdog, 8723bu/8821au/8812au/rtl8188fu/r8188eu/ath9k_htc
  load+unload, ath9k_htc firmware present, `t1-wifi-matrix.sh` clean);
  written to p2 2026-12-18 (previous p2 `c5d1a00f…` = m19f in
  MUOS/trial/p2-previous.img). The S75bluetooth fix is on the device by
  hand; m21b will carry it.
- Image **test128-m21b** (`19599a8`, p2 `35adc62d…`; m21a + the
  Bluetooth store fix): trial-root T2 (NES, PSP 15.0, sleep 2/2, modules,
  root ro, Bluetooth ready with the store on p3; liveness rxmoving PASS
  after the trial guard fell back once: its single 6-min check hit the
  test's rebind, now it retries 120 s); written to p2 2026-12-18, first
  boot "root: ro". m21a retired (m21b supersedes it).
- Image **test128-m21c** (`c897c06`, p2 `a109a7a6…`; m21b + frontend
  0020): trial-root T2 (NES 59.95, PSP 15.0 swaps/s, sleep 2/2, liveness
  rxmoving PASS, 8723bu/8821au/8812au/ath9k_htc load+unload, root ro,
  Bluetooth ready, store on p3, the menu up); written to p2 2026-12-19
  (old p2 = m21b in p2-previous), boots "root: ro", Wi-Fi up. m21b
  retired. Round 22 runs on m21c.
