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
2026-11-28** (the user runs `build/release/publish-v1.1.2.sh`); v1.1.1
is GitHub's latest until then. m13e is the recovery image. **Now: P1
upstream parity (decision 54), M14–M18 as one checkpoint**: M14–M17
done to T2 (T3 round 1 done 2026-11-28, its fixes in m16c), M18
(RetroArch done to T2; Bluetooth open). Plan: roadmap.md (P1 parity
with MustardOS 2606.0, P2 GPU/kernel base, P3 extra standalone
emulators).

## Device and bench

- **Bench (2026-11-29, M14–M17 checkpoint 2):** **test128 in slot 1**,
  p2 = `test128-m16c` (trial-root T2: `t2-m16.sh` 12/13 + C64 50.18 Hz
  on the rerun, `t2-ext-launchers.sh`, RetroArch lr-fceumm, MP3; written
  by write-p2; p2-previous = m16b plus install-rootfs changes, in
  `MUOS/trial`). p3 as before plus Extras (vTree Gold, 2048 Plus,
  RetroArch data, mReader, XRoar, Crisp, OpenBOR), Pyxel 3.0.5 in
  `MUOS/port/pyxel` (pip test), armgba/gpSP/mGBA/Stella from Core
  Management, background music, T2 content in ROMS/{MEDIA,BOOKS,OPENBOR,
  COCO}, Dashboard and Local DNS on. original32 (out) holds the public
  v1.1.2 candidate 2. Wi-Fi dongle 0bda:c820 in the only USB-C port (a
  hub or an LED keyboard browns it out; USB tests swap one device at a
  time).
- **Device:** R35S Panel 0 (DT model R36S-V12 2023-08-18 Panel 0), the
  bench card in slot 1 (mmcblk0 by DT alias), slot 2 empty. `user_init` = 0, time
  zone −03. Access, identity and card layout: procedures.md.
- p1 `bootlogo.bmp` = the press-kit logo (`d6e6d189…`).
- **Boot records** (both cards): main = `Image-494d1c3d5ebd` + a Panel 0
  DTB; p1 has all 16 undervolt DTBs, the 21 distinct model DTBs and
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
| **`dist/firmware/test128-m13e.img.zst`** (raw `011bcc4f…`, p2 `e80f5be2…`, `build/m3a/test128-m13e.p2.img`) | M13 + the v1.1.2 T3 round 1 fixes | **recovery since 2026-11-28** (m12f retired); on the test128 p2 |
| `dist/firmware/MustardOS-R36S-port-v1.1.2.*` (raw `166bccec…`, p2 `87992779…`) + `build/release/MustardOS-R36S-port-v1.1.2-source-{1,2}.zip` | v1.1.2 public (83976bf, the m13e rootfs), 45 checks | T3 round 2 ok 2026-11-28; **to publish** (delete the local files after) |
| (v1.1.1 public, m12f) | on GitHub (release, latest; raw `d5187bd2…`, p2 `4068786a…`); local files and m12f retired | T3 ok 2026-11-27 |
| (v1.1.0 public, m10a) | on GitHub (release); local files and m10a retired 2026-11-27 | T3 ok 2026-11-26 |
| (v1.0.0 public, m9k) | on GitHub (release); local files and m9k retired 2026-11-26 (m10a recovery) | T3 ok 2026-11-26 |
| (v1.0.0-rc2 public) | on GitHub (pre-release); local files deleted 2026-11-26 | T3 ok 2026-11-25 |
| `dist/firmware/test128-m16c.img.zst` (raw `3dbf5b88…`, p2 `4ab61243…`, `build/m3a/test128-m16c.p2.img`) | M14–M17 checkpoint 2 (T3 round 1 fixes, external launchers) | on the test128 p2 since 2026-11-29; trial-root T2 ok; T3 round 2 pending (m16b retired) |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |

5/5 versions in `storage-retention.json` (M2, p4test, m13e,
v1.1.2-public, m16c; m16a, m16b, m12f, m13b–m13d and earlier retired). `build/release`:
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
- **p2 space:** 1 GiB, 87 MB free (m16c).

## Decisions for the user

- Which [emulator-survey.md](emulator-survey.md) items go into P3
  (decision 53, after P2).
- Bluetooth (the last P1 item besides Direct Link): it needs a USB
  Bluetooth dongle, which takes the only USB-C port (no Wi-Fi meanwhile,
  unless a Wi-Fi + Bluetooth combo adapter). Recommendation: leave it for
  later unless the user has or buys a dongle (RTL8761B-based ones work
  with mainline btusb); then go to P2 after the v1.1.3 checkpoint.

## T3 queue

Round 1 (m16b) done: results and fixes in milestones.md (M14–M17).
Round 2 (m16c, 12 items, answered 2026-11-29) done. Fixes (2026-11-29,
on the bench by install-rootfs, T2 each; in the next image):
1. mReader froze: upstream's GPTOKEYB links libinterpose into the
   read-only /usr/lib, so gptokeyb2 never started (no buttons). Post-build
   link; T2: gptokeyb2 runs, Esc (Select) closes the reader.
2. Wi-Fi after the R2+L2+Start reboot: the known warm-reboot case (1 in
   7); the boot's log was lost to later reboots. Now each boot keeps
   `network.log` in its `system.prev*` folder. **T3: report the next miss.**
3. Pyxel and the other upstream launchers (mReader, Crisp, XRoar,
   OpenBOR) run as a session: Fn+Start and R2+Select+B close them; stray
   gptokeyb2 stopped after (T2: Pyxel and mReader quit to the menu).
4. RetroArch: A/B swapped (upstream's device map has A = button 0; our
   pad's A is BTN_EAST = 1: post-build swap) and the first start of each
   boot ran on an empty config (no `/root/.config` for upstream's link: S91
   creates it). T2: fresh start shows icons, A opens, B goes back.
5–6. Mount USB and Restore PortMaster: Restore/Storage task scripts were
   0644 and muxtask execvp()s them. 0755 + a check-rootfs-contract check.
   T2: both run (no pendrive: "No USB storage is connected").
7. Core Management "Update" on 50 bundled cores: our pinned commits are
   at or ahead of upstream's builds (GitHub compare), so "update" was a
   downgrade. `core-upstream-sha256.txt`: installed while upstream offers
   that build. Left on "Update": hatari, melonds, np2kai, scummvm,
   snes9x2005_plus, tic80, yabasanshiro (not comparable).
8. Doom: upstream's form is a folder `NAME.doom` holding the WADs
   (muxplore lists it as one game); the bench had `Freedoom/` (my M17
   test layout). Renamed: DOOM lists "Freedoom", A starts it.
9. NES crt-dreams + warm_tone in play: the shader (the filter costs
   nothing) under schedutil left the Mali at 400 MHz: 17.8 ms frames (57
   fps), audio queue ~14 ms vs 34 ms low water (the crackle). muxretro
   patch 0006 + `muos-shader-floor`: GPU floor at the top OPP while a
   colour shader is live (muos-boost keeps it, the frontend drops it after
   the content). T2: 16.70 ms, audio queue 38 ms, floor back to 400 MHz
   in the menu. Release muxretro re-pinned.
10. Screenshot: black at once, ~0.3 s fade back.
Round 2 OK: 1 credits with music, 2 global music, 3 screenshot saved, 9
PPSSPP/ScummVM apps, 12 Extras tasks; 8 OpenBOR postponed. `muos.local`
fails in Firefox-based browsers (known issue).

**Round 3 (next image, pt-BR paths):**
1. Explorar conteúdo → BOOKS → t2-book.txt: o direcional rola o texto;
   Select fecha e volta à lista; abra de novo e saia com Fn+Start.
2. Explorar conteúdo → PYXEL → megaball.pyxapp: Fn+Start fecha e volta à
   lista (repita com R2+Select+B: também fecha).
3. Aplicativos → RetroArch logo após ligar o console: ícones no menu, A
   entra, B volta; sair com Fn+Start.
4. Explorar conteúdo → NES → Super Mario Bros. 3 com o shader + filtro de
   antes, jogando de verdade ~1 min: som limpo, sem estalos.
5. Explorar conteúdo → NES → um jogo, X+L2+R2: a tela apaga de uma vez e
   volta rápido (efeito "foto"); a captura aparece em Informações →
   Capturas de tela.
6. Configurações → Núcleos (Gerenciar núcleos): os núcleos da imagem
   aparecem como instalados (só hatari, melonDS, np2kai, ScummVM,
   snes9x2005 plus, TIC-80 e YabaSanshiro ainda como "atualizar").
7. Explorar conteúdo → DOOM: aparece só "Freedoom" (sem freedoom1); A
   abre o jogo.
8. Ferramentas de sistema → Tarefas → Tarefas de restauração → Restaurar
   PortMaster (com Wi-Fi): termina com "PortMaster restaurado".
9. Pendrive (dongle fora, pendrive na porta, 15 s): Ferramentas de
   sistema → Tarefas → Tarefas de armazenamento → Montar armazenamento
   USB externo: conclui; Explorar conteúdo mostra o USB. Tire o
   pendrive e recoloque o dongle sem reiniciar.
10. Wi-Fi: se o dongle não conectar depois de um R2+L2+Start, avise (o
    log dessa inicialização agora fica guardado).

## Current milestone: M14–M18 — P1 upstream parity, checkpoint 2

Done to T2 (details per item in milestones.md, M14–M17): hotkeys,
Restore tasks, music/credits/shaders/filters, mucredits, muxterm +
Frotz, blueMSX/C-BIOS; web services (Dashboard, Local DNS, ttyd,
Syncthing), KMS grab (Remote View, in-game screenshots), USB storage/
audio/Ethernet (single-port T2 pending with the user), Storage screen;
30 cores + Core Management (installed state fixed); Wasabi; Extras
(vTree Gold, 2048 Plus, Java, RetroArch data, mReader, XRoar, Crisp,
OpenBOR); RetroArch v1.21.0 (app + lr-* runtime + tasks).

Since m16c (installed on the bench by install-rootfs, T2 each; in the
next image): Pyxel (Extras → Install Pyxel, `muos-pyxel`), Doom/
Wolfenstein provisioning and EasyRPG content (upstream's rules),
MIDI soundfonts (Extras, muos-extra merge mode), Applications → PPSSPP
and ScummVM. EasyRPG and Zelda Classic cores come from Core
Management (upstream's builds), as the other "extra" systems.

Remaining P1: Bluetooth (decision above), Direct Link (hidden, needs a
second console). Next: the round 2 fix list (T3 queue) → a new image → the v1.1.3
public candidate (the user's call to publish), then P2.
