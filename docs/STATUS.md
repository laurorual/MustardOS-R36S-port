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
  "R36S-V12 2023-08-18 Panel 0"; test128 in slot 1 runs **m19c** (p2
  `d5e8010b…`, written 2026-12-17; m19b with hand-deployed round-18 fixes
  in `MUOS/trial/p2-previous.img`): main = 5.10 `Image-81ec4dd51147`,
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
  `MUOS/trial`: `rootfs.img` (m19c), `p2-previous.img` (m19b); PortMaster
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
| `dist/firmware/test128-m19c.img.zst` (raw `659d26ce…`, p2 `d5e8010b…`; `build/m3a/test128-m19c.p2.img`) | m19b + round 18 fixes: PSP save on quit/auto-load, menu governor interactive (decision 83), arm32 libmali g24p0 (`mali32.sqfs`), "->" in Switch Kernel, root password on developer images | **on the R35S** (trial-root T2: Hoopervania, NES governor, PSP save on quit, sleep 2/2); T3 round 19 pending |
| `dist/firmware/test128-m19b.img.zst` (raw `d40685bb…`, p2 `539e7df3…`; `build/m3a/test128-m19b.p2.img`) | m19a + promote keeps previous + the fake-sleep power key on 5.10 | round 18 T3 (findings fixed in m19c); the R35S's p2-previous |
| **`dist/firmware/test128-m22k.img.zst`** (raw `dd8897c1…`, p2 `f44c01c7…`; `build/m3a/test128-m22k.p2.img`) | v1.2.0: m22j + the Power rows per LED hardware | **recovery since 2026-12-01** (round 14 clean; m22i retired) |
| `dist/firmware/MustardOS-R36S-port-v1.2.1.img.zst` (public build; raw `dff02fba…`, p2 `e870f121…`) | v1.2.0 + the v1.2.1 items below | round 15 T3 clean; **published** (the .img.xz, p2 update assets and source zips are on GitHub only) |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.2.1 public | on GitHub (v1.2.1 = latest, 2026-12-02, 8 assets checked); local files and source zips deleted | T3 ok |

`storage-retention.json`: 5/5 (M2, m22k, v1.2.1, m19b, m19c; m19a retired 2026-12-17). `build/release`: notes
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
- **p2 space:** 1 GiB; m19c has 26.5 MB free, inside ext4's 51 MB root
  reserve (`df` shows 0 available; root still writes). The 5.10 stack
  filled it (g29p1 60 MB, kernel44.sqfs 42 MB, modules 25 MB,
  mali32.sqfs 18 MB, both kernels in /usr/share/muos-r35s/boot). Anything
  new on p2 needs room first (more into squashfs, or a smaller reserve).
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
- Answered recently: 82 (P3: keep the current emulators; DavOS's R36S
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

Round 19 (m19c, ready 2026-12-17; the R35S on 5.10, menu in pt-BR):
1. Configuração → Ferramentas de sistema → Trocar kernel → A: the
   title reads "Trocar kernel: 5.10 -> 4.4" (Cancelar is enough).
2. Explorar Conteúdo → PSP → God of War: play a little, Fn+Start: the
   screen fades and stays dark ~6 s, then the menu. Open the game again:
   it resumes at the same spot (no title screen). Fn alone still opens
   PPSSPP's menu in game.
3. SSH: Configuração → Conectividade → Serviços web → Shell seguro (SSH)
   = Ligado. IP: Configuração → Conectividade → Rede Wi-Fi (Endereço IP).
   On the PC: `ssh root@IP`, password `root`: a shell opens (`exit`
   leaves). Repeat with each Wi-Fi dongle you have (8821cu known good;
   88x2bu, 8812au, rtl8188fu new on 5.10): connects, SSH answers.
4. Explorar Conteúdo → Ports → Hoopervania (32-bit GameMaker): starts,
   the title and the first level play with the buttons, Fn+Start back to
   the menu.
5. Menu navigation (Explorar Conteúdo, Configuração, long lists): as
   responsive as before now that the menu runs interactive.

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
`build/m19/out` (kernel), `build/m24/{out,mesa,glmark2}`. Next: T3 round
19 on m19c (T3 queue), the rest of item 6 (charger/gauge over a full
charge, muhotkey on `rk805 pwrkey`, Flycast/N64/NDS on Vulkan), then
M21.
