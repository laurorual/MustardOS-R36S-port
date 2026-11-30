# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones: [milestones.md](milestones.md) (M1–M7 in
[archive/](archive/milestones-m1-m7.md)); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M13 done; **v1.1.2 published
2026-11-28** (GitHub's latest). m20c is the recovery image. **Now: M20,
v1.1.3 (P1 upstream parity, M14–M20)**: T3 rounds 1–6 done; round 6's
fixes in **test128-m20f** (kernel 0014 promoted on the bench, p2 on the
trial root) and the **public v1.1.3 candidate** rebuilt from it (published
by the user after round 7 with `build/release/publish-v1.1.3.sh`; its
source zips and the script's commit are redone then). P2 (M19, kernel measurement) paused.
Plan: roadmap.md (P1 parity with MustardOS 2606.0, P2 GPU/kernel base,
P3 extra standalone emulators).

## Device and bench

- **Bench (2026-11-30, M20):** **test128 in slot 1**, p2 =
  `test128-m20d` (trial-root T2: `t2-m20.sh` 21/21, `t2-m16.sh` 13/13,
  `t2-t3r2.sh` 18/18, `t2-t3r3.sh` 5/5; written by write-p2 2026-11-30;
  p2-previous = m20c in `MUOS/trial`; Hoopervania installed in Ports), kernel `Image-ee0f169774b0` (patch 0012) promoted to
  main by `muos-boot-sync`. p3 as before plus Extras (vTree Gold, 2048
  Plus, RetroArch data, mReader, XRoar, Crisp, OpenBOR), Pyxel 3.0.5 in
  `MUOS/port/pyxel`, armgba/gpSP/mGBA/Stella from Core Management,
  background music, T2 content in ROMS/{MEDIA,BOOKS,OPENBOR,COCO,PYXEL},
  `ROMS/DOOM/Freedoom.doom/`, Dashboard and Local DNS on. Battery
  capacity: Auto, learned 2434 mAh (full charge 2026-11-29). Bluetooth
  pairings store `MUOS/port/bluetooth` (ext4 p3). original32 (out) holds
  the public v1.1.2 candidate 2. Wi-Fi dongle 0bda:c820 in the only
  USB-C port (a hub or an LED keyboard browns it out; USB tests swap one
  device at a time).
- **Device:** R35S Panel 0 (DT model R36S-V12 2023-08-18 Panel 0), the
  bench card in slot 1 (mmcblk0 by DT alias), slot 2 empty. `user_init` = 1 (the trial guards in `MUOS/init`), time
  zone −03. Access, identity and card layout: procedures.md.
- p1 `bootlogo.bmp` = the press-kit logo (`d6e6d189…`).
- **Boot records:** test128 main = `Image-ee0f169774b0` (0012), previous
  = `Image-494d1c3d5ebd`, + a Panel 0 DTB (original32: `494d1c3d5ebd`); p1 has all 16 undervolt DTBs, the 21 distinct model DTBs and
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
| **`dist/firmware/test128-m20c.img.zst`** (raw `e652e245…`, p2 `a6dc3dfe…`, `build/m3a/test128-m20c.p2.img`) | M20, v1.1.3 parity | **recovery since 2026-11-30** (T3 round 5: only small problems, fixed in m20d; m17a and p4test retired); p2-previous on test128 |
| `dist/firmware/test128-m20d.img.zst` (raw `198f258d…`, p2 `0a16fa29…`, `build/m3a/test128-m20d.p2.img`) | round 5 fixes | T3 round 6: battery, BT volume/pairing, port pad mapping and 32-bit volume bar (fixed in m20e) |
| `dist/firmware/test128-m20f.img.zst` (raw `61e3afa4…`, p2 `c8e23e69…`, `build/m3a/test128-m20f.p2.img`) | round 6 fixes (kernel 0014, tun) | trial-root T2; T3 round 7 |
| `dist/firmware/MustardOS-R36S-port-v1.1.3.img.xz` (+ `.p2.img.gz`, raw `9c59afe8…`, p2 `090f4b69…`) | public v1.1.3 candidate (m20f rootfs, Bluetooth firmware) | check-public-image ok; publish after round 7, then delete |
| (v1.1.2 public, m13e) | on GitHub (release, latest; raw `166bccec…`, p2 `87992779…`); local files and m13e retired 2026-11-29 | T3 ok 2026-11-28 |
| (v1.1.1 public, m12f) | on GitHub (release); local files and m12f retired | T3 ok 2026-11-27 |
| (v1.1.0, v1.0.0, v1.0.0-rc2 public) | on GitHub; local files retired | T3 ok 2026-11-25/26 |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |

5/5 versions in `storage-retention.json` (M2, m20c, m20d, m20f,
v1.1.3-public; m17b and m20e retired 2026-11-30, p4test, m17a, m20a,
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
  with the spare card (closed); no controllable LEDs; DDR devfreq not
  synced to the VOP.
- **Trial root:** p3 can't be unmounted at shutdown while it runs.
- **p2 space:** 1 GiB, ~100 MB free (m20).
- **THIRD-PARTY generator:** `third-party.sh` lags the hand-edited M20
  lines of THIRD-PARTY.txt (armhf, Bluetooth, core pins); regenerating
  now would drop them: bring the script up to date before using it.
- **Bluetooth controllers:** pairing was hardened (m20d) but no
  controller has paired yet on the bench (round 6).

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
- Which [emulator-survey.md](emulator-survey.md) items go into P3
  (decision 53, after P2).

## T3 queue

Rounds 1–6 done (m16b, m16c, m17a, m17b, m20c, m20d): results and fixes
in milestones.md (M14–M17 and M20 entries).

**Round 7 (test128-m20f; then the public v1.1.3 on original32):**
1. Bateria: console desligado no carregador durante a noite; ligar sem o
   carregador: 100 %.
2. Fone BT conectado (Configuração → Conectividade → Bluetooth): o
   primeiro Vol+ aumenta (não abaixa); Vol+/Vol− no menu e num jogo
   mudam o fone com a barra; o máximo é o volume do próprio fone.
3. 8BitDo em modo Bluetooth e pareamento, Configuração → Conectividade →
   Bluetooth → Buscar dispositivos Bluetooth → escolher o 8BitDo
   (até ~1 min): pareia e mexe no menu. Se falhar, só avisar (o log traz
   a resposta do Bluetooth).
4. Explorar conteúdo → Ports → Hoopervania: A/B certos, barra de volume
   aparece; o mesmo em MEGA MAN Sunrise e Doukutsu-rs.
5. Opcional: Configuração → Configurações perigosas → Máximo do
   processador → 1512 MHz; Hoopervania: FPS (voltar a 1296 depois).
6. Dois consoles na mesma rede Wi-Fi (o segundo com a imagem do port):
   um jogo de GB com 2 jogadores (Gambatte) nos dois; FN (menu de pausa)
   → Game Link → Modo Link: Anfitrião num, Cliente no outro com o
   Endereço do host (IP do primeiro): o link conecta. Opcional: Netplay
   pelo mesmo menu.
7. Imagem pública `MustardOS-R36S-port-v1.1.3.img.xz` no original32
   (slot 1, test128 fora ou no slot 2): primeiro boot, Instalar exFAT,
   menu em pt-BR, Wi-Fi, Bluetooth com o fone.

## RESUME HERE (paused 2026-11-30 ~14:30 for a host reboot)

Exact step when paused: debugging `t2-m16.sh` on the **m20f trial root**
(bench booted with `/etc/muos-root-trial`, p3 `MUOS/trial/rootfs.img` =
m20f, sha `c8e23e69…`; main p2 still m20d). Its game checks fail (NES,
Cave Story, MSX, Stella: `hz` ≤ 49 or empty from
`/run/muos/storage/pickles/performance.csv`, C64 passed once), though a
hand-run NES launch showed 60 fps; m20d passed 13/13. Was running the
suite's `game` function with `set -x` (scratchpad script, lost on
reboot: re-create from `t2-m16.sh` lines 22–38 + `t2-game.lib.sh`).
A test game may still be open on the device: `device.sh run
'/usr/libexec/muos-press fn+start'` first.

m20f trial-root T2 otherwise: t2-t3r6 6/6 (after the kernel check was
fixed to look at the p2's shipped Image), t2-m20 22/22, t2-t3r2 18/18,
t2-t3r3 5/5 (logs `build/logs/m20/*-m20f.log`).

Remaining, in order:
1. Find the t2-m16 game failure (m20f regression vs a test artefact:
   compare with m20d's `performance.csv`; suspects: the levelbar preload
   by name in `muos-frontend`, `muos-volume-step`). Fix → m20g if needed
   (retire m20f, rebuild public).
2. Re-arm the trial root on the main root, then
   `muos-root-trial write-p2 /userdata/MUOS/trial/rootfs.img c8e23e69e5ee7d406bee97e66454294cf3483f1759b7547b37830e786b075e1d`
   (pre-authorized); after it, muos-boot-sync installs kernel
   8ce580b6 (patch 0014). Never overwrite `MUOS/trial/rootfs.img` while
   on the trial root.
3. Commit, final STATUS (bench = m20f), send round 7 (T3 queue below) by
   Telegram (chat 64458451) with the end-of-milestone report.
4. After round 7: recovery promotion, source zips + publish script's
   commit redone, the user publishes.

## Current milestone: M20 — v1.1.3, upstream parity completed (P1)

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

Progress (2026-11-30): T3 rounds 5 and 6 done; round 6's fixes in
test128-m20f (kernel 0014 on the bench; p2 trial-root T2) and the public
candidate rebuilt from it (milestones.md M20). Left: T3 round 7; then
write-p2 of m20f, recovery promotion, the source zips and the publish
script's commit redone, and the user runs
`build/release/publish-v1.1.3.sh` (the agent's git push is refused by
the environment; the user publishes only after testing) and the public
files are deleted (retention `v1.1.3-public`). Next: M19 (P2) resumes.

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
