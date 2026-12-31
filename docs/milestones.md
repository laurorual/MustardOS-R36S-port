# Completed milestones

Results and checklists of finished Phase 5 milestones, moved out of
[STATUS.md](STATUS.md). Newest first. The C1–C122 history is in
[archive/phase4/](archive/phase4/README.md).

## M25 — MustardOS 2612 Supernova, v2.0.0 (2026-12-29/30; T3 pending)

Decisions 118–121. Pins: frontend `95a0250522`, internal `d6fe7afd8c` (the
newest official patch, checked again on 2026-12-30), `build/m25/upstream`.
- **SDL 2, not SDL 3:** a tie in 2D and PS1, SDL 3 dearer on N64 (78 % of a core
  against 69 %). Idle menu 0 % CPU (v1.3.4.3: 8 %).
- **Frontend and Pickles** (`port/patches/supernova`): the port's screens on
  2612's mux library; every device setting as a key in
  `rootfs/opt/muos/device/config`; the port's own Vulkan bridge stays (Mario Kart
  64: 59–68 % CPU, upstream's 65–77 %), upstream's is the fallback.
- **Speed against v1.3.4.3** (`t2-m25-ab.sh`, same scenes, CPU % of a core):
  NES 28 (30), SNES 34 (41), GBA 62–82 (75–87), PS1 37–64 (38–67), N64 60–76
  (59–68), all at full speed. Pickles skips repeated pictures: fewer flips in a
  still scene are no slowdown.
- **Buttons of all models** (T1/T2): `t1-model-input.py` over the 37 shipped
  DTBs, `t2-clone-input.sh` 5/5 on the bench (an imitation of the clones).
- **System scripts:** the launch loop with hooks, splashes, Switch Content and
  performance levels (`muos-governor`); `stage-supernova.sh` makes `/opt/muos`;
  `.muxupd` files refused (capability `system_update` 0); Syncthing as two
  Extras; 2606's lists, pins and MTP daemon gone.
- **Card migration** (S91 `m25-2612`, `muos-seed-share`): settings backup,
  `danger/cpu_max` 0 → 1512000, dashboard code on, `MUOS/init` copied to
  `MUOS/hook/startup`, bundled themes renewed (old ones in `MUOS/port/theme-old`),
  RetroArch's saves to `MUOS/save`. T2 with the real v1.3.4.3 data and with a
  December card carrying v1.0.0's marks; a v1.3.4.3 save state (CTR) went on at
  the same spot; m21zd boots and works over migrated data.
- **T2 on the images m25a–m25e** (pictures checked): every menu screen in
  English and pt-BR, 24 menu styles, screensavers, layout editor, Chutney,
  dashboard, archives; all standalones and the level bar; Extras installed,
  opened and left; PortMaster with five ports; official PICO-8 and Picante8; 3DS;
  sleep; 5.10 and 4.4 (N64, DC, PSP, PS1, 5/5 sleep cycles, Wi-Fi), back to 5.10.
- **A 40-minute session** (`t2-m25-soak.sh`: the menu, NES, N64, PS1 and
  Dreamcast in turn, 28 games): memory available level (786 -> 770 MB), the
  system's programs neither grow nor restart, no error.
- **The update as users do it** (Install Firmware Update, v1.3.4.3 -> m25e): 8
  minutes with the developer card's extra copy; settings, themes and hooks
  migrated, kernel unchanged.
- **A new user's first start** (`t2-fresh-card.sh`, an empty card): the installer's
  screens, Portuguese and the time zone, exFAT; then games with saves, a book, an
  Extra, PortMaster and 2/2 sleeps on exFAT. The 2606 migration on exFAT too.
  Install as ext4 over exFAT.
- **Found on the way:** `ROMS/BOOKS` for Chutney (there was no folder for it).
  SDL Sopwith (PortMaster) stays black with SDL's PipeWire driver, on v1.3.4.3
  as well: STATUS "Open problems".
- **T3 round 41** (2026-12-30, m25e): 3 to 6, 8, 9 and 11 OK (headphones,
  Bluetooth, sleep, dashboard, Chutney, MTP on 5.10); 7 (second card) and 12
  (original32) still to do. After a sleep a USB-C headphone plays on the
  speaker for a few seconds: stays so (the user).
- **Fixed after it (m25f):**
  - Alternative Theme: any choice failed (a theme's `active.txt` was on the
    read-only root); it is a setting on p3 now.
  - N64 pirry: the auto state is loaded after 5 warm-up frames (rejected before).
  - Volume and brightness icons in Pickles, all standalones and ports.
  - DraStic: a tap of Fn opens its menu (`muos-drastic-pad`).
  - DavStation's black first start: not reproduced in 15 starts; a guard
    (`muos-start-guard`) logs, ends and restarts a start without a picture.
  - OpenBOR, XRoar, Crisp Game Lib and mReader are offered as cores again and
    their install tasks say where the games go. Crisp comes without games, as
    in MustardOS (it reads `.js` games from a `games` folder).
  - gpSP's JIT, Bluetooth pairings through Install on exFAT, screenshots with
    red and blue swapped under Vulkan, log lines repeated for ever.
- **muos.local and addresses** (asked by the user): `mudns` runs while a web
  service is on and answers ordinary (unicast) queries; the Web Services list
  and pages show address, port and login. T2: a PC opened
  `http://muos.local/`, and a query from an ordinary port is answered.
- **Emulator updates** (2026-12-30): taken arqGBA 2.7 and YabaSanshiro-pirry
  `381d4ad9`. Picante8 `70ed664c` held back (hardware-findings). No change
  upstream in DavPSP, DavStation, DSperate, DraStic, PPSSPP, Flycast,
  Mupen64Plus-pirry, Pocket Native, ScummVM, RetroArch.
- **T2 of m25f** (trial root, pictures checked): the bar in all standalones and a
  port, N64 and PICO-8 resumed, DraStic's Fn menu, the guard beside a normal
  DavStation start and against a stand-in that never draws, mReader, XRoar and
  OpenBOR, Scrappy, the Web Services page, one sleep cycle; then `write-p2`.
- **T3 round 42** (2026-12-30, m25f): 1 to 4 and 6 OK (original32 updated by the
  installer app from v1.3.4.3; checked over SSH: migrations, saves, states and logs
  fine); 5 (second card) still to do, the user has no card for it.
- **The open issues before the release (m25g):**
  - #16 PrBoom: on exFAT and FAT32 no Doom game opened (`doom-provision.sh` links
    the WADs; `ln`'s error became the file name). It names them by path now
    (`port/patches/supernova/scripts`), loads one WAD when one is opened (two games in
    a folder were mixed) and puts states made with other files aside (PrBoom
    crashes on them). Wolfenstein 3D: a copy where links fail.
  - #16 EasyRPG: the core (`build-cores.sh`, `cores/easyrpg.sh`, 15 MB, its libraries
    linked in, ICU's data cut to the converters) and `ROMS/EASYRPG`.
  - #16 In Stars and Time: the volume bar dropped every frame of the pmjs engine
    (hardware-findings); reproduced and fixed with Blackmoon Prophecy Remake.
  - #19: the centre LED off on the battery screen (`muos-led hold`) and, as a
    choice, while the charger is connected (Power, `settings/led/charge`). Two-line
    consoles only: T1 and simulated.
  - The power-loss notice came after every shutdown or restart from the menu: the
    loop had ended by then and `S99muos-ui stop` left before clearing the mark.
- **T2 of m25g** (trial root, pictures checked): restart from the menu without and with the
  fix, Doom (plain, two games, `.doom` folder, hand-written runner) on ext4 and on an exFAT
  image, EasyRPG with a save kept over a restart, the Power row, the bar over the pmjs engine. On p2 since
  2026-12-30: Blackmoon played, PPSSPP and Hoopervania (32-bit) with the bar.
- **Release 2 (m25h, decision 122):** frontend `c56a9ebc`, internal `979c8972`, language
  pack of 2026-12-30. The port's patches were rebased (only their context changed); the
  seven upstream fixes carried apart are gone from the tree. Port side: Wi-Fi names with
  accents and emoji (`names()` in the network worker), Start Fresh honoured by Last Game,
  Brazilian Portuguese for the new texts, short button names in the mapping window
  (they ran over each other), Select and Start untranslated in every language, task
  messages and questions in the menu's language. New cores: SuperWhizKid (Gamate) and
  Flycast VL (Dreamcast, 71-85 % against 30-49 % for the first libretro Flycast).
- **YabaSanshiro-pirry 1.6.5** (`fab667e1`, out on 2026-12-30, asked by the user; m25i):
  the port's patch applies as it is; Sonic R's race at 1008 MHz: 50.5 fps on both, a
  state of 1.6.4 loads.
- **T2 of m25h** (trial root, pictures checked): the new Advanced rows saved, the low
  storage question with the card really full (cancel, launch anyway), 12 + 8 quick presses
  and a press right after a screen opens all counted, Press to Hold in Contra, the motion
  test (60.0 fps, none late), theme list and a theme download, a Wi-Fi scan, the
  RetroArch save import, a Gamate game (PaddleMate, built from the core's examples), Doom,
  EasyRPG, Tekken 3, GoldenEye, PPSSPP and Hoopervania with the bar, one sleep in a game.
- **Round 43 (the user, m25i, 2026-12-30):** 1 to 3 and 5 to 11 OK, 12 waits for a
  second card. 4 failed: Doom started at its title after Fn+Start. Asked for: save
  states in EasyRPG, one Flycast in Pickles (decision 123).
- **m25j, the answers to round 43:**
  - Doom: the state was saved and loaded, but PrBoom's pending "start the title loop"
    (`advancedemo`) replaced it on the next tic. `cores/prboom/0002`.
  - EasyRPG has save states (`cores/easyrpg/0001`), made of its own save format: the
    map, running events and pictures. What a save can't hold (message, choice, battle,
    shop, inn, name entry) goes back to just before the command that opened it. Also the
    translation in use; the logos are skipped. 1 MiB fixed, about 5 KB used in the test
    game. Pickles' `coreinfo` allows them.
  - The libretro Flycast left the image (`DROP` in `core-manifests.py`, migration
    `removed-cores-123`); Naomi and Atomiswave default to Flycast VL.
  - The battery counter that falls while off (#19): kernel 0017, 5.10 0008.
  - Found on the way: Fn+Start did not leave **RetroArch** at the first press.
    Release 2's `retroarch.cfg` says `confirm_quit`, our 1.22.2 only knows
    `quit_press_twice` (default on, its notice is hidden): set in
    `retroarch.device.cfg`. The other names 1.22.2 doesn't know change nothing we use.
  - EasyRPG crashed when it was closed in a battle (upstream's own bug: the battle was
    freed after the party); the scenes now go first.
- **T2/T1 of m25j** (pictures checked): Doom goes on where it was left and plays; EasyRPG
  on the console: same place after Fn+Start, on another map too, quick save and load
  inside the game; on the host: a save in a shop and in a battle goes back into them. The
  Dreamcast list has Flycast VL, Flycast v2.7 and DavCast; the migration on made-up files.
  Gauge: on 5.10 a real power-off of 32 min with the counter lowered kept 70 % (the old
  driver: 39 %); on 4.4 a normal start and a game only.
- **Round 44** (the user, 2026-12-30): 1 to 5 OK. **Battery, for real:** 47 % when switched
  off at 19:57, 47 % at 22:04, although the counter fell by itself again (1161 -> 479 mAh,
  about 19 %) and the voltage said 67 %; the off counter ran at 1/9 (14 min for 127), as on
  cbox93's. RetroArch's menu did not open for the user (Fn+X, upstream's shortcut, does in T2).
- **m25k:** a tap of Fn opens and closes RetroArch's menu, as in Pickles (`retroarch/0002`:
  counts when Fn comes up with no other button, volume key or new brightness level in
  between), and Fn+B pauses (`scripts/0002`, once per card). The volume and brightness bars
  always showed in its games, not over its menu: MustardOS's own patch (the old
  `retroarch/0002`, `overlay.disable`) hid them there; it is dropped, Pickles shows them over
  its menu too. T2 with pictures (NES, SNES, Applications -> RetroArch): Fn tap, Fn+X, Fn+B,
  Fn+Y, Fn+R1, Fn+L1, Fn+R2, Fn+L2, Fn+Start in a game and with the menu open, both bars in
  both places; Fn+Volume does not open the menu.
- **Round 45** (the user, 2026-12-30): OK. m25k is the recovery image; m21zd retired. **v2.0.0 published**
  the same day by the user (tag on `f97f040`).
- **PortMaster "does not update" (#20): not our fault.** The download in the reporter's photos is
  the port pictures; stable is still 2026.06.23. The beta channel installs 2026.12.16-1557
  and its new menu works here (also the install step on exFAT).
- **Not tested:** MustardOS's theme updates (its list has no versions yet);
  a second card on 2612 (T3); Device Link with a second
  console; any other model.

## Hotfix v1.3.4.3 (published 2026-12-29, m21zd)

Decision 115: every recent user issue but #17, then the test for #17.
- **Battery screen when the charger starts the console** (#11, #19):
  `muos-charge` + `muxcharge`; confirmed by the reporter (R36S-V20 2025-12-05)
  with the test package. The system runs behind it; after a shutdown with the
  cable in the console is really off, so nothing is shown.
- **SDL3-on-SDL2 ports** under the volume bar (#16), **`skip.ini`** (#11),
  **Design Capacity** (#15).
- **Fn+Start on a port:** `muos-standalone-quit` signals everything in the
  session but the launch script and its `tee`; the script then has 5 s to end by
  itself. A launcher that became the program (`exec`) is ended as before.
- **Scrappy over USB tethering** (#18): `muos-scrappy tether` adds `usb0` and
  `usb1` to its interface list, after an install and before each start.
- **T2 on m21zc** (trial root, pictures checked): Design Capacity 3000 after
  the setting; five save files hidden in a PSP folder; battery screen (start
  simulated), Start to the menu; four made-up sessions (a game that saves, one
  that ignores SIGTERM, a script that never ends, an `exec` launcher);
  Hoopervania and Power Bomberman ended in 1.7 and 2.6 s, the latter's zram
  removed by its own script; Scrappy 8 opens with the edited file; NES, N64, PS1
  and PSP games start and quit.
- **Charge while switched off** (#19, decision 117; kernel-5.10 0007, kernel
  0016): the gauge driver wrote the stored capacity back over the counter when
  the gain was under 10 % of the FCC. R35S on 5.10: 10.9 min off on the charger,
  2027 -> 2204 mAh, 79 -> 86 %. On 4.4 only the start and a restart.
- **Round 40 (the user): passed** on test128 and original32 (the public update,
  by the installer app): Scrappy with a phone, Fn+Start, a game and a port.
- **Not tested:** the gauge fix on the reporter's R36S-V20.

## Hotfix v1.3.4.2 (2026-12-28, m21zb)

Decision 114: the kernel fix first, then one hotfix with every problem
reported since v1.3.4.1. Published 2026-12-28.
- **Clones on 5.10** (#11, #13): a muinput profile of their own (volume keys
  from "muos-adc-keys") and the stick multiplexer's pin on the two "Variant 2
  Panel 1" models. Confirmed by both reporters with test packages; the R35S
  runs only `t2-clone-input.sh` (an imitation of the clone's inputs).
- **Kernel with `CONFIG_COMPACTION`** (hardware-findings "Memory compaction"):
  `t2-fragmem` 3 of 3 alive, 0 of 3 on the old kernel; same speed, 4 of 4
  sleep cycles, 4.4 and back.
- **Wi-Fi signal** (#15, `/usr/bin/iw`), **`ARCHIVE` and `MUOS/update`** (#12).
- **T2 on m21zb:** trial root, then the real update path (`muos-update` from
  v1.3.4.1, about 6 minutes, new kernel promoted); PSP, PS1, N64, NES and
  Dreamcast games, the menu screens.
- **Round 39 (the user): passed** on test128 and original32 (the public
  v1.3.4.2, updated from v1.3.4.1); no errors in the logs. The long game by the
  agent: Power Bomberman, 31 min of battles, mean 29.6 fps, no OOM kill.
- **Not tested:** the LED part on a clone.

## Mupen64Plus-pirry in Pickles, the N64 default (2026-12-26, m21z)

Decision 109; numbers: emulator-survey "Mupen64Plus-pirry against Rice".
- **Pickles runs Vulkan cores** (muxretro patch 0008): the core draws on its
  own Vulkan device, the frame is copied into a buffer GL shows, so the pause
  menu, level bar and colour pass are the same as for the other cores
  (hardware-findings "Sharing Vulkan images with GL").
- **The core is packed** with the author's per-game values and shader lists;
  `muos-n64-pirry` puts them on the card and turns the Rice save of each game
  into the core's (byte-identical blocks; Super Mario 64's 5 stars there).
- **4.4 kernel:** the same games open in Rice, with their saves.
- **T2 on m21z** (trial root, then write-p2; pictures checked): the folder
  default moved, a game assigned to Rice stayed; save state, load, quit and
  resume; Rice for a single game; GoldenEye 93-96 %, 34-37 new frames/s;
  NES, SNES, GBA, MD 60/60; on 4.4 Mario 64 in Rice, NES 60/60 and
  mupen64plus-next. With the same muxretro before the image: sleep and wake
  in a game, fast-forward ~2x, colour filter.
- **Round 35 (2026-12-26, the user): 9 of 9 OK**; m21z is the recovery image.
  Three remarks, answered in **m21za** (muxretro patch 0009):
  - *N64 buttons* (B jumps, Y punches, A does nothing): the core's own layout,
    as upstream and dArkOSen; kept (decision 112).
  - *Black bars coming and going* in Donkey Kong 64: the core's "Crop Black
    Border" (`mupen64plus-randzuschnitt`, on by default) cuts the game's own
    cinema bars off and stretches the rest once it sees them. Off by default
    now: the bars stay as the game draws them (41 lines through the whole
    story scene, 9 in play), and so does a game's thin black frame.
  - *Left stick on the GBA*: it is the D-pad by default in 27 cores whose
    systems have no stick (list in `settings.c`; not for cores that read a
    stick themselves: a bound stick no longer reaches the core).
  T2 on m21za: DK64's story with and without the crop, stick in GBA and NES,
  Mario 64 still analog, the setting shown and switched off in the menu;
  trial root, write-p2, normal start. **Round 36 (2026-12-27, the user): 4 of 4
  OK**; m21za is the recovery image.
- **Round 38 (2026-12-27, the user): 3 of 3 OK**, the installer app v0.1.1 and
  its log, on the PC and the phone (the reader pulled out during a write too).
- **Round 37 (2026-12-27, the user): 5 of 5 OK**, the public v1.3.4.1 on
  original32 (exFAT), updated from the installer app; no errors in its logs.
- **Not tested:** a long play, SRAM/flash and memory pak saves
  inside a game (checked as bytes only).

## 3DS games in ROMS/3DS, two old cores out (2026-12-26, m21x, m21y)

**Round 33 on m21w (the user): 7 items, 6 OK**; m21w is the recovery image.
Item 6: Super Mario 3D Land in `ROMS/Ports/Pocket Native` had no core and no
way to choose one. Decisions 106 and 107.
- **Ports in a subfolder:** the menu gives a core by the folder's own name and
  otherwise takes the parent's `core_recursive.cfg`, which Ports lacked. S91
  now seeds it.
- **3DS:** `muos-3ds`, `muos-3ds-task.sh`, core "Pocket Native (External)" for
  the folder 3DS, texts in 31 languages (procedures "3DS games"). T2 through
  the menu, a picture at each step: from nothing to the title screen in ~45 s
  (online) and ~40 s (zip in MUOS/update); second start ~2 s; A confirms,
  sound, Fn+Start; the save made in the Ports folder is there; the game file
  is not copied twice; a broken file says so and B goes back to the folder;
  FAT32 in a loop file (bind mount) builds, plays and leaves nothing mounted.
- **Found on the way:** Pocket Native deletes the games built in a folder
  called `pocket-native`; ours is `3ds`.
- **Flycast 2022 and PPSSPP 1.12.3 removed**; `removed-cores-106` moved the one
  game assigned to Flycast 2022 on test128 (Power Stone 2).
- **The image build kept files the port no longer ships** (the target tree is
  incremental): `build-image.sh build` now removes them.
- **Round 34 (the user): 4 of 5 OK**, another 3DS game left for later. Asked
  for the name "Nintendo 3DS" in the game list: m21y (T2 on the trial root,
  write-p2, the game started again after a normal start), the recovery image.
  The old `ROMS/Ports/Pocket Native` was deleted at the user's request.

## jokubasver's emulators, faster boot, Pocket Native (2026-12-26, m21w)

One unattended night. Decisions 102 and 103; benches: emulator-survey
"jokubasver's PPSSPP and Flycast".
- **DavOS's emulators:** no change after our pins (only README/CHANGELOG).
- **PPSSPP 2.0.2 and Flycast v2.7 (jokubasver)** built from source, the PSP
  and DC defaults; DavPSP and DavCast stay selectable. Folder defaults move by
  the migrations `p3-joku-psp` and `p3-joku-dc` (per-game choices untouched);
  the first PSP start renews `ppsspp.ini` (the old one stays as
  `ppsspp.ini.v1.20`) and copies the save states of DavPSP and 1.12.3.
  Flycast keeps its data folder (memory cards, states); its settings are
  `config/flycast/emu-v2.7.cfg`.
- **Faster boot:** first paint 17.6 → 10.9-11.5 s after the kernel's start
  (12.0 s on the very first start with its migrations); audio up at the first
  attempt in all 12 starts where it was read. No boot file,
  kernel or bootloader touched. What changed: roadmap "Faster boot".
- **Pocket Native 0.7.5:** roadmap P3; three faults of ours fixed.
- **Issue #9** (battery calibration app): analysed in the local issues file.
- **T2 on the trial root, then write-p2 and a normal start:** both
  migrations; PSP bench repeated with the image's binary (100 %, 30.5
  pictures/s, no thermal cut); sleep, wake, sound, volume bar, quit and
  resume in both emulators; NES, CTR, SM64, DavPSP and DavCast start, sound
  and quit; on the 4.4 kernel (one-shot trial): menu at 11.8 s, both new
  emulators on OpenGL, back to Vulkan on 5.10. PPSSPP opened 31 times of 31
  without the frame probe.
- **Seen, test only:** `swapstat.so` (t2-swapstat.sh) preloaded into a Vulkan
  emulator can hang it at the start: Flycast always, PPSSPP once in about ten. The
  scripts for Flycast delete it first.
- m21v (the same without the ports' cache folder) was replaced the same
  night.

## Dav v1.0.0 — DavCast and DavStation as defaults (2026-12-24, m21r to m21t)

Decisions 99-101; benches in emulator-survey.md. DavPSP needed nothing: the
port already shipped its v1.0.0. T2 on the m21r trial root (5.10): the
migrations set DC and PSX and leave per-game choices alone; the PS1 card and
the VMU are copied only when the new emulator has none in use; volume bar,
sleep, sound, quit and resume OK in both; CTR starts without a BIOS file
(OpenBIOS); NES 59.99. Then write-p2 and a normal start. On the 4.4 kernel
(OpenGL ES, one-shot trial boot) the same round trip passes: Crazy Taxi
89-99 % before and 93-99 % after the sleep, CTR 100 %.

**Round 29 on m21r, 2026-12-24 (the user): 7 items, all play; three
findings.** The 4.4 trial boot had left both emulators on OpenGL, so the
round ran without Vulkan. Fixed for m21s:
- **Vulkan did not come back after 4.4.** The launchers change it to OpenGL
  there and took that for the user's choice on 5.10. `.vulkan-off` in the
  data folder now notes who changed it (T0: four sequences; T2: both back
  on Vulkan, Crazy Taxi 95-99 %).
- **No volume/brightness bar in DavStation on OpenGL** (so on 4.4 too, which
  the T2 above had missed: its picture was lost). It uses SDL3, which has no
  `SDL_GL_GetDrawableSize`; muos-levelbar now takes
  `SDL_GetWindowSizeInPixels`. T2: both bars, OpenGL and Vulkan.
- **No bar for ~6 s after a wake**, in any emulator: `recent_wake` was also
  the guard against a second sleep. That is `wake_guard` now, and
  `recent_wake` ends with muos-suspend. T2: bar 2 s after the wake.
Not a fault: DavCast's menu is on Select (as in Flycast), not on Fn; the
checklist was wrong.

**No sound in the menu on m21s (the user, 2026-12-24, before round 30).**
WirePlumber had ended by itself 22 s after the menu came up (bluetoothd lost
its endpoints then), without a message, crash or OOM; PipeWire stayed without
a sink and the menu was silent for over an hour, as audio_check only looks
before a game. Second time (first: m20b); cause unknown. `muos-headphone`
now starts it again within ~4 s in the menu and in muxretro games, at the
same volume. In a standalone it waits for the menu: DavCast (ALSA) and the
new WirePlumber relink without end at full CPU, DavStation (SDL3) has
dropped its stream. T2 `t2-wireplumber.sh` (new).
Its first version left the console silent (the user again): it closed
"Playback Path" around the restart, and T2 only looked at PipeWire. Now it
turns the DAC down instead, and T2 reads the codec's gain. Found with it: on
5.10 a full S80 restart (audio_check, before a game) left the sound 16 dB
low until the next boot; muos-frontend sets the level again.

**Round 30 on m21s, 2026-12-24 (the user): 3/3 OK, one finding: PS1 slows
down while the volume or brightness changes.** The Vulkan bar read its
rectangle back, blended it on the CPU and waited for the GPU twice a frame:
Tekken 3 in a fight 78-85 % while it shows, 100 % without; the scripts alone
cost nothing. Now the GPU blends it in one small render pass, with no
read-back and no wait: 99-101 %. Crazy Taxi (attract demo) 89-96 -> 91-96 %,
96-97 % without the bar. Same picture; sleep, quit and resume OK in
DavStation; bar OK in DavPSP. T2 `t2-bar-speed.sh` (new): it refuses a still
picture, as the first runs had measured a paused fight (the user saw it).

**Round 31 on m21t, 2026-12-24 (the user): 2/2 OK** (m21t is recovery). For
m21u, both asked by the user:
- **Kernel oops at shutdown with a USB Wi-Fi adapter** (two pstore records of
  2026-12-24). Realtek's `rtw_dev_shutdown` calls `rtw_btcoex_HaltNotify`,
  which clears the global Bluetooth coexistence adapter, while the command
  thread may be in its 2 s periodic work with it (NULL pointer in
  `_rtw_read8`); `rtw_dev_remove` stops the thread first. The same now in
  `rtw_dev_shutdown` of 8821cu, 88x2bu, 8812au, 8821au and 8723du
  (`port/patches/wifi-*`); 8188eu, 8188fu, 8723bu and the 4.4 kernel's drivers don't
  call it there. T2 `t2-wifi-shutdown.sh` (new) stretches the periodic work to 1.8 s:
  the old driver crashes 2/2, the fixed one 0/2; 8 plain reboots clean. Only
  the 8821cu was run.
- **DavStation's messages covered half of the screen:** Dav draws them at
  twice DuckStation's size. `OSDScale = 50` in the seeded settings, and the
  launcher adds it where the key is missing, so a size chosen in the menu stays.

**Round 32 on m21u, 2026-12-25 (the user): OK** (m21u is recovery). The DavStation messages are small and the
console turns off with the Wi-Fi adapter plugged in. Logs: Tekken 3 resumed
and quit with rc 0, one menu power-off recorded (not two), no new crash
record, p3 clean, sound and Wi-Fi up; 8 plain reboots on m21u: no crash. **v1.3.3** (public
image and source zips built at `4ae029c`) was published the same day by the
user; its 8 assets match the local files.

## v1.3.2.1 — updates that lose no card space (hotfix, 2026-12-24, m21q)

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

## P3 — new standalone emulators (2026-12-22/23, m21l–m21p; for v1.3.2)

DavPSP (round 25), then yabasanshiro-pirry, DavStation and DavCast (round
26); benches in emulator-survey.md. **Round 26 on m21n, 2026-12-23: 12/12
OK:** Sonic R, CTR and Crazy Taxi each play, show the level bar, open the
emulator's menu, resume after Fn+Start and after a sleep; pcsx_rearmed and
Flycast 2022 still work after switching back; a PPSSPP in-game save loads
in DavPSP. Item 12, the user: Flycast 2022 is slightly faster but its sound
skips constantly, DavCast's slows down instead; A/B differ between the two.
Cause: DavCast and Flycast v2.7 took the pad by label (a = the right
button), the libretro core by position. `muos-flycast` now swaps a/b and
x/y in the SDL line (decision 94). T2 on Crazy Taxi's pause menu: the right
button does nothing, the bottom one confirms (DavCast); Flycast v2.7's
bottom button does the same as DavCast's in the race.

DSperate and arqGBA (decision 95), then **round 27 on m21o, 2026-12-23:
10/10 OK**, Dreamcast buttons included; a Zelda save made in DraStic loads in
DSperate. Two findings, fixed for m21p:
- **DSperate ignored the d-pad and stick for seconds after a sleep.** It sees
  the jump between CLOCK_BOOTTIME and CLOCK_MONOTONIC and "pulses the lid":
  the game gets 60 frames of closed lid, sleeps (white screens) and wakes. The
  process was stopped around the sleep anyway: patch 0002 drops the pulse and
  keeps the clock resync. T2 (Mario Kart DS, on battery, woken by the RTC):
  no white picture in 8 taken right after the wake, first press answered.
- **DraStic: the left stick as the d-pad.** Its settings can't: the stick is
  the d-pad of the two turned layouts (CONTROL_INDEX_VERTICAL_*); bound to
  both, the two act at once there, and `rotate_dpad` turns every layout.
  `muos-drastic-pad.so` (port/utils) turns the stick into the d-pad's hat
  except in a turned layout, read from the hook's data. T2: four directions
  in the normal layout, the turned one and the d-pad unchanged.
**Round 28 on m21p, 2026-12-23: 2/2 OK** (both fixes, in a race too).

Rounds 27 and 26, as kept in STATUS until 2026-12-25:

**Round 27 (m21o; NDS, GBA, Dreamcast buttons):** 10/10 OK 2026-12-23
(milestones "P3"), no DraStic crash. DraStic stays the NDS default
(the user: faster; one glitch in Mario Kart's course intro that DSperate
does not have). Both findings fixed in m21p.

**Round 26 (m21n; Saturn, PS1, Dreamcast):** 12/12 OK 2026-12-23
(milestones "P3"), round 25's item 6 included. m21n promoted, m21j retired.
Open for the next round: face buttons in DavCast and Flycast v2.7 (A =
the bottom button, as on a Dreamcast pad; fixed after the round, T2 OK).


## M21 — 5.10 requalification (2026-12-18 to 12-24, v1.3.1 and v1.3.1.1)

Summary; the items, the image log and T3 rounds 22–24 are below. Logs
`build/logs/m21`. Its open leftovers are in STATUS.
- Wi-Fi stall on a long upload: not reproduced (`t2-bulk-transfer.sh`
  4×1 GB up, down, 3 tars of 3.8 GB). Found instead: `muos-usb-watchdog`
  took rising `rx_packets` (broadcasts included) as alive; every check now
  needs an ARP answer from the gateway, two silent checks → rebind.
  `t2-wifi-liveness.sh rxmoving|silent` PASS; dry run through 4 GB: no
  false alarm.
- kbase "Failed to map memory on GPU": `t2-soak.sh` (menu, 7 systems
  10 min each, N64, 10 sleeps) twice on 5.10: 0 lines. Closed.
- USB Wi-Fi on 5.10: 8821au and 8723bu built out of tree; every module
  of the worker's list loads/unloads; AR9271/AR7010 firmware ships
  (experimental). The Archer T4U: OK in round 22.
- Model DTBs: `t1-dtb-510.py` 36/36 clean against Panel 0's live DT.
- Sleep: ~21 mA asleep on 5.10 (1-h RTC sleep, battery).
- Dirty limits (`t2-io-stall.sh`, ext4): worst small write 750 ms at
  16/4, 130 ms at 2/1; upstream default kept.
- Root rw at runtime: the Bluetooth store was made on p2 before p3 was
  mounted (S75bluetooth waits for p3 now). First-boot clock: frontend
  0020 keeps an RTC past 2026-12-01. Trial guard retries 120 s.
- Images m21a → m21b → m21c (trial-root T2 each; m21c on p2 2026-12-19).

### M21 — items and progress (moved from STATUS 2026-12-25)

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

### M21 — problems it closed (moved from STATUS 2026-12-25)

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
- **First-boot clock: fixed in M21 (frontend 0020, in the image from
  m21c).** Upstream's Timezone screen sets 2026-01-01 and writes the RTC
  on a factory-reset boot; the port keeps a clock already past
  2026-12-01 (the RK817 RTC holds time while off). T3: a first boot.

### M21 — T3 rounds 22–24 and the v1.3.1 release (moved from STATUS 2026-12-25)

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

The original32 field update of round 22 (items 5–6) came with the v1.3.2.1
one, above.

## v1.2.1 — Scrappy, threaded core run, audio fixes (2026-12-02, between M22 and M19)

User requests after v1.2.0, first planned as the hotfix v1.2.0.1 (decision
75), published as v1.2.1 (decision 76: v1.2.0's updater reads three
numbers). Items and T2 numbers (moved from STATUS):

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

- Round 15 (public build on test128 in the R35S, the user + SSH): Scrappy
  install/scrape OK; ROWE gpSP + Dot Matrix - Advanced 60.0 fps, 0.14 %
  missed, 0 underruns (after the GPU floor race fix); mGBA 60.04 fps,
  0.11 %, 0; SNES/NES OK; PortMaster language OK but no sound (rate
  switch, fixed); box art OK; installs ended on Task Toolkit (fixed);
  the exFAT first boot looped on the first build (fixed). Final build:
  all five items OK; CTR with a shader still slows a little (real BIOS
  too), without one OK; NASCAR Rumble OK with a shader (known-issues).

- **CTR (pcsx_rearmed, HLE BIOS) on the R35S** (round 15 T3, 15 s
  windows): 7–12 % missed vsyncs with or without a shader (core 16–18 ms,
  p95 25–29 ms; the core is already threaded); CRT Dreams adds ~1 ms of
  core time and most audio underruns (+150–250 per window vs ~3 without).
  Not a v1.2.1 regression; DavStation is the default since v1.3.3. Ideas left: real BIOS on the test card, the core's
  `gpu_thread_rendering` mode, audio queue under a shader.

## M22 — rg351v clones, v1.2.0 (2026-11-30 / 12-01, published 2026-12-02)

Decision 69. Plan: (1) the 13 dArkOSen clone DTBs + port deltas and
their pinned U-Boot DTBs (`make-dtb-model.sh`, p1 `uboot-<sha12>.dtb`,
models.txt's third column); (2) the selectors copy the model's U-Boot DTB
over `rk3326-muos-r35s-panel0-uboot.dtb`; (3) `muos-model` /
`muos-boot-sync` keep the U-Boot DTB with the model; (4) muinput profile
`rk-r35s-clone` (volume on "rk29-keypad"), chosen by input names;
(5) the low-battery LED (GPIO 77; wrong for the clones, item 12);
(6) host T2 of the selectors; (7) clone test card and public candidate;
(8) docs; (9) the unattended model-generic fixes below; (10) the "no
hardware" audit (colour temperature); (11) the T3 round fixes; (12) the
clones' centre LED (decision 73).

Bring-up (m22a–m22c) and its fixes: hardware-findings "Clone bring-up";
the clone's T3 of m22c (2026-12-01): buttons (X/Y), Power sleep/wake,
headphone switching, charging icon and LED (the charger's red LED), off
on the charger (only that LED, no charge screen: as the R35S, the port's
U-Boot has none), NES with sound and the quit shortcut: all OK.

Unattended session 2026-12-01 (clone on the charger with the dongle; the
user asked for R35S parity and for fixes that hold on as many models as
possible, not only the tested unit):
- **Undervolt on every model** (`muos-dtb-uv`, Python, in-place FDT edit
  with the make-dtb-uv.sh rule; byte-identical for all 16 Panel 0
  variants, checked by every image build; on all 35 model DTBs only
  opp-microvolt lines change). `muos-undervolt` arms the model's copy,
  p1 `dtb-uv-models.txt` records it; `muos-model` (S95's `running`, the
  model check) and `muos-boot-sync` (a kernel update re-makes the copy
  from the shipped model DTB) follow it. T2 on the clone: −50/−25 armed,
  trial, promoted, menu and muinput up, vdd_arm table −50 mV at every
  step (L1 bin); off again: stock voltages.
- **Panel refresh and battery size from the booted DTB** (S95): the
  native display timing gives `screen/refresh` (clone 59.973132; R35S
  unchanged 60.004560, muxretro paces to it); `battery/size` from
  `charge_full_design` (clone 3124, System Details).
- **Headphone jack polarity learned per model**: all 35 model DTBs say
  active low, the tested clone is wired the other way (its stock DTB:
  active high), so muos-headphone reads the jack at a model's first
  start (nothing plugged in; three steady reads) and keeps it in p3
  `MUOS/port/jack-polarity`; the clone prior stays if the read is
  unsteady; Task Toolkit → Diagnostics → Recheck Headphone Jack learns
  it again (31 languages). The R35S default is never touched.
- Survey of the 35 model DTBs for the other clone choices: the stick
  remap (`amux-channel-mapping <2 3 1 0>`) and the rk29-keypad volume
  coincide (the 13 rg351v DTBs, and only they), so the muinput profile
  choice by input names holds for all; all have the same 17-key joypad
  (Fn included); dArkOSen drives GPIO 77 (the LED) on every model, as
  muos-lowbattery does; R36S-V30 keeps its `use-ext-amplifier` (as
  dArkOSen); the clones' LDO6–9 are in use or camera rails on the Panel 0
  DTB's first start (only LDO1 mattered).
- Heavy systems on the clone (t2-standalone, 60 s, on the charger): N64
  Mario Kart 64 28.7 swaps/s (bench 30.0), DS NSMB 52.9 (51.6), PSP God
  of War intro 15.2 (15.4), DC Power Stone 2 14.9 (14.7): bench speed.
  A launch during a 1.5 GB SSH copy to p3 waited ~1 min in the
  frontend's `sync` (writeback), as it would on the R35S.
- m22e: trial root on the clone (t2-m20 22/22, t2-headphone, 3 sleep
  cycles in game, model/undervolt/jack state), then write-p2.
- Colour temperature (item 10, 2026-12-01): `muos-colour` + upstream
  S08sunrise + device `screen/colour` = /run/muos/colour. T2 on the
  clone at +150 (hardware LUT entry 200 = C8A990, read with the game
  paused): menu sleep, NES 2 + 3 in-game sleeps, PSP/NDS/N64 standalone
  in game, after an in-game sleep and after the quit. The first test's
  "identity after a sleep" was S08sunrise's per-minute rewrite of the
  configured 0, and its SSH loss the missing `wifi-wake-in-game` hook.
- m22f: trial root on the clone (t2-m20 22/22, t2-headphone, 3 in-game
  sleeps with the LUT held), write-p2; public v1.2.0 and source zips
  rebuilt (tag 722916a).
- Round 10 (2026-12-01, m22f): 2, 3, 4, 5, 11 OK; 7–10 after the fixes.
  God of War crash/no start: PPSSPP 2021's `/ppsspp_N.ram` on the
  writable root (~34 MB dirty each run, p2 84 MB free; every published
  version) → patch 010 (shm_open). Slot 2 not seen on the clone: GPIO0_A2
  card detect on its reset pull-down (13 clone DTBs) → `muos-sd2-detect`.
  Device Details model (frontend 0016); colour −10…10 (0017). N64 A/B:
  same as dArkOSen and upstream (decision open).
- m22g: trial root on the clone (t2-m20 22/22, t2-headphone, God of War
  start/quit ×4: no file, root free unchanged; one unexplained clean
  reboot at a quit, not repeated), write-p2; slot 2 pull-up and mount
  after reboots; public v1.2.0 rebuilt.
- Round 11 (m22g): slot-2 hotplug, Device Details, colour −10…10 OK. God
  of War closed in a new game's opening (undervolt on): OOM kill, PPSSPP
  2021 RSS +15.7 MB/s from the opening video (dArkOS patch 006 forces
  FFmpeg's fallback stream setup; v1.20 and 2021 without 006 stay at
  ~210–270 MB). m22h drops 006: trial root on the clone (t2-m20 22/22,
  headphone, new game to the first fight), write-p2; public v1.2.0
  rebuilt.
- Round 12 (m22h): the opening OOM again (undervolt on). A background RSS
  watcher caught it live (anon growth outside [heap], thread Emu);
  reproduced by a quick Cross ×2; an LD_PRELOAD allocation tracer with an
  unstripped build: 825 unfreed 522240-byte blocks from sceMpegAvcDecode →
  UpdateFromMemory → DrawPixels → MakePixelTexture; two screenshots 5 s
  apart identical (no host frames). FrameSkip 1 + a 30 Hz video drawn only
  in skipped flips: never "really dirty", no Core_NextFrame, the GL init
  steps queue forever. FrameSkip 0 or patch 011 (force output after 4
  flips without any): no leak; in-game 10.9 frames/s unchanged. m22i:
  trial root with undervolt (t2-m20 22/22, headphone, fast start ×2),
  write-p2; public v1.2.0 rebuilt.
- Round 13 (m22i + public v1.2.0, 2026-12-01): all OK; m22i promoted to
  recovery. Extra by the user: a public card first-booted on the R35S
  booted the clone after only `select-model.sh` (model switch on a card
  already set up works). Next: the clone's centre LED (item 12).
- Items 12–13 (2026-12-01, the clone and then the R35S): the clone's LED
  is red GPIO 17 + blue GPIO 0 (arkos4clone's leds-arkos4clone, all 14
  of its clone DTBs); static tests showed blue always lit: the BSP
  rk817 charger's ODROIDGOA LED worker, with no `chg_led_gpio` in any
  DTB, wrote GPIO 0 every second (high discharging, toggling charging).
  Kernel patch 0015 skips those writes; red alone, blue alone, both, off
  confirmed by the user. The user's rule: MustardOS's LED behaviour first
  (lowpower.sh: device led/low steady while the warning shows), then
  dArkOSen, the same on every model: `muos-led` (per-model hardware,
  states normal/low/sleep), muos-lowbattery and muos-suspend call it;
  the ArkOS ≤ 10 % blinking dropped (an option now). The user asked for
  LED settings: Configuration → Power → Centre LED / at Low Battery / in
  Sleep (frontend 0014 regenerated as battery capacity + LED rows,
  0012's ui_muxshare.h hunks kept out), pt-BR strings, config defaults
  `settings/led/*`. The R35S: GPIO 77 is one bicolour line (arkos4clone's
  origin DTB too); as input it still lights blue, so Off shows blue and
  Blue and Red shows red there. T1 t1-led.sh, t1-lowbattery.sh; T2: the
  clone (menu rows, save, sleep), the R35S m22j trial root (t2-m20
  22/22, headphone, low battery red/blue), write-p2, boot-sync armed and
  promoted kernel c00fe592. Root rw: S85 "busy" on every model; not the
  UI, battery, S95 or the muos-cores binds (STATUS).
- The user on the R35S (m22j): Blue and Red showed red, Off showed blue
  (the one-line LED). m22k: muos-led writes `/run/muos/led.lines`; on
  "one" the Power screen offers Blue/Red, Red/Blue/Red blinking and hides
  the sleep row (codes unchanged, index <-> code maps). T2 on the R35S:
  the rows on screen (t2-ui open power), trial root t2-m20 22/22,
  headphone, write-p2. (A blind launcher navigation opened a History
  game: killed without a save; use `t2-ui.sh open MODULE`.)
- Round 14 (m22k + the public v1.2.0, 2026-12-01): all OK; m22k promoted
  to recovery, m22i retired. A menu stall the user saw while copying a
  game by SFTP to the public card's exFAT: measured 3 MB/s, CPU mostly
  idle, iowait ~25 % (dirty 16 %/4 %, upstream's defaults): known issue.
- v1.2.0 published by the user 2026-12-02 (tag at 3c1cbe9, GitHub's
  latest, 8 assets checked); local public image and zips deleted.
  After it: trngaje allowed libadvdrastic.so (LICENSING 3b), README and
  install guides reworded (offline update, generic hardware lines, the
  DTB tools site, MTP with the charger caution), roadmap updated.

## M20 — v1.1.3: upstream parity completed (2026-11-29/30)

Decisions 57–67 (STATUS "Current milestone" has the item list).

- T3 round 8 (m20g, 2026-11-30): 2, 3, 4, 5 ok; 1 pending. 6 (public
  image on original32, flashed with Etcher): Install exFAT came back to
  the first boot twice, settings kept. p3 `MUOS/log/install-storage.log`
  (read on the host): "the card already has files in ROMS: not
  formatted". S91 had seeded `ROMS/CAVESTORY/Cave Story.exe` and 623
  files in MUOS/bios (blueMSX M14, engine data M16) at the first start;
  the first-boot T2 (`t2-first-boot.sh`) last ran in M13. Fix (m20h): S91
  seeds no content (bios data, Cave Story, Splore, background music)
  while p3's boot/factory_reset is 1; the start after the Install does.
- T3 round 7 (m20f, 2026-11-30): 3, 4 ok; 1 pending; 5 no fps change at
  1512 MHz (Hoopervania GPU/game-bound); 6 after the fixes. Fixes in m20g
  (raw `fdc2605f…`, p2 `7e0301ed…`):
  - 2 BT volume stuck at ~50 % up / ~40 % down (pressing repeatedly),
    freed after a while: each press re-read the level the headset reports
    back (rounded, late). muos-volume-step now steps other outputs from the
    level it last set while the keys are in use (10 s, /run/muos/volume.ext),
    else from the live level.
  - found on the way: muos-volumed recorded pipewire-pulse's PID (`pidof
    pipewire` lists both) and never counted as healthy: every press, also
    on the speaker, fell back to two wpctl calls.
  - 3 the 8BitDo paired and drove the menu; in games it is Player 2:
    Pickles keeps Port 1 on the built-in pad and sets the others to Auto
    (upstream). Pause menu → Settings → Input → Port 1 → Controller picks
    it. Wi-Fi back on reconnects it: the radio-on USB reset of the combo
    dongle (kept: it guards the Wi-Fi firmware), the pad reconnects.
  - 5 Danger: Graphics Maximum right after Processor Maximum (frontend
    0012). The frontend patch set no longer rebuilt from the base (0001
    had lost its ui_muxconnect hunks, 0014 repeated 0012's; a reused src
    tree hid it): fixed, and with the old order it reproduces the shipped
    libmuxmod byte for byte.
- T3 round 6 (m20d, 2026-11-30): 3, 4, 6, 7, 8 ok; 9 (public image)
  after the fixes. Fixes in m20f (raw `61e3afa4…`, p2 `c8e23e69…`):
  - 1 BT headset volume: muos-volume-step wrote node Props on the
    default sink and stepped from the saved level; a BlueZ sink keeps its
    volume in the device route (the headset reports its own level after
    connecting), so the first Vol+ lowered it. The fast path now serves
    the built-in output only; other sinks go through upstream audio.sh
    (wpctl, the live level). The top is the headset's own volume.
  - 2 8BitDo: the scan screen pairs through upstream bt_scan.sh, which
    m20d's bt_device.sh never reached; its `pair` failed in 0.25 s
    (bluetoothd drops temporary LE devices not seen as connectable when
    discovery stops; `bluetoothctl --agent X pair` registers no agent).
    The port's bt_scan.sh runs `bt_device.sh connect`, which pairs in one
    bluetoothctl session with discovery on and a default NoInputNoOutput
    agent, logging bluetoothctl's answer (T2: an absent MAC fails in ~49 s).
  - 5 ports: PortMaster's muos control.txt reads
    /usr/lib32/gamecontrollerdb.txt once /usr/lib32 exists (the M20 armhf
    userland): no pad mapping, A/B swapped in every port → link to the live
    file. The volume bar is preloaded by name (libmuos-levelbar.so) and
    built for armhf too (/usr/lib32, in the armhf ld.so.cache; an ARM
    dlsym trampoline): the GameMaker ports (gmloader) are 32-bit.
    Hoopervania 25 fps with CPU 1296 MHz and GPU at its top OPP
    (performance): the game's own cost. Select+Start quits a port:
    PortMaster's gptokeyb default, as upstream.
  - battery 96 % after a night on the charger while off: kernel 0014
    (hardware-findings "Counter past the FCC").
  - Direct Link's USB cable read "unsupported": tun is a module nothing
    loaded (S77muos-gadget loads it). The second console is an R36S and
    there are no USB-Ethernet adapters: Direct Link itself stays untested;
    round 7 tests Game Link over Wi-Fi.
  - T2 `t2-t3r6.sh` (both preload classes, the lib32 pad link, the
    built-in volume step, scan-screen pairing, 0014 in the shipped Image);
    m20f trial root: t2-t3r6 6/6, t2-m20 22/22, t2-m16 13/13 (its game
    checks read the capture at a fixed 18 s; muxretro writes it ~19 s
    after the launch: now waited for), t2-t3r2 18/18, t2-t3r3 5/5; then
    write-p2, kernel 8ce580b6 promoted by muos-boot-sync.
- T3 round 5 (m20c, 2026-11-30): 1, 3, 4, 5, 6, 9, 10 ok (5: Explore
  Content slow once right after zram+swap on); 2 partial (headset sound
  ok, reconnects; volume keys did not reach it; an 8BitDo Ultimate 2
  Wireless never paired); 7 MTP/ADB nothing on the PC; 8 the user needs a
  32-bit port name; 11 Hebrew/Maltese stayed English; 12 Toggle Ethernet
  message, Bluetooth Report, screensaver, passcode ok, RetroAchievements
  login not found (Pickles pause menu → Settings → RetroAchievements →
  Account). Fixes in m20d (all T2):
  - volume: muos-volumed kept the speaker's node after audio_sink.sh
    set-bt switched the default → stale once `settings/general/audiosink`
    is newer than its state file (one fallback press, then the new sink).
  - pairing: port bt_device.sh (trust before pair: no agent answers the
    controller's HID channels otherwise; a 10 s rescan when bluetoothd
    dropped the device, TemporaryTimeout 30 s after the 20 s scan; two
    tries); main.conf FastConnectable, JustWorksRepairing always,
    TemporaryTimeout 120; input.conf ClassicBondedOnly false. T2: config
    parsed, the new path fails cleanly in 21 s for an absent MAC.
    Controller pairing itself still needs the user's 8BitDo (T3).
  - USB: the ID pin reads low, dwc2 never left host (hardware-findings);
    `muos-usb-role` forces ID high through the PHY GRF override while USB
    Function is on and the port has been empty 10 s, host again when
    Disabled (T2: device mode entered and left with the dongle in by hand,
    Wi-Fi/Bluetooth back by themselves; with the dongle in, the watch
    stays host); muos-usb-watchdog skips device mode. MTP never started
    either: upstream runs /usr/bin/umtprd, Buildroot installs sbin
    (post-build link; T2 FunctionFS mtp ep0–ep3, umtprd up).
  - languages: Hebrew/Maltese dropped (no upstream translation); the
    post-build removes languages the staged overlay no longer has
    (Buildroot's overlay never deletes).
  - found on the way: WirePlumber started by the frontend's pre-game
    PipeWire restart lived in the UI's process group, so `S99muos-ui stop`
    (the T2 armhf check's UI restart) killed it and left PipeWire without
    sinks (the m20b "WirePlumber gone"): the frontend restarts PipeWire
    with `setsid -w`.
  - 32-bit port for the user: Hoopervania (harbourmaster install, T2
    through the frontend 30 s, gmloader 63 % CPU, Fn+Start ok).
  - public check: Bluetooth firmware now required (decision 59 over 38,
    for the user to confirm); make-source-bundle's RetroArch pin was still
    v1.21.0. `third-party.sh` lags the hand-edited M20 THIRD-PARTY.txt
    (regenerating would drop the M20 lines): open.

- Round 4 (m17b, 2026-11-29): pendrive (also auto-mounts on plug), input
  tester sticks, Doom sticks, battery % across reboots, Wi-Fi ok; Battery
  Capacity drawn last but navigated third (frontend 0014: the INIT order)
  → fixed; the learned capacity (item 5) runs on the charger.
- Core Management: bundled cores carry their pin's commit date
  (`core-pin-dates.py` → muos-cores "pinned"; frontend 0015 shows
  "update" only for a remote build made after it); 7 more superseded
  upstream builds (hatari, np2kai, melonds, tic80, snes9x2005_plus,
  yabasanshiro, scummvm). T2: no image core on "update".
- Updates (decision 64): 13 cores to their HEAD (bluemsx, chailove, fbneo,
  fceumm, gambatte, gearcoleco, gearsystem, hatari, mame2003_plus,
  mupen64plus_next, pce_fast, pcsx_rearmed, tic80); `t2-core-update.sh`
  (muxretro CPU at 60 Hz, new vs old): NES 60/67 %, GB 43/40, GG 50/61,
  PCE 54/52, MSX 37/37, PSX (CTR) 56–60/61–62 (a first 70/34 was the
  old run on another scene). RetroArch v1.22.2 (patches 001/002 redone).
  Language pack 2026-11-27 (+ Hebrew/Maltese from internal, untranslated
  skeletons upstream too: dropped in m20d). Kept: flycast2022, the PPSSPP core/2021,
  yabasanshiro, puae2021, Flycast 2.7 (performance pins).
- The final comparison found more than STATUS listed: the Danger screen's
  kernel/storage/core settings were never applied (muos-danger, upstream's
  defaults seeded: deadline, read-ahead 4096, swappiness 8, dirty 16/4…;
  live T2 ok), the USB Function row did nothing (ADB/MTP: adbd, umtprd,
  upstream usb_gadget.sh), Community News' index is 404 upstream (2612
  removes the screen).
- New: swap.sh (zram lzo; swap file on p3, a loop device on exFAT/FAT32),
  idle.sh (idle_inhibit 2 on the charger, T2), irq.sh (23 IRQs spread,
  T2), checkmsd, joycal (+ evdev-joystick), mulookup/muxmessage/muremap,
  Toggle Ethernet (the port's: switches the shown interface) and
  Bluetooth Report tasks; hardware-less rows dimmed "Unavailable"
  (frontend 0005/0009: HDMI, RGB, colour temperature, lid, rumble
  strength); Direct Link shown (0001) with usb_f_fs.ko
  (`build-boot.sh extra-modules`: only kernel/configs.o differs in the
  Image, which stays) and S09directlink.
- Bluetooth: bluez 5.79 (+ tools, audio/HID/HOG plugins), SBC, PipeWire
  bluez5, S75bluetooth.sh (bluetoothd from boot, udev hotplug for the
  dongle's resets, pairings on p3: a folder on ext4, an ext4 image
  otherwise), rtl_bt firmware; hardware-findings "Bluetooth on the
  RTL8821CU dongle" (2022+ firmware times out, the 2020 one shipped).
- armhf userland (decision 61): build-armhf.sh, /usr/lib32 58 MB;
  hardware-findings "armhf userland".
- Image `test128-m20a` (raw `53b0389b…`, p2 `c5173616…`, p2 ~100 MB
  free): check-rootfs-contract ok. v1.2.0 candidate retired (to be
  rebuilt as v1.1.3).
- Round 4 item 5: the gauge learned 2434 mAh over the full charge with
  the console on (14 % → 100 %, ~13:10–17:04).
- m20a trial-root T2: t2-m20 14/17. Fixed: (1) Bluetooth unavailable
  after a warm reboot: the dongle keeps VBUS and its loaded firmware,
  btrtl saw "lmp_subver a99e" as an unknown IC → kernel patch 0013
  (mainline's 0xfc66 drop-firmware), btrtl.ko rebuilt by extra-modules
  (now also patched pinned modules; rebuilt built-in objects must be
  byte-identical); (2) zram: util-linux 2.40 `zramctl --reset`
  hot-removes zram0 → swap.sh uses sysfs (hot_add if missing); (3) ADB:
  libcomposite/usb_f_fs not loaded and configfs not mounted (upstream's
  S06mount does it; its gadget is built in) → S77muos-gadget; tested
  detached: adbd up, UDC "not attached", Wi-Fi on the same OTG port
  unaffected. t2-m16 Stella at 46 Hz: every muxretro thread on CPU3,
  inherited from dropbear (the Wi-Fi side's CPU, M3d) because the armhf
  check restarts the UI over SSH → S99muos-ui resets its affinity (59
  Hz after). PSP God of War 15.4 swaps/s (M19 baseline 15.3): irq.sh and
  the Danger defaults cost nothing. t2-t3r2 17/18 (NES 25 underrun
  samples, queue 37 ms), t2-t3r3 5/5.
- Image `test128-m20b` (raw `2597e183…`, p2 `8d0d7b77…`): trial-root
  t2-m20 18/18 (Bluetooth up after the warm reboot: drop-firmware path in
  dmesg); m20a retired. First m20b suite run: WirePlumber was gone ~70 s
  after boot (no sink: muxretro hung in its audio open, every later test
  failed); a second boot with a 1 s watcher, the same suites: t2-m20
  18/18, t2-m16 13/13, t2-t3r2 18/18, t2-t3r3 5/5, WirePlumber alive
  (not reproduced) → the frontend restarts PipeWire before a game when
  WirePlumber is missing. Two bt_monitor.sh (boot start and udev hotplug
  raced) → one READY at a time.
- Gaps found after m20b: Startup = Last Content / Resume did nothing
  (no resume.sh) → script/mux/resume.sh (port version) + RetroArch
  Network Wait (retrowait.json, muos-hotkey); live T2: network check,
  the content's governor copied, the UI restart opens the last game. A
  sweep of the `settings/*` keys upstream's scripts read: Startup
  Brightness, RetroArch Cache, Thermal Zones, Maximum GPU (live: floor
  520 MHz), Random Theme done; Connect on Wake off not (upstream-gap).

## M14–M18 — P1 upstream parity, first checkpoint (2026-11-28; T3 in the M20 rounds, released in v1.1.3)

Decisions 54–56: P1 parity with MustardOS 2606.0; large content on p3;
Core Management with upstream's signed cores. One T3 round for all
(STATUS "T3 queue").

- M14 (8e59c7a): upstream hotkeys (`muos-osf`: safe restart/shutdown,
  force quit, overlay toggle; T2 `t2-osf.sh` 7/7); a dead muhotkey is
  restarted; Restore Tasks (PortMaster, standalone configs); music,
  credits media, Pickles shaders/filters/overlays (`t2-pickles-shaders.sh`:
  26 shaders and 10 filters at 60 fps on NES); `mucredits`, `muxterm` +
  Frotz/Terminal cores (`build-dfrotz.sh`); blueMSX data with C-BIOS
  (MSX smoke 60 fps); Direct Link hidden (FunctionFS, a second console).
- M15 (08d82c7, e1480fa, 96b9389, 68546b5): web services through
  upstream's unmodified service.sh (Dashboard, Local DNS, ttyd official
  binary, Syncthing downloaded to p3); `muos-kmsgrab` (KMS plane grab)
  gives Remote View (`mufbset -g`) and in-game screenshots; USB storage
  (`/mnt/usb`), USB audio switch (udev), USB Ethernet (`ether`), the
  Storage screen with upstream's SD1/SD2 rule (`S90 rebind`, loop-card
  T2), migrate/sync/purge (rsync in the image), `prepare.sh` (system
  card refused). The OTG hub draws too much on the console: single-port
  T2 (`t2-usb-single-port.sh`).
- M16 (74bc0e8, 68546b5, 4c1f160): 30 cores (default-visible systems +
  fantasy consoles + alternatives; Nestopia 58 fps and Mesen crash: not
  shipped); engine data seeded (PrBoom, ECWolf, Cave Story); Core
  Management downloads upstream's cores into p3 (`muos-cores` merges the
  folders; port `archive/core.sh`; `muverify`); config/extra URLs.
- M17 (a83140b, 43536e2, f36b006): Wasabi (`build-wasabi.sh`, upstream's
  static FFmpeg 9 and chiptune libraries); `muos-extra` (upstream folders
  from MustardOS/internal at the pin, verified per git blob, 8 parallel
  downloads): vTree Gold, 2048 Plus (+ libtheora, `libmali.so` link).
- M18 started (e87250c, 055c046, 658bece): RetroArch v1.21.0 from source
  (`build-retroarch.sh`, MustardOS patches 001/002 redone), its data via
  muos-extra, Applications → RetroArch, the lr-* runtime, the RetroArch
  tasks. Not yet on the bench image.
- Image `test128-m16b` (raw `66027258…`, p2 `a00f50ff…`): trial-root
  T2 `t2-m16.sh` 13/13, written to the test128 p2 (p2-previous kept).
  p2 free 98 MB.
- T3 round 1 (2026-11-28, the user): hotkeys, Pickles shader + filter,
  Mustard Terminal, Restore tasks, vTree/2048, Wasabi, Cave Story and USB-C
  headphones ok. Fixed (d3edf43, 6d3dd25): Core Management showed
  downloaded cores as not installed (`muos-cores` writes the local
  manifest with the remote sha256 recorded per package, image cores from
  `core-sha256.txt`; the port's `script/device/control.sh`); credits
  silent (Buildroot's SDL2_mixer had no MP3: dr_mp3 enabled); background
  music folder empty (S91 seeds it); screenshot flash (KMS grab and a
  backlight dip); the pendrive's udev rule matched on ID_BUS (now the
  USB device path). Shader + filter combo measured 60.0 fps (SMB3, the
  user saw a drop: asked). `muos.local` resolves from a Linux PC (the
  user's client asked). The OTG port browns out with a hub or an LED
  keyboard (known issue; power-off restores it).
- M17 (9006bc9): upstream's external launchers from Extras — mReader,
  XRoar, Crisp Game Lib (games come as `.cgl` names + a `games` folder
  the user supplies), OpenBOR (`muos-openbor`: its Batocera /userdata
  paths in a private mount namespace; libvpx 1.13.1 `.so.8` built,
  `build-libvpx.sh`); mReader's `libxml2.so.2` link. T2
  `t2-ext-launchers.sh`: mReader renders a book, XRoar runs, OpenBOR
  writes only its own folder. `muos-extra` keeps HTTPS connections
  alive per thread and resumes a `.part` folder: RetroArch's data (8526
  files) in ~4 min instead of hours. RetroArch `lr-fceumm` runs SMB3
  (T2). DraStic legacy is not in 2606.0's core.json (not added); Pyxel
  (pip at first start) open.
- Found on the way: `cp -R -n DIR/.` copies nothing in busybox; S91 runs
  before /mnt/mmc is p3 for some writes (use /userdata); locale changes
  `sort -z` order (`build-image.sh` runs LC_ALL=C); upstream's
  ext-openbor.sh removes /userdata (p3 here): upstream launchers are
  never run as they are.
- T3 round 2 (m16c, 2026-11-29, the user) → image `test128-m17a`
  (raw `96f280f7…`, p2 `1302067d…`; trial-root `t2-m16.sh` 13/13,
  `t2-t3r2.sh` 18/18; written by write-p2). Fixed: upstream's GPTOKEYB
  links PortMaster's libinterpose into the read-only `/usr/lib`, so
  gptokeyb2 never loaded (mReader without buttons, Pyxel's Select+Start
  dead): post-build link. Upstream launchers (mReader, Crisp, XRoar,
  OpenBOR, Pyxel) run as a session (`run_group`): Fn+Start and
  R2+Select+B end them, stray gptokeyb stopped after. RetroArch: A/B
  swapped (upstream's device map has A = button 0; our muinput A is
  BTN_EAST, udev button 1; post-build swap) and the first start of each
  boot ran on an empty `/root/.config/retroarch` (S91 creates
  `~/.config`). Restore/Storage task scripts were 0644 (muxtask execvp:
  "The task did not complete"); check-rootfs-contract checks it. Core
  Management "update" on 50 bundled cores was a downgrade (our pins at or
  ahead of upstream's builds, GitHub compare): `core-upstream-sha256.txt`.
  Doom content is a `NAME.doom` folder (muxplore lists it as one game; a
  plain subfolder has no core). Pickles colour shader under schedutil:
  Mali at 400 MHz, NES 17.8 ms frames and the audio queue below its low
  water (crackle): muxretro patch 0006 + `muos-shader-floor` (top OPP
  while a shader is live): 16.70 ms, queue 38 ms. Screenshot: a shutter
  (black, ~0.3 s fade). Each boot keeps `network.log` in its
  `system.prev*` (a Wi-Fi miss after an R2+L2+Start reboot had no log).
- T3 round 3 (m17a, 2026-11-29, the user): mReader and Pyxel quit with
  Fn+Start (the user finds Select / R2+Select+B redundant: both are
  upstream's, kept), RetroArch, NES shader audio, screenshot, Core
  Management (7 left on "update"), Doom folder, Restore PortMaster ok;
  no Wi-Fi miss. Promoted m17a to recovery (m13e retired; v1.1.2's local
  files deleted, it is on GitHub). Fixed → image `test128-m17b`: the USB
  mount had no `/mnt/usb` on the read-only root (the udev log
  `/run/muos/usb.log`: "mount point does not exist"; post-build mkdir +
  a check-rootfs-contract check). Doom: "sticks do nothing, slow turn":
  prboom's default PS1 layout reads only the D-pad; core patch
  `cores/prboom/0001` adds the sticks to it, but T2 (`t2-t3r3.sh`,
  events injected into muOS-Keys, view grabs compared) shows Pickles
  already feeds the stock core's sticks as D-pad input (same turn with
  both cores): the real sticks stay a T3 item. Battery capacity per unit
  (the user's request): kernel 0012, `muos-battery-capacity`, Power →
  Battery Capacity (hardware-findings "Battery capacity per unit").

## M19 — DavOS-5.10 with Vulkan (2026-11-29 / 12-18, v1.3.0)

- dArkOSen 5.10 (djparentx DavOS-5.10 `5f929b8`, 5.10.252, its CI
  config) cross-built in the rootfs container (`build-kernel-510.sh`,
  Buildroot GCC 13: Image 16.9 MB, 144 modules + 8821cu). Trial boots
  (`muos-boot-slot install-trial`, the port's Panel 0 DTB) with modules
  and libmali g24p0 bind-mounted from p3 (`trial-kmods.sh`, user init):
  inventory `t2-kernel-inventory.sh` (k44, k510, k510-g24), PSP/NES/DC
  side by side (emulator-survey "Kernel 5.10"). Findings in
  hardware-findings "5.10 BSP on the R35S". The trial guard and the
  kmods hook stay in `MUOS/init` (user_init 1; both do nothing on main).
- 2026-12-16 (decisions 77, 78; bench R35S only, test128 reflashed with
  m22k): DavOS-5.10 moved to `fec2d9b` (3 upstream commits:
  `davos.config`, PVTM voltage grading, rk817 codec volume curve);
  dArkOSen-R36S had no update (`28f5427`). `port/patches/kernel-5.10`
  0001–0004 (gauge fixes in 1/1000 % units and the `vol2soc`
  saturation that read the OCV as 32 %, dw_mmc, btrtl, RTC calendar),
  applied by `build-kernel-510.sh build`. T2 on the 5.10 trial: sleep
  3/3, Bluetooth, gauge/RTC consistent across switches, GLES cores at
  full speed on libmali g29p1, `vulkaninfo` (`build-vulkan-trial.sh`),
  PPSSPP 1.20.4 Vulkan (`build-ppsspp-sa.sh build vk`, SDL2 with Vulkan
  by `build-sdl2-vk-trial.sh`): God of War title ~100 % vs GLES ~80 %
  (4.4 GLES the same ~80 %). `t2-swapstat` counts KMS page flips
  (`T2_FLIPS=1`), `t2-fbgrab` grabs the scanout (Vulkan too). Audio: a
  5.10 shutdown stored a DAC level that muted both kernels;
  `muos-headphone` takes the path through OFF at its first pass and
  follows `Headphones Jack`; `t2-audio-state` checks DDAC 0x0a (PASS on
  4.4 and 5.10). Idle draw 5.10 461 vs 4.4 428 mA.
- T3 round 16 (2026-12-16, R35S on 5.10): 1–4 and 6–8 OK (menu, buttons,
  sound, suspend, SNES, N64, Power Stone 2 "better than before", charger
  with the red LED). Item 3: the R35S volume was the same as the clone's;
  the port's boosted navigate/info sounds went back to MustardOS's
  originals (`muos-seed-share` restores them on p3; `wav-highpass.py`
  dropped). Item 5: God of War slow in game on both backends: measured
  CPU-bound (emulator-survey), PPSSPP 1.12.3 Vulkan built (+14 % over its
  GLES) and made the 5.10 default; no volume bar over Vulkan: Vulkan
  layer `VK_LAYER_MUOS_levelbar` in `muos-levelbar.so` (copy to a host
  buffer, CPU blend, copy back before present; fbgrab shows the bar on
  1.20.4 and 1.12.3). Gauge: on 5.10 the relax calibration re-seeded the
  coulomb counter at every resume (39 % shown vs 55 % counted): 0005
  gates it as 4.4 (60 min of discharge sleep, 10 near power-off).
- T3 round 17 (2026-12-16/17, R35S on 5.10): all OK (PSP 1.12.3 Vulkan
  with the bar and states, pause menu, power-off back to 4.4, battery).
  Before item 3 the shown % froze while charging (22 % shown, 92 %
  counted): 0006 fixes the charge smoothing (CHG_STS reads "charge off"
  while charging on the R35S, u32 `pwroff_vol` made the math unsigned);
  then 98 → 90 % over 15 min of N64, 90 % after 10 min of suspend, no
  jump at wake. 32-bit GLES on 5.10: the image's armhf r13p0 aborts, the
  armhf g29p1 GLES build works (`t2-gbm-gles`, GLES 3.2).
- m19b (2026-12-17): `muos-boot-slot` keeps previous on a same-file
  promote; fake sleep finds 5.10's `rk805 pwrkey`.
- T3 round 18 (2026-12-17, m19b): 1 (Switch Kernel), 2 (fake sleep), 6
  (menu responsive) OK; findings, fixed in m19c (2026-12-17, written to
  p2 after trial-root T2: Hoopervania, NES governor, PSP save on quit,
  sleep 2/2):
  - 1: the prompt title's "→" has no glyph in the theme font: ASCII "->".
  - 3: the user needs a way to try SSH: the developer image had no root
    password (dropbear refuses an empty one); `firmware-image.sh` now sets
    `root` on both variants.
  - 4: PSP had no save on quit / auto-load (only L3/R3), the checklist
    was wrong: `muos-standalone-quit` presses PPSSPP's Save State key and
    waits for the state (closing PPSSPP's pause menu first: Fn opened it;
    `muos-press up:KEY`), one instance at a time (a held Fn+Start fired
    twice); `muos-ppsspp` sets AutoLoadSaveState 2 (newest) once. T2 on
    1.12.3 and 1.20.4: state written, quit in ~6 s, loaded at the next
    start.
  - 5: no 32-bit port on the card; PortMaster + Hoopervania installed:
    it crashed on 5.10 (the g29p1 arm32 shader compiler); arm32 libmali
    g24p0 in `mali32.sqfs` (hardware-findings "32-bit GLES on 5.10"). T2
    through the frontend on 5.10 and 4.4 (Switch Kernel both ways).
  - Decisions 82 (P3: DavOS emulators first), 83 (menu governor B: done,
    frontend patch 0018), 84 (libmali stays; Mesa 25.x not tested).
- T3 round 19 (2026-12-17, m19c): 1, 3, 4, 5 OK (3: SSH with the 8821cu
  and both TP-Link dongles, 2357:0115 RTL8822BU and the new 2357:0101
  RTL8812AU Archer T4U; hardware-findings "Network and USB"); 4:
  Hoopervania maybe smoother than before. Findings, fixed in m19d:
  - 2: the ~6 s dark quit with the PSP state is too slow (decision 85):
    save on quit and auto-load removed (m19c's configs reset to
    AutoLoadSaveState 0 once); quit ~1 s (T2 1.12.3 0.9 s, 1.20.4 1.5 s).
  - Cave Story came back after deletion: S91 recreated "Cave Story.exe"
    whenever the folder was empty; now once per card (migration
    `m19-cavestory`; T2: removed, two reboots, stays removed).
  - p2 space (decision 86): `core.sqfs` (gzip, 88 MB from 340) and
    `emulator.sqfs` (76 MB from 176), made by the new post-fakeroot
    script on Buildroot's filesystem copy (the incremental target keeps
    its files), mounted by S05 on both kernels before `muos-cores`
    (which now tests its image bind, not the folder). p2 free 26.5 → 336
    MB. Cold reads from the packs: PPSSPP's binary 0.45 s vs 0.25 s on
    ext4, cores +0–0.06 s.
  - The charge: the gauge went 83 % → 100 % with nothing logged;
    `t2-discharge.sh log-start` now runs on 5.10 (its gauge columns read
    5.10's "rsoc: N" lines; the logger's sleeps no longer hold its lock)
    for a full discharge-charge cycle.
- T3 round 20 (2026-12-17, m19d): 1–4 OK (first starts from the packs a
  little slower than estimated, acceptable); m19d promoted to recovery,
  the local v1.2.1 image retired (on GitHub); 5 (battery cycle) done on
  5.10 (`build/logs/m19/battery-cycle-report.txt`, csv in
  `build/logs/discharge/`): discharge 93 % → kernel cut-off at 10 % shown
  (3256 mV under Flycast, fixed for m19e: hardware-findings "5.10
  cut-off"), ~2000 mAh drawn; charge 9 % → 100 % "Full" in 3 h 57 min,
  no % jump, shown % within 2–3 points of rsoc, end of charge as on 4.4
  (patch 0001's fake finish). No fix needed.
- Item 6, muhotkey on 5.10 (2026-12-17): the power key is event0 as on
  4.4 and muhotkey had it; frontend patch 0019 makes
  `board_power_event_index()` find `rk8xx_pwrkey`/`rk805 pwrkey` with
  KEY_POWER (all 49 model DTBs: RK817), table ev0 as fallback; only
  libmuxcom.so changes (release pinned). T2 on the R35S (5.10, release
  lib): `t2-sleep-cycle.sh` 2/2 (short press) and a long press
  (SLEEP_LONG) suspended and resumed to the menu.
- Image m19e (2026-12-17; raw `cc609468…`, p2 `1999e7cb…`): m19d + the
  5.10 cut-off guard and empty splash + frontend 0019. Trial-root T2 on
  the R35S (5.10): NES 60.02 fps, PSP God of War and Flycast Power Stone
  2 (start, frames, Fn+Start quit, no crash lines), Hoopervania (process
  `gmloader`; quit to the menu, no leftover), sleep 2/2, muhotkey on
  event0 with the release libmuxcom.
- Delivery (decision 79; moved from the roadmap): main = 5.10, previous =
  4.4 on p1, `kernel-variants.txt` (default=k510, k44) in the boot files. p2
  holds the 5.10 stack; the 4.4 one (modules, both r13p0) is
  `/usr/share/muos-r35s/kernel44.sqfs`, mounted by `S05muos-kernel-stack`
  when 4.4 boots. `muos-ppsspp` picks Vulkan on 5.10, OpenGL on 4.4. Task
  Toolkit → Switch Kernel (`muos-kernel`) arms the other kernel as a trial;
  `muos-boot-sync` keeps a chosen 4.4 across updates and moves a pre-M19 4.4
  main to 5.10 through the kernel-update trial. Every driver the 36 models
  use exists on 5.10 except `rockchip,key` (13 clone models' volume keys: a
  `/muos-adc-keys` node instead, untested on hardware) and the VPU (unused).
- M24 round 1, Panfrost instead of kbase (2026-12-17, 5.10 only): built by
  `build-kernel-510.sh` (`K510_VARIANT=panfrost`, release `-DavOS-pf`),
  `make-dtb-panfrost.sh` and `build-mesa-panfrost.sh`, run as a trial with
  Mesa on p3 (`t2-panfrost-init.sh`). PSP God of War 1.12.3 GLES 12.5 → 10.2
  fps (libmali Vulkan 13.8–14.1); the rest in hardware-findings "Panfrost on
  DavOS-5.10". libmali stays (decision 84).
- Issues #2/#3 (2026-12-18): the worker skips `p2p*` (8188fu's second
  interface took the lease), names 5.10's `r8188eu`/`rtl8188fu` (outside
  `drivers/net/wireless`), the V30 DTB turns EHCI/OHCI on, `builtin_wifi`
  (old USB scheme + dwc2 rebind on vcc_wifi boards). Image m19f (p2
  `bc762da9…`): trial-root T2 (NES 59.97 fps, PSP 15.0 flips/s, sleep 2/2,
  Wi-Fi on wlan0), written to the bench p2.
- **v1.3.0 (published 2026-12-18):** the public build of the m19f tree
  (p2 diff vs m19f: identity, release name, factory_reset, build only).
  Round 21 on test128 with the user: first boot exFAT, Wi-Fi IP in the
  menu, SSH, Switch Kernel prompt, online update check, NES, PSP Vulkan +
  bar, sleep, battery, shutdown: 10/10 OK. One burst of 14 kbase "Failed
  to map memory on GPU" (the first game after boot, ~4 s before a
  suspend; the game ran on) not reproduced in 4 in-game sleeps
  (`build/logs/m19/gpu-map-repro*`). m19f promoted to recovery, m19d
  retired; test128 back on m19f with its test data. A 3 GB SSH upload
  from the device stalled Wi-Fi twice (open, M21).

M8–M13 (2026-11-21 to 11-28):
[archive/milestones-m8-m13.md](archive/milestones-m8-m13.md).
M1–M7 (2026-11-10 to 2026-11-20): [archive/milestones-m1-m7.md](archive/milestones-m1-m7.md).
