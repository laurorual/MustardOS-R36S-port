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
2026-11-30** (GitHub's latest; P1 upstream parity, M14–M20). m20h is the
recovery image. **Now: M22, v1.2.0 (rg351v clone models, decision 69)**:
the user's clone runs `test128-m22c` from a fresh flash (selector on the
PC, first start on the Panel 0 DTB, model switch, menu with buttons,
sticks and sound; 2026-11-30); the bench R35S passed T2 on m22c. Next:
LEDs, the v1.2.0 public candidate and its T3. P2 (M19) after M22.
Plan: roadmap.md (P1 parity with MustardOS 2606.0, P2 GPU/kernel base,
P3 extra standalone emulators).

## Device and bench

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
  test128-m22c and lives in the user's clone (decision 70; SSH by the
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
| `dist/firmware/test128-m20g.img.zst` (raw `fdc2605f…`, p2 `7e0301ed…`, `build/m3a/test128-m20g.p2.img`) | round 7 fixes | T3 round 8: bench items ok; public Install exFAT looped (fixed in m20h); p2-previous on test128 |
| **`dist/firmware/test128-m20h.img.zst`** (raw `b2cd354b…`, p2 `2ec64acf…`, `build/m3a/test128-m20h.p2.img`) | v1.1.3 (round 8 fix: no content seeds in the first boot) | **recovery since 2026-11-30** (T3 rounds 8–9 ok, battery item pending; m20c retired); on the test128 p2; all T2 suites ok |
| `dist/firmware/test128-m22c.img.zst` (raw `bec4a837…`, `build/m3a/test128-m22c.p2.img`) | M22 clone bring-up (clone models + U-Boot DTBs, muinput clone profile + stick remap, Panel 0 DTB with LDO1 on, S95/muos-model fixes) | original32 in the clone: fresh-flash flow OK 2026-11-30; bench T2 pending |
| (v1.1.3 public, m20h) | on GitHub (release, latest; 8 assets checked); local files and source zips deleted 2026-11-30 | T3 ok 2026-11-30 |
| (v1.1.2 public, m13e) | on GitHub (release, latest; raw `166bccec…`, p2 `87992779…`); local files and m13e retired 2026-11-29 | T3 ok 2026-11-28 |
| (v1.1.1 public, m12f) | on GitHub (release); local files and m12f retired | T3 ok 2026-11-27 |
| (v1.1.0, v1.0.0, v1.0.0-rc2 public) | on GitHub; local files retired | T3 ok 2026-11-25/26 |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |

4/5 versions in `storage-retention.json` (M2, m20g, m20h, m22a;
v1.1.3-public retired 2026-11-30, m17b, m20c, m20d, m20e and m20f retired 2026-11-30, p4test, m17a, m20a,
m20b, m13e and earlier before).
`build/release`: notes and publish scripts of v1.1.1/v1.1.2 (templates),
`v1.1.3-notes.md`, `publish-v1.1.3.sh` (pushes main, tags a commit,
creates the release, uploads 8 assets; its commit still `e6ba20b`) and
the m20d-era v1.1.3 source zips (1.9 + 1.1 GB): both redone after
round 7, before publishing.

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

## T3 queue

Rounds 1–8 done (m16b, m16c, m17a, m17b, m20c, m20d, m20f, m20g): results and fixes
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

**Round 9 (the public v1.1.3 on original32; bench test128-m20h):**
1. Bateria: console desligado no carregador durante a noite; ligar sem o
   carregador: 100 % (pendente).
2. Imagem pública nova `dist/firmware/MustardOS-R36S-port-v1.1.3.img.xz`
   no original32 (Etcher; slot 1, test128 fora ou no slot 2): primeiro
   boot → idioma/fuso → Instalar exFAT → reinicia sozinho e chega ao menu
   (não volta ao first boot).
3. No original32 depois disso: menu em pt-BR, Wi-Fi conecta, Bluetooth
   com o fone, uma música de fundo toca no menu, Explorar conteúdo → Cave
   Story aparece e abre.

## Last milestone: M20 — v1.1.3, upstream parity completed (P1, published 2026-11-30)

Goal: close every difference of upstream-gap.md "Final comparison"
(decisions 57–66) and publish as v1.1.3. Items:
1. Battery Capacity row order (round 4 item 4).
2. Core Management: the 7 cores newer than upstream's build never show
   "update" (core-upstream-sha256.txt; a rule for any bundled core whose
   remote build is older).
3. Updates without performance cost: RetroArch v1.22.2, the 13 cores with
   new commits (fps smoke each; a slower one keeps its pin), language
   pack 2026-11-27 + Hebrew/Maltese.
4. Bluetooth on the RTL8821CU (btusb/btrtl, rtl_bt firmware, bluez,
   upstream's bt_*.sh/S75bluetooth, `board/bluetooth=1`, A2DP through
   PipeWire, controllers, Bluetooth Report task).
5. armhf userland for 32-bit PortMaster ports (`/lib32` + loader,
   gmloader-class smoke).
6. Missing upstream scripts/binaries: swap.sh (Swapfile/Zramfile), idle.sh
   (idle inhibit), irq.sh, fixdisk.sh, joycal.sh, RetroArch Network Wait,
   mulookup, muxmessage, muremap, Toggle Ethernet task.
7. Hardware-less settings visible but unavailable (HDMI, RGB/LEDs,
   rumble, colour temperature, lid, D-pad swap…) like Wi-Fi without the
   dongle.
8. Direct Link: kernel FunctionFS + TUN, mulink, usb_gadget.sh, the row
   shown (T3 with a second console).
9. T2 of the never-tested functions (Netplay, RetroAchievements, cheats,
   run-ahead, macros/turbo, screensavers, launch splashes, passcode,
   kiosk, theme downloader, Community News, proxy/static IP); the rest
   into round 5.
10. Image, trial-root T2, the public image as v1.1.3; T3 round 5.

Progress (2026-11-30): T3 rounds 5–9 done (battery-while-off check
still pending: a hotfix if it fails). m20h on the bench p2 and recovery;
the public v1.1.3 (m20h rootfs) T3 ok on original32; source zips
redone (repository at `65345d7`), `build/release/publish-v1.1.3.sh`
tags `65345d7`. Left: the user runs the publish script; then the public
files are deleted (retention `v1.1.3-public`, the source zips) and M20
closes. Next: M22 (below), then M19 (P2).

Progress (2026-11-29): items 1–8 done to T2 on the trial roots of
test128-m20b and m20c (details in milestones.md M20). Fixes from
the m20a trial: btrtl drops the dongle's old firmware after a warm
reboot (kernel 0013, btrtl.ko through `build-boot.sh extra-modules`);
zram through sysfs (util-linux 2.40 `zramctl --reset` hot-removes
zram0); S77muos-gadget (configfs + libcomposite + usb_f_fs: ADB up,
Wi-Fi unaffected); the UI on all CPUs whoever starts it (a restart from
SSH had pinned every game to CPU3). PSP God of War 15.4 swaps/s (M19
baseline 15.3). Item 9: what needs no account or second console is
covered by the suites; Netplay/RetroAchievements/screensavers/passcode
go to round 5 (optional row) or wait for a second console (Direct Link,
Netplay). Item 10: m20c written to p2 (write-p2, then t2-m20 20/21:
all but the trial-root check); round 5 sent; after it: recovery
promotion, the public v1.1.3 image, source zips and release notes when
the user decides. Decision 67 (p2 may grow): not needed (~100 MB free).

**Next: M22 — rg351v clones (decision 69; v1.2.0 if the clone works).**
Findings (2026-11-30, host only): the clone's stock card (read-only copy,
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
