# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones and T3 rounds: [milestones.md](milestones.md) (M1–M7
in [archive/](archive/milestones-m1-m7.md)); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M22 done; **v1.2.0 published
2026-12-02** (GitHub's latest: rg351v clone models, colour temperature,
the centre LED settings, PSP fixes). **m22k is the recovery image.**
Next milestone: **M19 (P2)**, resumed. Plan: roadmap.md.

## Device and bench

- **R35S** (Panel 0, DT model "R36S-V12 2023-08-18 Panel 0"): the bench
  device, test128 in slot 1, **p2 = test128-m22k** (trial-root T2,
  write-p2 2026-12-01; p2-previous = m22j), kernel `Image-c00fe5926868`
  (patch 0015) promoted by boot-sync's kernel-update trial, main DTB
  `panel0-fe60c4625ecc` (uv-50-25, LDO1 on); battery capacity learned
  2434 mAh.
- **2026-12-02:** the R35S runs the user's public v1.2.0 card (SSH as
  root with the default password on port 22, Web Services on; no
  developer key). Until its next reboot it carries bind mounts of the
  v1.2.0.1 muxretro (`/tmp/muxretro.new`), `muos-shader-floor` and
  `muos-governor`; libgomp.so.1 was added to its Scrappy's
  `.scrappy/bin/libs.aarch64`.
- **The clone, 2026-12-02:** the user's public v1.2.0 card (SSH as
  root, default password, 192.168.15.10), Scrappy v8.0.7 installed by
  the new `muos-scrappy` (+ libgomp in its libs); until its reboot, bind
  mounts of the v1.2.0.1 muxretro (adaptive run), `muos-shader-floor`,
  `muos-governor`, `muos-portmaster` (LANG) and `func.sh`.
- **The clone** (R36S-V12 2023-08-18 Variant 1 Panel 3 A, decision 70):
  original32, p2 = m22i plus the hand-deployed LED files (muos-led,
  muos-lowbattery, muos-suspend, a test libmuxmod, the pt-BR strings);
  kernel `Image-c00fe5926868` (patch 0015) promoted as main (trial
  `led-0015`); model DTB `panel0-655205641a79`, undervolt off; jack
  polarity learned. Off now (one of test128/original32 online at a
  time: same SSH host key). Next time online: m22k by trial root +
  write-p2. Stock card untouched (`build/clone/stock/`).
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
| **`dist/firmware/test128-m22k.img.zst`** (raw `dd8897c1…`, p2 `f44c01c7…`; `build/m3a/test128-m22k.p2.img`) | v1.2.0: m22j + the Power rows per LED hardware | **recovery since 2026-12-01** (round 14 clean; m22i retired); on the R35S |
| `dist/firmware/test128-m22j.img.zst` (raw `dfc48571…`, p2 `e1c656cf…`) | m22i + the centre LED (muos-led, Power rows, kernel 0015) | the R35S's p2-previous; the user found Off/Both meaningless on the R35S |
| **`dist/firmware/MustardOS-R36S-port-v1.2.0.1.img.xz`** (public; raw `828b1edb…`, p2 `03ce3500…`; `.img.zst`, p2 update assets, `build/m3a/…v1.2.0.1.p2.img`) | v1.2.0 + the v1.2.0.1 items below | built 2026-12-02, check-public-image clean; **T3 on test128 in the R35S** (pending) |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.2.0 public | on GitHub (v1.2.0 = latest, 2026-12-02, 8 assets checked); local files and source zips deleted | T3 ok |

`storage-retention.json`: 4/5 (M2, m22j, m22k, v1.2.0.1). `build/release`: notes
and publish scripts of v1.1.1–v1.2.0 (templates; the v1.2.0 Portuguese
notes in `docs/releases/v1.2.0.pt-BR.md`).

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
  Not a v1.2.0.1 regression; next: real BIOS on the test card, the core's
  `gpu_thread_rendering` mode, audio queue under a shader.

## Decisions for the user

- Which [emulator-survey.md](emulator-survey.md) items go into P3
  (decision 53, after P2).
- Answered recently: 74 (adaptive threaded run), 75 (v1.2.0.1).

## T3 queue

Rounds up to 14 done (results in milestones.md). Round 15, the public
v1.2.0.1 image on **test128 in the R35S** (the only test card:
original32 and the clone's card hold the user's public images and are
never overwritten; SSH as root with the default password once Web
Services is on, so the agent can collect logs):
1. Applications → Scrappy on a card without it: the task screen
   "Instalar Scrappy" downloads (~45 s), then Applications → Scrappy
   opens Scrappy; a scrape of one system finishes (Skyscraper runs).
2. Pokémon R.O.W.E. (gpSP, Dot Matrix - Advanced, colour correction,
   frame mixing): walking feels steady, no audio crackle; also one mGBA
   game with a shader.
3. A SNES game with a colour shader (moves to the run thread) and one
   without, a NES game (not on the allowlist), a PlayStation game:
   input feels as before, no stutter.
4. Applications → PortMaster → Opções → Escolher idioma: the language
   list opens (no return to the menu); Voltar twice, Sair: back in
   Applications with the menu sounds.
5. Fresh card: Explore a system with artwork (Scrappy's): the box art
   fills the screen behind the list, centred; Configuração →
   Personalização shows Capa do conteúdo = Tela cheia + Atrás and its
   alignment = Centro.

## v1.2.0.1 items (2026-12-02, user requests)

- **Scrappy in Applications** (PortMaster-like): `muos-seed-share` puts a
  stub in p3 `MUOS/application/Scrappy` once; it opens Tasks → Extras →
  Install Scrappy (`muos-scrappy`: the newest release's `.muxapp`, its
  GitHub SHA256 digest; v8.0.7 pinned as fallback; or a
  full `Scrappy_v*.muxapp` in `MUOS/ARCHIVE`); the `.muxapp` replaces
  the stub. T2 on the public card: online 43 s and offline installs into
  a test folder, `status` installed.
- **Skyscraper's libgomp.so.1** (Ubuntu libb2 needs OpenMP; Buildroot has
  none): `build-libgomp.sh` (GCC 13.4.0, the toolchain's source) →
  `/usr/lib/libgomp.so.1` pinned. T2: Skyscraper 3.21.2 runs, the sample
  artwork generates.
- **gpSP stutter with a colour shader**: muxretro patch 0007 (adaptive
  threaded run, decision 74: 15 allowlisted cores move to the run thread
  when a colour shader is live or vsyncs are missed; T2 on the clone); `muos-shader-floor` also raises the DDR
  floor to 786 MHz while a shader is live. T2 (ROWE walk, ~70 s): 58.3 →
  60.0 fps, slow frames 8 % → <1 %, audio underruns 104 → 0
  (hardware-findings "The present blocks for the GPU's frame").
- **PortMaster's Choose Language crashed it** (clone, user report):
  pugwash reads `LANG` there but only `LC_ALL` came from muos-frontend
  (`KeyError: 'LANG'`, reproduced over SSH). `muos-portmaster run`
  exports `LANG=C.UTF-8` (PortMaster's default stays English, as on
  muOS). The reported "no sound until a reboot" did not reproduce
  (PipeWire graph, codec path and volume normal after the crash and
  after pugwash's exit segfault); muos-frontend now also runs its
  stuck-PipeWire check when an app returns. T2 on the clone: the
  language list opens, quit back to Applications.
- **Box art defaults** (user request after the Scrappy artwork report):
  `config/visual/boxart` 2 (Content Box Art = Fullscreen + Behind) and
  `boxartalign` 9 (Middle Centre; muxcustom saves the dropdown index,
  alignment + 1). S91 adds them to a p3 config that lacks them, so an
  updated card that never changed these settings gets them too.
- **First boot's exFAT/FAT32 Install looped** (round 15 T3, R35S): the
  seeded Scrappy stub in `MUOS/application` made `muos-install-storage`
  refuse the format as "a card in use"; the first boot came back after
  the restart. Unchanged stub files no longer count, and the
  `seeded-app` marker is not kept, so the stub returns after the format.
  T1 `t1-install-storage.sh` (stub on every case, a changed stub
  refused): PASS; the old script fails its exFAT case.
- **Shader GPU floor lost** (round 15 T3, R35S): muxretro starts
  `muos-shader-floor on|off` in the background; an "off" and the "on"
  after it interleaved (flag and DDR floor on, GPU floor 400 MHz). The
  helper now runs one call at a time in call order (lock, PID order).
  T2: 30 off/on pairs: old script 24 wrong, new 0 (reverse order 0/20);
  ROWE walk with the floors right: 60.0 fps, 0.14 % missed, 0 underruns.
- **Installs return to Applications** (round 15 T3: they ended on the
  Task Toolkit list): `task_autorun` line 3 `app` (Scrappy stub,
  PortMaster, RetroArch); frontend patch 0013 closes muxtask to
  Applications when the finished progress screen is closed. T2: a dummy
  autorun task, B → Applications (screenshot).
- **PortMaster without sound** (round 15 T3; the clone's "no sound"
  too): a graph rate change reopens the RK817 PCM and PipeWire stops
  writing (appl_ptr frozen at 2048): 12/12 forced switches; PortMaster's
  LÖVE splash (48 kHz, alone after muxfrontend exits) did it in 2 of 4
  sessions. The port's `opt/muos/share/conf/pipewire.conf` allows only
  44100 (others resampled). T2: 3/3 PortMaster sessions with sound, the
  PCM never reopened.
- **Scrappy on the legacy path:** its `mux_launch.sh` calls upstream's
  `SETUP_SDL_ENVIRONMENT` (not in the port's `func.sh`: "not found" in
  app.log); `func.sh` defines it as a no-op (`sdl_env` already did it).

## Last milestone: M22 — rg351v clones, v1.2.0 (published 2026-12-02)

Plan, items and T3 rounds 10–14: milestones.md M22. Left over: the clone
onto m22k when it is back on SSH (it runs m22i + hand-deployed LED files
+ kernel 0015).

## Current milestone: M19 (P2, started 2026-11-29, resumed after v1.2.0)

Plan and progress: roadmap.md "M19". Test data: `build/logs/m19`,
`build/m19/out`, `build/m19/libmali`.
