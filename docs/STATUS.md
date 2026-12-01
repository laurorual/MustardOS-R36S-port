# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones: [milestones.md](milestones.md) (M1–M7 in
[archive/](archive/milestones-m1-m7.md)); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M20 done; **v1.1.3 published
2026-11-30** (GitHub's latest). m20h is the recovery image. **Now: M22,
v1.2.0 (rg351v clone models, decision 69)**, all items done to T2: the
user's clone passed T3 on m22c (2026-12-01); round 10 (m22f) found 4
problems, fixed in m22g; round 11 found God of War's opening OOM, fixed
in m22h; round 12 traced it to frameskip (PPSSPP patch 011, **m22i**,
which the clone runs); the public v1.2.0 candidate (m22i rootfs) and its
source zips are built. Next: round 13
(below), then publish v1.2.0 (source zips first) and P2 (M19). Plan: roadmap.md.

## Device and bench

- **The clone (2026-12-01, M22):** original32 in the user's clone (model
  Variant 1 Panel 3 A), p2 = `test128-m22i` (trial-root T2, write-p2
  2026-12-01 ~20:50 UTC; p2-previous in `MUOS/trial` = m22h), main DTB = the model's
  (`panel0-655205641a79`; undervolt on −50/−25 since round 12, main =
  `panel0-ff3d294d11e2`), jack polarity learned (=1);
  trial guard installed (`MUOS/init/zz-trial-guard.sh`, user_init 1,
  idle on a main boot). p3: T2 ROMs N64 (MK64, DK64), NDS (NSMB), PSP
  (God of War; `MUOS/t2-gow-user.ppst` = the user's first-fight state for
  t2-psp-fps.sh `T2_PSP_STATE`), DC (Power Stone 2), NES (SMB3). Slot 2: empty (the
  user's FAT32 card, ROMS/PICO8, was taken out in round 11). Volume 55 (the user's), colour
  temperature 0. One unexplained clean reboot during the m22g trial-root
  T2 (2026-12-01 ~17:48 UTC, at a God of War quit; ramoops: a normal
  shutdown; the next boot was a trial root again; not repeated in 2 more
  cycles). (The SSH loss at 04:52 UTC was a test without the
  `wifi-wake-in-game` hook: Wi-Fi waits for the game's end by design.)
- **Bench (2026-11-30, M22):** **test128 in slot 1**, p2 =
  `test128-m22c` (trial-root T2 ok; written by write-p2 2026-11-30;
  p2-previous = m20h in `MUOS/trial`; main DTB `panel0-fe60c4625ecc`
  = uv-50-25 with LDO1 on, promoted through boot-sync; Hoopervania
  and MEGA MAN Sunrise in Ports), kernel `Image-8ce580b6fbd5` (patch
  0014) main. p3 as before plus Extras (vTree Gold, 2048
  Plus, RetroArch data, mReader, XRoar, Crisp, OpenBOR), Pyxel 3.0.5 in
  `MUOS/port/pyxel`, armgba/gpSP/mGBA/Stella from Core Management,
  background music, T2 content in ROMS/{MEDIA,BOOKS,OPENBOR,COCO,PYXEL},
  `ROMS/DOOM/Freedoom.doom/`, Dashboard and Local DNS on. Battery
  capacity: Auto, learned 2434 mAh (full charge 2026-11-29). Bluetooth
  pairings store `MUOS/port/bluetooth` (ext4 p3). original32 holds
  test128-m22f and lives in the user's clone (decision 70; SSH by the
  same host key as test128, so only one of them online at a time). Wi-Fi dongle 0bda:c820 in the only
  USB-C port (a hub or an LED keyboard browns it out; USB tests swap one
  device at a time).
- **Device:** R35S Panel 0 (DT model R36S-V12 2023-08-18 Panel 0), the
  bench card in slot 1 (mmcblk0 by DT alias), slot 2 empty. `user_init` = 1 (the trial guards in `MUOS/init`), time
  zone −03. Access, identity and card layout: procedures.md.
- p1 `bootlogo.bmp` = the press-kit logo (`d6e6d189…`).
- **Boot records:** test128 main = `Image-8ce580b6fbd5` (0014), previous
  = `Image-ee0f169774b0`, + a Panel 0 DTB (original32: `494d1c3d5ebd`); p1 has all 16 undervolt DTBs, the 21 distinct model DTBs and
  `dtb-variants.txt` (22 `m-` keys).
- **test128 p3:** ROMs (also in `port/roms/`; systems listed in milestones M8),
  Wi-Fi profile `Home.ini`, the six themes, BIOS (PSX, DC, Saturn, Sega
  CD, PCE CD). T2 data in `MUOS/t2` (God of War states, DC fight
  states; `ppsspp-2021`, `drastic`, `m1-backup`, `emu` are removable),
  CTR state in `MUOS/port/t2/ctr-race`, ScummVM test game.
- `refs/darkosen` at `28f5427`; its `.git` is 361 MB (a fresh blobless
  clone would free ~340 MB: the user's call, refs/ is read-only).
  `build/upstream/internal/.git` is 349 MB (blobs fetched by a past
  `ls-tree -l`; a fresh sparse clone would shrink it).

## Recovery image

Developer images are **private** (Wi-Fi PSK, SSH host key,
authorized_keys): never commit or share them. Flashing rewrites the whole
card, bootloader included (procedures.md).

| Image | Content | State |
|---|---|---|
| **`dist/firmware/test128-m20h.img.zst`** (raw `b2cd354b…`, p2 `2ec64acf…`, `build/m3a/test128-m20h.p2.img`) | v1.1.3 (round 8 fix: no content seeds in the first boot) | **recovery since 2026-11-30** (T3 rounds 8–9 ok, battery item pending; m20c retired); on the test128 p2; all T2 suites ok |
| `dist/firmware/test128-m22h.img.zst` (raw `ebcaef17…`, p2 `8b6fbece…`, `build/m3a/test128-m22h.p2.img`) | m22g, PPSSPP 2021 without patch 006 | clone p2-previous; round 12: the opening OOM again (fast start) |
| `dist/firmware/test128-m22i.img.zst` (raw `91529a85…`, p2 `dedf2a3f…`, `build/m3a/test128-m22i.p2.img`) | m22h + PPSSPP 2021 patch 011 (frameskip stale output) | on the clone's p2 (trial-root T2 with undervolt: t2-m20 22/22, headphone, fast start ×2 ≤ 210 MB; write-p2 2026-12-01) |
| `dist/firmware/MustardOS-R36S-port-v1.2.0.img.xz` (+ p2 update assets; raw `283d4d71…`, p2 `be010312…`) | public v1.2.0 candidate (m22i rootfs; check-public-image ok) | T3 pending (round 13) |
| (v1.1.3 public, m20h) | on GitHub (release, latest; 8 assets checked); local files and source zips deleted 2026-11-30 | T3 ok 2026-11-30 |
| (v1.1.2 public, m13e) | on GitHub (release, latest; raw `166bccec…`, p2 `87992779…`); local files and m13e retired 2026-11-29 | T3 ok 2026-11-28 |
| (v1.1.1 public, m12f) | on GitHub (release); local files and m12f retired | T3 ok 2026-11-27 |
| (v1.1.0, v1.0.0, v1.0.0-rc2 public) | on GitHub; local files retired | T3 ok 2026-11-25/26 |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |

5/5 versions in `storage-retention.json` (M2, m20h, m22h, m22i,
v1.2.0-public; m22g, m22f, m22e, m22c, m22d and m20g retired 2026-12-01, earlier ones before).
`build/release`: notes and publish scripts of v1.1.1–v1.1.3 (templates),
`v1.2.0-notes.md`, `publish-v1.2.0.sh` (tags `4e5314c`, the source
zips' and the image's commit) and the v1.2.0 source zips (1.9 + 1.1 GB,
2026-12-01). A T3 fix
means a new image, zips and commit in the script.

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
  with the spare card (closed); DDR devfreq not
  synced to the VOP.
- **Trial root:** p3 can't be unmounted at shutdown while it runs.
- **p2 space:** 1 GiB, ~100 MB free (m20).
- **THIRD-PARTY generator:** `third-party.sh` lags the hand-edited M20
  lines of THIRD-PARTY.txt (armhf, Bluetooth, core pins); regenerating
  now would drop them: bring the script up to date before using it.
- **Bluetooth controllers:** an 8BitDo pairs from the scan screen (round
  7, m20f); in games it is Player 2 until chosen for Port 1 (Pickles);
  turning Wi-Fi back on reconnects it (the combo dongle's USB reset).

## Decisions for the user

- Answered 2026-11-29 (decisions 57–66): v1.1.3; upstream's emulators +
  the port's own, updated unless it costs performance; Bluetooth on the
  RTL8821CU combo; the shortcuts stay; armhf userland for PortMaster;
  every missing upstream function; hardware-less rows visible but
  unavailable (like Wi-Fi without the dongle); Direct Link implemented and
  shown (T3 when a second console arrives).
- Answered 2026-11-30: the public image keeps the Bluetooth firmware
  (decision 68).
- **Direct Link (2026-11-30):** the second console is an R36S (maybe a
  clone, DTB under study) and no USB-Ethernet adapters: Direct Link (cable
  only, upstream) can't be tested; R36S↔R36S by USB-C is unsafe (both OTG
  ports feed 5 V, no device-mode role for Direct Link). Round 7 tests the
  same link over Wi-Fi instead (Pickles' manual Game Link, Netplay).
  The clone needs the port's image: its DTB → `dtb-survey.sh` against
  dArkOSen's models before it boots our firmware.
- **rg351v clone wave (agreed 2026-11-30: after v1.1.3, before P2):** the user's second R36S is a
  clone matching dArkOSen's clone models (hardware-findings "The user's
  second R36S"). Supporting it needs the rg351v U-Boot, the clone DTBs in
  the selector (+ port deltas) and input mapping without `odroidgo3-keys`
  (roadmap "later model waves"), with the clone as its T3 unit; until
  then it must not boot the port's image.
- Which [emulator-survey.md](emulator-survey.md) items go into P3
  (decision 53, after P2).
- **N64 A/B (round 10 item 5):** the standalone Mupen64Plus maps N64 A to
  the bottom button (labelled B), N64 B to Y and C-Right to A, as dArkOSen
  (InputAutoCfg "GO-Super Gamepad"), upstream muOS (`[muOS-Keys]`) and the
  mupen64plus-next core. Recommendation: keep (every reference and the
  libretro core agree; the labels differ from the N64's, the positions
  match). Alternative: N64 A on A and B on B (labels), for the standalone
  only.

## T3 queue

Rounds 1–9 done (m16b, m16c, m17a, m17b, m20c, m20d, m20f, m20g, v1.1.3 public; round 9's battery item moves to round 10): results and fixes
in milestones.md (M14–M17 and M20 entries).

**M22 clone bring-up (decision 70), done 2026-11-30 on m22c:** original32
flashed fresh, selector (Variant 1 Panel 3 A) on the host, card and the
Wi-Fi dongle in the clone: U-Boot logo, a restart (S89 armed the model),
menu after ~1 min; buttons, both sticks, speaker and background music OK
(user). Found and fixed on the way (hardware-findings "Clone bring-up"):
Panel 0 DTB hung the clone (LDO1), muinput backend not registered, S95
refused model DTBs, sticks swapped (amux mapping), jack read inverted,
`use-ext-amplifier` silenced the speaker, a fresh card never restarted
into the model (MUOS/update missing). Bench T2 of m22c done 2026-11-30: trial
root (S95 rc 0, muinput rk-r35s-p0, no jack_inverted, muos-press
volume), write-p2, boot-sync copied the 8 U-Boot DTBs and armed the new
DTB as a kernel-update trial, promoted; vcc_1v0 enabled; active U-Boot
DTB still the R35S one.

**M22 clone T3 of m22c, done 2026-12-01:** all 6 OK (buttons, Power
sleep/wake, headphones, charging icon + red charger LED, off on the
charger = only that LED as on the R35S, NES with the quit shortcut).

**Round 10 (m22f on the clone), results 2026-12-01:** 2, 3, 4, 5, 11 OK;
7–10 postponed by the user until the fixes. Problems, fixed in m22g (T2
on the clone, milestones.md M22):
- 1: God of War crashed in the first cutscene with undervolt and then never
  started, undervolt off too. Not undervolt: PPSSPP 2021 (v1.12.3, the PSP
  default) open()ed its emulated RAM as `/ppsspp_N.ram` on the writable
  root and never removed it; p2 (84 MB free) filled after two games
  (SIGBUS, then no start). All published versions have it. Patch 010
  (shm_open, as v1.20); the update rewrites p2, clearing old files.
- 4: Device Details said "R35S R36S-V12 Panel 0" on the clone (one board
  entry for every model): now the DT model (frontend patch 0016).
- 5: N64 A/B feel swapped: the mapping equals dArkOSen's InputAutoCfg
  (GO-Super Gamepad) and upstream muOS's muOS-Keys one (N64 A = the bottom
  button B, N64 B = Y, C-Right = A): decision below.
- 6: a slot-2 card inserted while on was not seen: the 13 clone DTBs leave
  the slot-2 card detect (GPIO0_A2) on its reset pull-down, so an empty slot
  reads "present" and an insertion gives no edge; a card in at boot works
  (seen after a reboot: PICO8 listed, Celeste ran). `muos-sd2-detect` (S90)
  sets the pull-up.
- 11: colour temperature −255…255 had too many steps: now −10…10 (frontend
  patch 0017, muos-colour scales a step to 25.5).

**Round 11 (m22g on the clone), results 2026-12-01:** 2, 3, 4 OK. 1: God
of War still closed in the opening of a new game (tested with undervolt
on). Not undervolt: the OOM killer (PPSSPP 2021 RSS +15.7 MB/s from the
opening video to 836 MB; the clone has no swap). dArkOS's patch 006
(fix-fmv-stutter) forces FFmpeg's old "reads too much" path; without it
the opening and the first fight play at RSS ~210–270 MB (also v1.20:
~225 MB). m22h = m22g without 006 (T2 on the clone: trial root, t2-m20
22/22, headphone, God of War new game to the first tutorial).

**Round 12 (m22h on the clone), result 2026-12-01:** God of War still
closed in the opening (undervolt on). Reproduced on the clone by pressing
Cross quickly (the user's way): RSS +15.7 MB/s, screen frozen on the first
subtitle. An allocation tracer (LD_PRELOAD, unstripped build) showed 825
unfreed 480x272 RGBA blocks from sceMpegAvcDecode → UpdateFromMemory →
DrawPixels → MakePixelTexture: with FrameSkip 1 (dArkOS's ini) the 30 Hz
video landed only in skipped flips, the display buffer was never "really
dirty", the host frame never ended, every upload stayed queued. Patch 011
forces output after 4 flips without any. Undervolt was never the cause
(FrameSkip 0: no leak). m22i (T2 on the clone, undervolt on: trial root,
t2-m20 22/22, headphone, the fast start ×5 at ≤ 213 MB with a moving
picture; in-game 10.9 frames/s before and after).

**Round 13 (M22, the clone on m22i, then the public v1.2.0).** Volume low
at night.
1. Clone (Undervolt ligado, como está): Explorar conteúdo → PSP → God of
   War: novo jogo (X do PSP 2×, rápido como você faz) → o vídeo de abertura
   toca **sem engasgar e sem congelar** e o jogo chega à primeira luta;
   jogar 5 min. Repetir mais uma vez. Dreamcast → Power Stone 2: 5 min.
   Depois desligar o Undervolt.
2. Imagem pública `dist/firmware/MustardOS-R36S-port-v1.2.0.img.xz` num
   cartão (Etcher) → no PC, SELECT MODEL no cartão → "R36S-V12 2023-08-18
   Variant 1 Panel 3 A (clone)" → no clone, **sem fone**: reinicia uma vez
   sozinho, idioma/fuso → Instalar exFAT → menu.
3. Nesse cartão no clone: botões, sticks, volume, som, Wi-Fi conecta;
   Configurações perigosas → Undervolt aparece disponível; Detalhes do
   dispositivo mostra o modelo do clone.
4. A mesma imagem pública gravada de novo, **sem escolher modelo**, no
   R35S: primeiro boot → Instalar exFAT → menu; Informações → Detalhes
   do dispositivo → 3140 mAh e "R36S-V12 2023-08-18 Panel 0"; fone troca
   como antes; Temperatura de cor 10 → amarelada, 0 → normal.
5. (Round 9, item 1, pendente) bateria 100 % depois de uma noite
   desligado no carregador.

## Last milestone: M20 — v1.1.3 (published 2026-11-30)

Details and T3 rounds 5–9 in milestones.md (M20).

## Current milestone: M22 — rg351v clones, v1.2.0

Decision 69. Findings (2026-11-30, host only): the clone's stock card (read-only copy,
`build/clone/stock/`) and dArkOSen's 13 clone models (`build/clone/darkosen/`).
All 13 use `odroidgo3-joypad` "GO-Super Gamepad" with the port's key codes
(only GPIOs differ, in the DTB); volume is `rockchip,key` ("rk29-keypad",
SARADC ch 2) instead of the R35S gpio-keys "odroidgo3-keys". Each model
ships a U-Boot DTB (6 distinct); the Panel 9 one (the user's clone group)
has the clone's exact panel init and timing. The port U-Boot loads its
control DTB from p1 by a fixed name, and the R35S one drives G3_C0 (the
clone's A button) as panel reset: clones need their own on p1.
Items:
1. Models: the 13 clone DTBs + port deltas and their pinned U-Boot DTBs
   (`make-dtb-model.sh`); p1 `uboot-<sha12>.dtb` (the R35S one too) and a
   third models.txt column naming each model's U-Boot DTB.
2. Selectors (.sh/.command/.bat): copy the chosen model's U-Boot DTB
   over `rk3326-muos-r35s-panel0-uboot.dtb` (temp file, size check,
   rename); `default` restores the R35S one.
3. `muos-model` / `muos-boot-sync`: keep the U-Boot DTB with the model
   (sync new `uboot-*.dtb`, never gc them; `check` repairs a mismatch).
4. Input: muinput profile `rk-r35s-clone` (aux "rk29-keypad"), S95 picks
   it by the input names; `muos-press` falls back to rk29-keypad.
5. LEDs (done on the bench 2026-11-30): the centre LED is GPIO 77 on the
   R35S and the clones (stock ArkOS `fix_power_led`): 0 = normal (blue
   R35S, green clone), 1 = red. `muos-lowbattery` exports it, red with
   the low battery warning, blinking at <= 10 % (T1 + bench simulation
   seen by the user). The clone: T2 pending (dongle on the bench).
6. T2: selector logic on the host (a fake p1), muinput profile choice and
   the R35S unchanged on the bench (clone DTBs never boot the bench).
7. Image: clone test card m22c (done, flow above); v1.2.0 public
   candidate after the bench T2. Clone first start: U-Boot with its DTB,
   kernel on the Panel 0 DTB (LDO1 kept on), S89 arms the model, restart.
8. Docs: hardware-findings, procedures (models), roadmap.
9. (2026-12-01, unattended; the user asked for fixes that hold on every
   clone and model) Undervolt on model DTBs, refresh and battery size
   from the booted DTB, jack polarity learned per model + Recheck
   Headphone Jack task, a 35-DTB survey of the other clone choices,
   heavy systems on the clone: done to T2 (milestones.md M22).

10. (2026-12-01, the user's audit request) "No hardware" records checked
    against dArkOSen (upstream-gap.md): LED and colour temperature were
    wrong. Colour temperature on the VOP gamma LUT: `muos-colour`
    (port/utils, pinned), S99 start + port default 0, upstream
    S08sunrise pinned, device `screen/colour` = /run/muos/colour;
    done to T2 on m22f (menu and NES sleeps, PSP/NDS/N64 standalone with
    an in-game sleep and the quit: hardware LUT held; the earlier
    "identity" was S08sunrise rewriting the configured value 0). T3:
    round 10 item 11. In the v1.2.0 candidate (tag 722916a).

11. (2026-12-01) Round 10 fixes (T3 queue "Round 10"): PPSSPP 2021
    patch 010 (shm_open), `muos-sd2-detect`, frontend 0016 (Device
    Details model) and 0017 (colour −10…10, `muos-colour` rescaled);
    done to T2 in m22g. Round 11: PPSSPP 2021 without dArkOS patch 006
    (God of War's opening OOM), m22h. Round 12: the real cause, frameskip
    without host frames (PPSSPP patch 011), m22i. Open: the N64 A/B
    decision.

Progress: items 1–11 done to T2; m22i on the clone, the public v1.2.0
candidate built (check-public-image ok). Left: round 13 (T3 queue);
then the user runs `build/release/publish-v1.2.0.sh` (all 8 assets
ready); m22i → recovery if round 13 passes; the bench R35S onto m22i
(write-p2 after its trial-root T2) when it is back on SSH.

**M19 (P2, started 2026-11-29, paused for M20):** dArkOSen 5.10 (DavOS-5.10) built
(`build-kernel-510.sh`), boots as a trial kernel on the bench with the
port's DTB and p2; modules and a g24p0 libmali come from p3 through the
developer hook `MUOS/init/00-trial-kmods.sh` (`trial-kmods.sh`); the menu
runs. First numbers (emulator-survey "Kernel 5.10"): no gain on PSP,
NES core ~10 % faster, DC equal. Next: the rk817 gauge with the port's
fixes on 5.10, muhotkey's power key, N64/Saturn/DC in play and power
draw on both; then ROCKNIX mainline + Panfrost; then the decision with
the numbers. Test data: `build/logs/m19`, `build/m19/out` (Image,
modules), `build/m19/libmali`.
