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
  "R36S-V12 2023-08-18 Panel 0"; test128 in slot 1 runs **m19b** (p2
  `539e7df3…`, written 2026-12-17; m19a in `MUOS/trial/p2-previous.img`): main = 5.10 `Image-81ec4dd51147`,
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
  `MUOS/trial`: `rootfs.img` (m19b), `p2-previous.img` (m19a); `MUOS/t2`:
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
| `dist/firmware/test128-m19b.img.zst` (raw `d40685bb…`, p2 `539e7df3…`; `build/m3a/test128-m19b.p2.img`) | m19a + promote keeps previous + the fake-sleep power key on 5.10 | **on the R35S** (trial-root T2: sleep 2 cycles, PSP Vulkan 13.9 fps); T3 round 18 pending |
| `dist/firmware/test128-m19a.img.zst` (raw `e621728a…`, p2 `b1ad572b…`; `build/m3a/test128-m19a.p2.img`) | M19 item 5: 5.10 the default kernel, 4.4 optional (decision 79) | the R35S's p2-previous |
| **`dist/firmware/test128-m22k.img.zst`** (raw `dd8897c1…`, p2 `f44c01c7…`; `build/m3a/test128-m22k.p2.img`) | v1.2.0: m22j + the Power rows per LED hardware | **recovery since 2026-12-01** (round 14 clean; m22i retired); on the R35S |
| `dist/firmware/MustardOS-R36S-port-v1.2.1.img.zst` (public build; raw `dff02fba…`, p2 `e870f121…`) | v1.2.0 + the v1.2.1 items below | round 15 T3 clean; **published** (the .img.xz, p2 update assets and source zips are on GitHub only) |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.2.1 public | on GitHub (v1.2.1 = latest, 2026-12-02, 8 assets checked); local files and source zips deleted | T3 ok |

`storage-retention.json`: 5/5 (M2, m22k, v1.2.1, m19a, m19b; m22j retired 2026-12-17). `build/release`: notes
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
- **5.10 menu idle +33 mA vs 4.4:** traced to schedutil (hardware-findings
  "Menu idle on 5.10"); interactive saves ~38 mA; decision below.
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

- Which [emulator-survey.md](emulator-survey.md) items go into P3
  (decision 53, after P2).
- **Menu governor on 5.10** (M19 item 6): schedutil costs ~38 mA in the
  idle menu (359 vs 321 mA with interactive). A menu-only switch does not
  stick (upstream frontend restores the device default). Options: (a)
  the device default on 5.10 becomes interactive: menu and content
  without its own governor (apps, ports); systems with a core.gov keep
  theirs; (b) a frontend patch so the menu alone uses interactive; (c)
  keep schedutil. Recommendation: (b), (a) as a quicker interim.
- **M24 round 2?** Panfrost + Mesa 24.0.9 lost to libmali (PSP GLES
  −18 %, no PanVK display). Recommendation: keep libmali; try Mesa 25.x
  (needs an LLVM/libclc build, ~several GB of build/) only if you want
  the Vulkan-on-Mesa path explored.
- Answered recently: 81 (4.4 stays switchable, no new 4.4 work), 77 (P2 = DavOS-5.10 with Vulkan), 78 (bench = the
  R35S only), 79 (5.10 becomes the default once its T3 is OK, 4.4 an
  option), 80 (after 5.10: measure Panfrost or another GPU driver
  against g29p1, roadmap M24).

## T3 queue

Round 16 (2026-12-16): 1–4 and 6–8 OK; item 5 (PSP slow, no volume bar
over Vulkan) and the sounds handled in M19 (milestones.md M19).
Round 17 (2026-12-16/17): all OK. 1 (PSP 1.12.3 Vulkan, bar, states),
2 (pause menu), 4 (power-off → 4.4), 3 (battery on 5.10 with 0006:
98 % off the charger, 90 % after 15 min of N64, 90 % after 10 min of
suspend, then 89 % and falling; no jump at wake). Decision 79 applies:
5.10 becomes the default.

Round 18 (m19b, ready 2026-12-17; the R35S on 5.10, menu in pt-BR):
1. Configuração → Ferramentas de sistema → Trocar kernel → confirm:
   restarts into 4.4 (the task prompt shows), menu works; run it again:
   back on 5.10.
2. On the charger: short Power → screen off (fake sleep); Power again →
   wakes to the same screen (5.10 used to stay asleep).
3. Wi-Fi with each dongle you have on 5.10 (8821cu known good; 88x2bu,
   8812au, rtl8188fu are new on 5.10): connects, SSH/Scrappy reachable.
4. PSP God of War (default Vulkan): plays, volume bar shows, save state
   on exit / load on start.
5. A 32-bit GLES port (PortMaster): starts and plays.
6. Menu navigation (Explorar Conteúdo, Configuração): as responsive as
   before (input for the menu-governor decision).

## Last milestone: M22 — rg351v clones, v1.2.0 (published 2026-12-02)

Plan, items and T3 rounds 10–14: milestones.md M22. Left over: the clone
onto m22k when it is back on SSH (it runs m22i + hand-deployed LED files
+ kernel 0015).

## Current milestone: M19 (P2): DavOS-5.10 with Vulkan (decision 77)

Plan and progress: roadmap.md "M19" (items 1–4 done to T2; 5 = 5.10 as
the default, decision 79: done to T2, image m19a on the bench p2, main =
5.10, commit affa4ef; image m19b on the bench; 6: the idle +33 mA traced, its fix waits on the
menu-governor decision; 7 = T3 round 17 done). M24 round 1 (Panfrost)
done to T2 on 2026-12-17 (roadmap M24: libmali stays). Test data:
`build/logs/m19`, `build/logs/m24`, `build/m19/out` (kernel),
`build/m24/{out,mesa,glmark2}`. Next: T3 round 18 on m19b (T3
queue), the rest of item 6 (charger/gauge over a full
charge, muhotkey on `rk805 pwrkey`, Flycast/N64/NDS on Vulkan), then
M21. (m19b fixed `muos-suspend`'s fake sleep: it matched only 4.4's
`rk8xx_pwrkey`, so sleeping on the charger under 5.10 never woke.)
