# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones: [milestones.md](milestones.md) (M1–M7 in
[archive/](archive/milestones-m1-m7.md)); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M13 done: **v1.1.2 ready to publish
2026-11-28** (M13 First Boot + games card format, port libraries; T3
round 2 ok; the user runs `build/release/publish-v1.1.2.sh`); v1.1.1
(2026-11-27) is GitHub's latest until then. m13e is the recovery image.
**Now: M14** (P1 upstream parity, quick wins, v1.1.3); the plan was
re-prioritised by decision 54 (roadmap.md: P1 parity with MustardOS
2606.0, P2 GPU/kernel base, P3 extra standalone emulators).

## Device and bench

- **Bench (2026-11-28, M14-M17 checkpoint):** **test128 in slot 1**, p2
  = `test128-m16b` (trial-root T2 `t2-m16.sh` 13/13, written by write-p2;
  p2-previous = m13e plus the M14-M17 install-rootfs changes, in
  `MUOS/trial`); p3 as before plus vTree Gold and 2048 Plus (muos-extra),
  Stella from Core Management, test media in ROMS/MEDIA, Dashboard and
  Local DNS on. original32 (out) holds the public v1.1.2 candidate 2.
  Wi-Fi dongle 0bda:c820; the OTG hub does not work on the console (it
  draws too much): USB devices are tested one at a time
  (`t2-usb-single-port.sh` waits for the swaps).
- **Device:** R35S Panel 0 (DT model R36S-V12 2023-08-18 Panel 0), the
  bench card in slot 1 (mmcblk0 by DT alias), slot 2 empty. `user_init` = 0, time
  zone −03. Access, identity and card layout: procedures.md.
- p1 `bootlogo.bmp` = the press-kit logo (`d6e6d189…`).
- Charge log of 2026-11-25 stopped (`build/logs/discharge/discharge.csv`).
- **Boot records** (both cards): main = `Image-494d1c3d5ebd` + a Panel 0
  DTB; p1 has all 16 undervolt DTBs, the 21 distinct model DTBs and
  `dtb-variants.txt` (22 `m-` keys).
- **test128 p3:** ROMs (also in `port/roms/`; systems listed in milestones M8),
  Wi-Fi profile `Home.ini`, the six themes, BIOS (PSX, DC, Saturn, Sega
  CD, PCE CD). T2 data in `MUOS/t2` (God of War states `state-v120` /
  `state-v112`, DC fight states `dc-fight` / `dc-fight-2022`; `ppsspp-2021`,
  `drastic`, `m1-backup`, `emu` are removable), CTR state in
  `MUOS/port/t2/ctr-race`, ScummVM test game (Monkey Island).
- **original32:** the user's flash-test card (decision 52); flashed
  with the host reader like test128.
- `refs/darkosen` at `28f5427`; its `.git` is 361 MB (a fresh blobless
  clone would free ~340 MB: the user's call, refs/ is read-only).

## Recovery image

Developer images are **private** (Wi-Fi PSK, SSH host key,
authorized_keys): never commit or share them. Flashing rewrites the whole
card, bootloader included (procedures.md).

| Image | Content | State |
|---|---|---|
| **`dist/firmware/test128-m13e.img.zst`** (raw `011bcc4f…`, p2 `e80f5be2…`, `build/m3a/test128-m13e.p2.img`) | M13 + the v1.1.2 T3 round 1 fixes | **recovery since 2026-11-28** (m12f retired); on the test128 p2 |
| `dist/firmware/MustardOS-R36S-port-v1.1.2.*` (raw `166bccec…`, p2 `87992779…`) + `build/release/MustardOS-R36S-port-v1.1.2-source-{1,2}.zip` | v1.1.2 public (83976bf, the m13e rootfs), 45 checks | T3 round 2 ok 2026-11-28; **to publish** (delete the local files after) |
| (v1.1.1 public, m12f) | on GitHub (release, latest; raw `d5187bd2…`, p2 `4068786a…`); local files and m12f retired | T3 ok 2026-11-27 |
| (v1.1.0 public, m10a) | on GitHub (release); local files and m10a retired 2026-11-27 | T3 ok 2026-11-26 |
| (v1.0.0 public, m9k) | on GitHub (release); local files and m9k retired 2026-11-26 (m10a recovery) | T3 ok 2026-11-26 |
| (v1.0.0-rc2 public) | on GitHub (pre-release); local files deleted 2026-11-26 | T3 ok 2026-11-25 |
| `dist/firmware/test128-m16b.img.zst` (raw `66027258…`, p2 `a00f50ff…`, `build/m3a/test128-m16b.p2.img`) | M14-M17 checkpoint (f36b006 tree) | on the test128 p2; trial-root T2 13/13; T3 pending |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |

5/5 versions in `storage-retention.json` (M2, p4test, m13e,
v1.1.2-public, m16b; m16a, m12f, m13b–m13d and earlier retired). `build/release`:
the v1.1.2 source zips, notes and publish script (v1.1.1's as the
template).

## What works (T3-confirmed)

Display, controls, frontend and submenus; volume/brightness with the
in-game bar; speaker audio and headphone switching; Wi-Fi (profiles,
scan, sleep/wake, toggle, replug) + SSH/SFTP (jailed); time zone/NTP;
battery %, icons, low-battery poweroff, empty splash; sleep/resume,
shutdown timer, charging fake sleep; themes, profiles, Task Toolkit,
search, activity, screenshots (menu); GB, NES, SNES, GBA, MD, PSX, 32X,
2600, 7800, GG, Lynx, SMS, PCE, Sega CD, PCE CD; N64 (standalone Rice);
PSP (v1.12.3, frameskip 1), NDS (advanced DraStic), DC (Flycast 2022),
Saturn (standalone YabaSanshiro, slow); First Boot with Install as
exFAT/FAT32/EXT4; PortMaster ports needing the added libraries; ScummVM core + standalone with
the virtual keyboard; pt-BR and CJK menus; the Undervolt rows; the
firmware update task; flashing with a host card reader; p3 auto-grow;
power-cut recovery. Full list per milestone in milestones.md.

## Open problems

- **Licences/publication:** v1.0.0 and v1.1.0 published (LICENSING.md; Hardkernel
  answered without a position, decision 47; Exophase and steward-fu
  still silent).
- **Battery % short of 100 on the charger — fixed (patch 0011, rc2 T3
  ok)** (2026-11-19:
  95 % after a night; FCC learned down to 2550 mAh). The driver's finish
  step (dsoc +1 % per ~92 s, only in MODE_FINISH) never ran: the next
  boot read rsoc 92.9 %, OCV 4149 mV, so the charge itself stopped
  short. **Cause found (charge log 2026-11-25, 23 → 98 % in 2 h):** the
  coulomb counter reaches FCC (rsoc 100.000 %) while dsoc sits at 98 %,
  taper still at 140–240 mA. `rk817_bat_fake_finish_mode()` tests
  `rsoc == 100`, but rsoc is in thousandths (other checks use
  `100 * 1000`), so fake finish never fires and dsoc only reaches 100
  on the PMIC's own CHARGE_FINISH (CHG_STS even read "off" in the
  taper; `update_info` also reset the finish timer). Patch 0011:
  98 → 100 % "Full" 2 min after boot (hardware-findings "End of charge").
- **Wi-Fi:** stuck scans at power-on (dongle reset at 20 s since m9c,
  T3 ok 2026-11-26); warm-reboot H2C (1 in 7); a real zombie occurrence is
  unverified (watchdog tested with injected errors only).
- **Heavy systems:** held by heat, not by the clock cap (hardware-findings
  "M8 thermal block"); play them on battery. Saturn too heavy for Sonic R.
- **Audio:** occasional PipeWire sink stall (self-healed before each
  game, root cause open); 200 % overdrive distorts (as upstream).
- **User report (2026-11-26, another user, DTB "R36S-V12 2023-08-18
  Panel 4"):** a black screen while changing settings, and the B/back
  button also lowered the volume. No `MUOS/log` (muOS already removed).
  The user's own dArkOSen DTB (`build/rk3326-r36s-linux.dtb`, sha256
  `ebf08da5…`, 2026-11-27) is dArkOSen's own Panel 4 DTB of 2026-08-31
  (commit 7b30ae7, blob 2176862b; the user runs that dArkOSen). dArkOSen
  then dropped the GPU 600 MHz OPP (09-18) and, in its final update
  (11-14, our pin), set the native 60Hz mode's **vfront-porch 16 → 165**
  (~77 Hz → 59.94 Hz), CPU max-volt 1.40 → 1.35 V (the kernel drops the
  OPPs above it: no instability; Panel 0 has the same cap), the battery
  table 3140 → 3380 mAh, slot 2 to 3.3 V and compatible odroidgo3 →
  r36s. arkos4clone's "origin panel4 type1" keeps vfp 16. Inputs
  (joypad, gpio-keys, ADC, GPIOs and codes) are identical in all of them:
  B + volume is not the DTB. The timing is the only display change
  between his working DTB and ours: the black-screen suspect. Cheap
  cross-check for him: dArkOSen's final (11-14) release.
  **Test build for that user (2026-11-27):**
  `dist/firmware/MustardOS-R36S-port-v1.1.1-p4test.img.xz` (sha256
  `4344ae80…`, raw `9805db59…`; 0f5bff9, all public checks ok) = v1.1.1 +
  the selector entry "R36S-V12 2023-08-18 Panel 4 (vfp 16, test)"
  (`models.txt` "+BASE" line). T2: that DTB with the port battery node
  boots the bench at 640x480p77 (V 480/496/498/512), menu up, same input
  names, NES 60.16 fps. **Result (2026-11-27): no picture on his
  console.** Unknown yet: whether he chose the vfp-16 entry in the
  selector, waited through the first start (Panel 0 DTB first, black on
  Panel 4, then the model trial restart), and whether the regular Panel 4
  entry of the same build shows a picture; BOOT `model.txt` /
  `model.txt.failed` tell whether the trial reached the menu (logs are on
  the ext4 p3, unreadable on Windows).
- **Menu:** "Direct Link", "Proxy Settings" and static addresses
  untested; one missed Power press in a 15-cycle soak (logged since M8).
- **Pinned, not rebuilt:** idbloader/trust (rkbin files, identical to
  rkbin).
- **Hardware:** headphone jack contact (deprioritized); slot 2 fails only
  with the spare card (closed); no controllable LEDs; DDR devfreq not
  synced to the VOP.
- **Trial root:** p3 can't be unmounted at shutdown while it runs.
- **p2 space:** 1 GiB, ~318 MB free.

## Decisions for the user

- Which [emulator-survey.md](emulator-survey.md) items go into P3
  (decision 53, after P2).

## T3 queue

M14-M17 checkpoint on test128 (m16b), one round:
1. Explorar conteúdo → NES → Super Mario Bros. 3: L2+R2+START reinicia
   e o jogo volta do save; R2+SELECT+B fecha na hora; X+L2+R2 tira foto
   (a tela pisca; Informações → Capturas de tela mostra a foto do jogo).
2. No mesmo jogo, Fn → menu do Pickles → Exibição: Shader `crt-dreams` e
   Filtro de cor `warm tone`: a imagem muda, sem lentidão.
3. Informações → Apoiadores e créditos: rola com música; B volta.
4. Aplicativos → Mustard Terminal: digitar `ls` no teclado virtual, sair.
5. Configurações → Personalização → Música de fundo → Global: toca.
6. Ferramentas de sistema → Tarefas de restauração → Restaurar
   PortMaster (Wi-Fi ligado); depois Aplicativos → PortMaster abre.
7. Aplicativos → vTree Gold e 2048 Plus abrem (Ferramentas de sistema →
   Extras instala-os em outro cartão); Fn+Start sai.
8. Explorar conteúdo → MEDIA → test-video.mp4 e test-audio.mp3 (Wasabi):
   imagem e som; MENU+START sai.
9. Explorar conteúdo → CAVESTORY → Cave Story; C64/AMIGA/novas pastas
   com jogos seus se tiver (WAD de Doom em DOOM etc.).
10. Configurações → Núcleos (Gerenciar núcleos): a lista carrega;
    baixar um núcleo e escolhê-lo num jogo (Opções de conteúdo → Núcleo).
11. PC na mesma rede: http://muos.local abre o Dashboard; Arquivos lista
    ROMS (Conectividade → Serviços web: Web Dashboard e DNS local ligados).
12. USB, um por vez (o monitor no PC espera): dongle fora + adaptador
    Ethernet com cabo (1 min); pendrive 15 s; fone USB-C com um jogo
    (som no fone); dongle de volta.

## Current milestone: M14 + M15 — P1 quick wins, web and USB (v1.1.3)

Goal: roadmap M14 and M15 ([upstream-gap.md](upstream-gap.md)), easiest
first, one T3 round for both (decision 54). Bench: test128 runs the
m13e root plus these changes by `install-rootfs.sh` (root rw/ro, web
Dashboard and Local DNS left enabled for the T3).

M14 (commit 8e59c7a):
1. Hotkeys (`muos-osf`, `share/hotkey/osf.json`): L2+R2+START safe
   restart, L2+R2+SELECT safe shutdown, R2+SELECT+B force quit, L2+R2+Y
   overlay toggle — **done, T2 `t2-osf.sh` 7/7** (autosave written
   before the reboot; the power-off combo is T3 only). `muos-hotkey`
   now restarts a dead muhotkey (it stayed dead before).
2. Restore Tasks: PortMaster (keeps runtimes and ports, rolls back on a
   failed install), PPSSPP/DraStic/YabaSanshiro/Flycast/Mupen64Plus
   configuration — **done, T2** (files removed and reseeded; N64 PASS;
   PortMaster reinstalled, `t2-portmaster.sh` PASS); 31 languages.
3. Background music, credits media, Pickles shaders (26), colour
   filters (10), overlay images — **done, T2 `t2-pickles-shaders.sh`:
   every shader and filter holds 60 fps on NES** (p95 ≤ 17.6 ms).
4. Supporters and Credits (`mucredits`) — **done, T2** (opens, music,
   B back to Information).
5. blueMSX Machines/Databases with C-BIOS (no proprietary ROMs), S91
   seeds MUOS/bios — **done, T2** (MSX smoke ROM 60 fps).
6. Mustard Terminal (`muxterm`) and the Frotz/Terminal external cores
   (`dfrotz` 2.55 from source) — **done, T2** (start/return; typing is
   T3).
7. `mudns` — moved into M15 item 1 (done there).
8. Pickles RetroAchievements, cheats, Network Play, run-ahead, macros;
   screensavers, passcode, kiosk — compiled in, T3 only.
9. Direct Link — **hidden** (frontend 0001; needs FunctionFS and a
   second console).

M15 (commit 08d82c7):
1. Web Dashboard (muweb) + Local DNS (mudns) + ttyd + Syncthing through
   upstream's unmodified `web/service.sh` — **done, T2** (dashboard
   200, status/detail/activity/history/pickles/catalogue, file
   browse/upload/download/remove, `muos.local` resolves, ttyd 200,
   Syncthing v2.0.2 downloaded to p3 and 200, autostart after a
   reboot). Remote View works (68546b5: `muos-kmsgrab`, also installed
   as `mufbset -g`, grabs the KMS plane); the same grab gives in-game
   screenshots (X+L2+R2 in any game/app; known issue removed).
2. USB storage at /mnt/usb (boot, udev, Mount/Eject tasks) — **done to
   T1**; USB audio auto-switch (`muos-usbaudio`, udev) and USB Ethernet
   (`muos-network/ether`, udev, DHCP next to Wi-Fi) — **done to T1**
   (e1480fa). T2 when the user connects the OTG hub (pendrive, Ethernet
   adapter, USB-A headphones; the user has them, no second console).
3. Storage screen (SD1/SD2 per location, upstream's rule), migrate/sync/
   purge (upstream scripts; rsync in the next image), card preparation
   (port `prepare.sh`, the system card refused) — **done, T2** with a loop
   "slot-2 card" (96b9389); migrate/sync need the image (rsync) and a
   second card for T3.
4. Direct Link — hidden (see M14 item 9; no second console).

M16 (decisions 55-56: large content on p3; Core Management downloads
upstream's signed cores):
1. Batch 1 (74bc0e8): 19 cores for the default-visible systems (Doom,
   Wolf3D, Cave Story with its data, Quake I/II, Amiga, C64, Atari
   ST/800/5200, Amstrad, PC-88, PC-98, SuperGrafx, PC-FX, Neo Geo CD,
   Virtual Boy, Supervision, Game & Watch) — **T2 smoke**: Cave Story
   60 fps, C64/Amiga 50 Hz, SuperGrafx 60. p2 free 146 MB.
2. Batch 2 (68546b5): TIC-80, Arduboy, Vircon32, ChaiLove; alternatives
   mGBA, Genesis Plus GX, Snes9x, SwanStation, Gearboy — **T2 60 fps**
   (Minish Cap, UMK3, CTR, a GB game); Nestopia (58 fps) and Mesen
   (segfault) not shipped. p2 free ~116 MB.
3. Core Management (4c1f160): upstream's 197 signed cores download to
   p3 (`muos-cores` merges them into /opt/muos/share/core; port
   `archive/core.sh`; `muverify`) — **T2**: manifest signature, package
   SHA256, unpack, Pac-Man 60 fps with the downloaded Stella. The screen
   itself is T3.
4. Still open: EasyRPG, Zelda Classic, J2ME (JRE) — or via Core
   Management where upstream has them.

M17 (started): Wasabi (`build-wasabi.sh`: upstream's static FFmpeg 9 and
chiptune libraries, muxmedia) — building.

T3 checklist (draft, grows with the milestone):
1. In a game: L2+R2+START restarts, L2+R2+SELECT powers off (state
   saved, resumes), R2+SELECT+B closes the game at once.
2. Information → Apoiadores e créditos: the credits roll with music; B
   returns.
3. Aplicativos → Mustard Terminal: type `ls` with the on-screen
   keyboard; quit.
4. Configurações → Personalização → Música de fundo → Global: music in
   the menu.
5. In a NES game, Pickles menu → Exibição: pick a shader (crt-dreams)
   and a colour filter (warm tone): the picture changes.
6. Ferramentas de sistema → Tarefas de restauração → Restaurar
   PortMaster (Wi-Fi on): PortMaster opens with its ports.
7. A PC on the same Wi-Fi: http://muos.local shows the Dashboard; files
   tab lists ROMS (Conectividade → Serviços web: Dashboard and Local DNS
   on).
