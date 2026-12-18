# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones and T3 rounds: [milestones.md](milestones.md) (M1–M7
in [archive/](archive/milestones-m1-m7.md)); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M22 done; **v1.3.0 published**
2026-12-18 (5.10 kernel with Vulkan as default, 4.4 switchable; Wi-Fi
fixes for issues #2/#3; round 21 T3 10/10 on the public card; local
release files deleted, on GitHub).
**m19f is the recovery image** since 2026-12-18 (round 21: the public
v1.3.0 from the same tree passed T3; m19d retired).
Current milestone: **M19 (P2)**: DavOS-5.10 with Vulkan (decision 77).

## Device and bench

- **The R35S is the only bench device** (decision 78; the clone unit is
  gone: clone models get DTB-level checks only). Panel 0, DT model
  "R36S-V12 2023-08-18 Panel 0"; test128 in slot 1 runs **m19f** (p2
  `bc762da9…`, written 2026-12-18; m19e in `MUOS/trial/p2-previous.img`): main = 5.10 `Image-81ec4dd51147`,
  DTB `panel0-5346aacd6365`; p1 also holds 4.4 `Image-c00fe5926868`
  and the M24 Panfrost trial (`Image-dc67460efdac`,
  `panel0-00d29e54b11f.dtb`); previous = 4.4 `Image-c00fe5926868`.
  A promote of a trial with main's own files had copied main into
  previous (lost the 4.4 fallback); fixed in `muos-boot-slot` (keeps
  previous; T2 2026-12-17, in m19b).
- **p3 dev state:** `MUOS/init` (user_init 1): `00-trial-kmods.sh`,
  `50-t2-headphone.sh`, `52-pf-mesa.sh` (acts on `-pf` kernels only),
  `zz-trial-guard.sh` (`51-t3-psp-vk.sh.off`); `MUOS/kernel`: `glmark2/`,
  `mesa/` (Mesa 24.0.9 + libmali.so.1 shim), `lib/modules/5.10.252-DavOS-pf`;
  `MUOS/trial`: empty since the m19f reflash (the p2 images are in `build/m3a`); PortMaster
  and Hoopervania (32-bit GLES, `ROMS/Ports`) installed; `MUOS/t2`:
  `gow.ppst` (God of War state for `T2_PSP_STATE`), `panvk.env`. ROMs for
  T2: NES, GBA ROWE, MD Sonic 2, SNES DKC, PSX CTR, N64 SM64, DC Power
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
| `dist/firmware/test128-m19e.img.zst` (raw `cc609468…`, p2 `1999e7cb…`; `build/m3a/test128-m19e.p2.img`) | m19d + the 5.10 cut-off guard (muos-lowbattery below 3300 mV, empty splash at a kernel cut-off), the power key found by name (frontend 0019) | **recovery since 2026-12-18**, on the R35S (trial-root T2 2026-12-17, 5.10: NES 60 fps, PSP, Flycast, Hoopervania, sleep 2/2; write-p2 verified, sleep 1/1 on p2); discharge T3 OK |
| `dist/firmware/test128-m19d.img.zst` (raw `b1f29528…`, p2 `025f313c…`; `build/m3a/test128-m19d.p2.img`) | m19c + round 19 fixes: PSP quick quit, no states on quit (decision 85), Cave Story entry once per card, cores and emulators in gzip squashfs packs (decision 86: p2 336 MB free) | recovery 2026-12-17 until m19e (trial-root T2: NES, PSP quit 0.9 s, Hoopervania, Flycast, sleep 2/2; on p2: 4.4 NES and PSP); round 20 items 1–4 OK |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.2.1 public | on GitHub (v1.2.1 = latest, 2026-12-02, 8 assets checked); local files and source zips deleted | T3 ok |

`storage-retention.json`: 4/5 (M2, m19c, m19d, m19e; m22k, m19b and the local v1.2.1 image retired 2026-12-17). `build/release`: notes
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
- **p2 space:** solved in m19d (decision 86): the cores and standalone
  emulators are gzip squashfs packs, 336 MB free (m19c: 26.5 MB).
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

- None open.
- Answered recently: 85 (PSP: manual states only, quick quit), 86 (p2
  space: cores and emulators packed), 82 (P3: keep the current emulators; DavOS's R36S
  emulators first when released), 83 (menu governor: the menu alone on
  interactive, done in m19c), 84 (libmali stays; Mesa 25.x not tested),
  81 (4.4 stays switchable, no new 4.4 work), 77 (P2 = DavOS-5.10 with
  Vulkan), 79 (5.10 the default, 4.4 an option).

## T3 queue

Rounds 16 and 17 (2026-12-16/17): done (milestones.md M19).
Round 18 (m19b, 2026-12-17): 2 and 6 OK; 1 OK but the title's arrow
showed as a box; 3 (how to try SSH), 4 (no PSP save on quit /
auto-load), 5 (no 32-bit port to try): all fixed in m19c (milestones.md
M19), with the menu governor (decision 83).

Round 19 (m19c, 2026-12-17): 1, 3, 4, 5 OK; 2 (PSP quit too slow with
the state) and Cave Story coming back after deletion: fixed in m19d
(milestones.md M19), with p2 space (decision 86).

Round 20 (m19d, 2026-12-17): 1 (PSP quick quit), 2 (Cave Story stays
deleted), 3 (games from the packs: first start a little slower than
estimated, acceptable), 4 (Núcleos) OK; 5 (battery cycle) done
2026-12-17: charge 9 → 100 % "Full" in 3 h 57 on 5.10, no jump, no fix
needed (milestones.md M19; logger stopped). The discharge ended at 10% shown:
the 5.10 kernel's own cut-off at 3.3 V under the Flycast load (user: no
button pressed); fixed for m19e by a voltage guard in muos-lowbattery
and the "battery empty" splash on a kernel cut-off (hardware-findings
"5.10 cut-off"). The m19e discharge (2026-12-18, menu at ~0.5 A):
muos-lowbattery powered off cleanly at 4 % shown, 3296 mV, after the
splash (user saw it); m19e promoted to recovery, m19c retired.

Open (2026-12-18, m19f on 5.10): a 3 GB SSH upload from the device
(tar of p3) stalled Wi-Fi twice: once for ~1 min, then the device
stayed off the network for ~10 min until a menu shutdown; the worker
logged nothing after "ready" (no loss seen) and the USB watchdog did
not act. To reproduce with a bulk-upload T2 in the next milestone.

Round 21 (v1.3.0 public on test128, 2026-12-18, user present): the
public image flashed on test128; after the publish test128 was reflashed
with m19f and its p3 test data restored over SSH (MUOS + ports from a
temporary backup, ROMs from `port/roms`; sha256-checked; backup deleted;
T2 after: NES 59.98 fps, sleep 2/2, no kbase warnings); checklist in the
release report (first boot, Wi-Fi IP in the menu, kernel, NES, PSP
Vulkan + bar, sleep, battery, online update check): **all 10 OK**
(battery 36 % → 33 % shown over the test, boots again normally). SSH
check after: v1.3.0 on 5.10, exFAT p3 clean, Wi-Fi on wlan0, no crash
lines; 14 "mali: Failed to map memory on GPU" in one burst at 95 s, no
visible effect. Traced: the user's first game after boot, in the ~4 s
before the kernel's suspend entry (muxretro had saved; the game resumed
and ran on). The warning is kbase's `kbase_gpu_mmap` failure on a
non-SAME_VA allocation (`mali_kbase_mem_linux.c`): one allocation
returned to libmali as out of memory, no kernel fault. Not reproduced:
3 in-game sleeps on the running card, then a reboot + first game at
35 s + volume bar + sleep: 0 warnings (`build/logs/m19/gpu-map-repro*`).
Not a v1.3.0 change (same p2 tree as m19f and the 5.10 images of rounds
16–20). Next milestone: grep dmesg for it in the T2 suites. m19f promoted to recovery, m19d retired.
The user runs `build/release/publish-v1.3.0.sh`.

## Last milestone: M22 — rg351v clones, v1.2.0 (published 2026-12-02)

Plan, items and T3 rounds 10–14: milestones.md M22. Left over: the clone
onto m22k when it is back on SSH (it runs m22i + hand-deployed LED files
+ kernel 0015).

## Current milestone: M19 (P2): DavOS-5.10 with Vulkan (decision 77)

Plan and progress: roadmap.md "M19" (items 1–5 done to T2; 5.10 the
default since m19a; 6: the idle +33 mA fixed by the menu governor
(decision 83) and 32-bit GLES fixed (arm32 libmali g24p0), both in m19c;
7 = T3 rounds 17 and 18 done). M24 round 1 (Panfrost) done: libmali
stays (decision 84). Test data: `build/logs/m19`, `build/logs/m24`,
`build/m19/out` (kernel), `build/m24/{out,mesa,glmark2}`. Round 19 fixes in m19d (p2
space solved, decision 86). Battery cycle on 5.10 done
(round 20 item 5: charge clean, the cut-off fixed for m19e). muhotkey on
`rk805 pwrkey` done (frontend 0019: the power key found by name; T2
sleep 2/2 short press + 1 long press, pinned for m19e). m19e: the discharge
splash T3 OK, recovery since 2026-12-18. Next: M21. Vulkan for Flycast standalone
measured (+3–4 %, CPU-bound, not worth switching); YabaSanshiro/N64/NDS
have no Linux Vulkan backend (emulator-survey).
GitHub issue #3 (R36S-V30 built-in Wi-Fi, 2026-12-18): model DTB with
EHCI/OHCI on, the worker's old-scheme step, a wider `network-last.log`
(T0/T1 done; hardware-findings "Built-in Wi-Fi"); T2 2026-12-18 on
the R35S (new worker bind-mounted: Wi-Fi back in 5 s, no built-in step,
old_scheme_first N; the log's new sections); in the next image; the V30
owner's test decides (local triage: `docs/issues.md`).
GitHub issue #2 (8188fu dongle, no IP in the menu): the reporter's log
shows the lease on `p2p0`; worker fix (`wlan*` first, never `p2p*`),
T0/T1/T2 done (R35S, 8821CU: regression only). On 5.10 the worker never
loaded r8188eu (#3's chip) or rtl8188fu (#2's dongle): they sit outside
`drivers/net/wireless`; now named in `wifi_pref` (T2: aliases picked).
Both in the next image.
