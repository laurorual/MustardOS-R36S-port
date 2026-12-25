# Completed milestones

Results and checklists of finished Phase 5 milestones, moved out of
[STATUS.md](STATUS.md). Newest first. The C1–C122 history is in
[archive/phase4/](archive/phase4/README.md).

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

**Round 32 on m21u, 2026-12-25 (the user): OK** (m21u is recovery; v1.3.3).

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

## M21 — 5.10 requalification (2026-12-18/19; round 22 T3 pending)

Items and data: STATUS "Current milestone" (until the hand-over), logs
`build/logs/m21`.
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
  (experimental). The Archer T4U waits for round 22.
- Model DTBs: `t1-dtb-510.py` 36/36 clean against Panel 0's live DT.
- Sleep: ~21 mA asleep on 5.10 (1-h RTC sleep, battery).
- Dirty limits (`t2-io-stall.sh`, ext4): worst small write 750 ms at
  16/4, 130 ms at 2/1; upstream default kept.
- Root rw at runtime: the Bluetooth store was made on p2 before p3 was
  mounted (S75bluetooth waits for p3 now). First-boot clock: frontend
  0020 keeps an RTC past 2026-12-01. Trial guard retries 120 s.
- Images m21a → m21b → m21c (trial-root T2 each; m21c on p2 2026-12-19).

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

## M13 — First Boot and the games card format (done 2026-11-28, v1.1.2)

Decisions 50–53. A fresh public card starts in the pin's muxinstall
(Date and Time, Language, Profiles, Input Tester, Shutdown, Install);
Install formats p3 as exFAT (default), FAT32 or EXT4: `muos-install-storage
request` notes the choice, S89 applies it at the next start before
anything uses p3 (first-boot state kept in RAM, p3 grown and formatted,
state back, factory_reset 0; a failed format falls back to ext4).
`muos-link-or-bind` binds where symlinks fail (DraStic, PPSSPP 2021
SAVEDATA, ScummVM). The model switch moved to S89 (decision 52).

- T1: `t1-install-storage.sh` PASS (exfat, vfat, ext4, retry, small and
  foreign cards, the S91 pickles seed).
- T2 on original32 (m13b → m13d): `t2-first-boot.sh pre`, `install
  exfat|vfat|ext4`, NES 59.97 fps, DraStic, PPSSPP 2021, PortMaster, the
  update by `muos-update stage` with the trial image on exFAT (~16 min on
  that slow card), `t2-model.sh` with a Panel 0 copy. Fixed on the way:
  S91's Flycast seeds in MUOS/pickles were taken for a used card;
  harbourmaster took Batocera's folders on exFAT/FAT32
  (`/userdata/roms/ports` matched ROMS/Ports case-insensitively;
  `muos-portmaster hm-env` sets HM_*).
- T3 round 1 (candidate 1, original32): 10 of 12 ok; the Install screen
  flashed by; Nonny did not start (its libtiff needs libzstd) and
  Dueling Dragons went black (the 4.4 VOP refuses DRM_MODE_PAGE_FLIP_ASYNC
  although it reports the cap: SDL2 patch 0005 falls back to vblank). A
  scan of the 150 smallest ready-to-run ports found 53 lacking a root
  library: 15 packages added (83 in all), pipewire-pulse started before a
  port, versioned Mali names. T2 on test128 (m13e trial root, then
  written): t2-portmaster with nonny and duelingdragons, Rockdodger,
  Cosmosmash, Jump'n'Bump, Abbaye des Morts through pipewire-pulse, NES
  59.98, PPSSPP.
- T3 round 2 (candidate 2, `166bccec…`, original32): all 9 ok (Install
  screen readable, Wi-Fi, PortMaster, Nonny, Dueling Dragons in a match,
  Abbaye des Morts sound and volume, NES, no First Boot after Install).
  m13e promoted to recovery, m12f retired.
- Bench 2026-11-28: pirry's YabaSanshiro 35.5 vs ours 22.3 presented
  frames/s in Sonic R (v1.1.3, decision 53; docs/emulator-survey.md).

## M11 + M12 — PortMaster and PICO-8 (done 2026-11-27, v1.1.1)

Released together as v1.1.1 (decision 48). v1.1.1 T3 round 4 (2026-11-27,
m12f on test128, the v1.1.1 update on original32): items 1–5 OK; the user
published v1.1.1 (GitHub latest); m12f promoted to recovery, m12e retired.

### v1.1.1 T3 round 4 (moved from STATUS)

**v1.1.1 checklist, round 4** (rounds 1–3: A/B, cursor, one rounded
bar, N64 fade, all OK on m12e; round 3 item 4: an update copied to
`MUOS/update` on original32 (old v1.1.1) showed no finishing screen, a
flashed v1.1.1 opened PortMaster slowly and then installed v1.1.0 by
itself at the next start. Cause: the background updater took GitHub's
latest (v1.1.0) whenever it differed from the card's, and its download +
unpack ran while the menu and PortMaster were used; the missing
finishing screen fits its unpack racing the manual one into the same
`rootfs.img.tmp` (the sha256 is taken from the stream, so a corrupt file
passed, and the trial boot fell back). Fixed in m12f: no background
updater, a lock on stage/fetch, newer versions only).
On **test128** (m12f, already installed through the new task):
1. Aplicativos → Ferramentas de sistema: "Buscar atualização online"
   right below "Instalar atualização do sistema", each with its new icon
   (tray with an arrow; cloud with an arrow); Aplicativos: Splore with
   its icon (cartridge + magnifier). Switch the language once (e.g.
   English: "Check for Online Update" right below "Install Firmware
   Update"), then back.
2. "Buscar atualização online" with Wi-Fi: "Você já tem a versão mais
   recente" or v1.1.0 offered (a developer image counts every release as
   newer): choose Cancelar; nothing is downloaded. Without Wi-Fi:
   "Conecte ao Wi-Fi primeiro".
On **original32** (now v1.1.0 after the automatic install):
3. Copy `MustardOS-R36S-port-v1.1.1.p2.img.gz` + `.p2.img.sha256` (the
   new build) to `MUOS/update`; Wi-Fi may stay on (v1.1.0's updater sees
   v1.1.0 = latest and does nothing); Aplicativos → Ferramentas de sistema
   → Instalar atualização do sistema: progress, restart, "Concluindo a
   atualização do sistema", restart; Informações → Detalhes do
   dispositivo: Compilação v1.1.1.
4. There: Ferramentas de sistema → Buscar atualização online with Wi-Fi:
   "Você já tem a versão mais recente (v1.1.1)" (GitHub's latest is
   v1.1.0, not offered); restart with Wi-Fi on and use PortMaster for a
   few minutes: nothing is downloaded (`MUOS/update` stays empty) and
   PortMaster opens and closes at its usual speed.
5. There: volume/brightness bar in the menu, a game and a port (same
   rounded bar), PortMaster A/B and no arrow, a PICO-8 cart (A = O).
After it passes: the user runs `build/release/publish-v1.1.1.sh` (it
tags the final commit; the image was built at e0f9e01 + docs, same
`port/device` tree).

### M12 — PICO-8

The user's focus after PortMaster, released with it as v1.1.1
(decision 48). Done:
1. Cores: Picante8 (MustardOS, GPL-3.0, muOS's default) and FAKE-08
   (MIT) built by `build-cores.sh`, pinned; `ROMS/PICO-8` assigned to
   Picante8 (schedutil). T2: both 60.0 fps on `ld45.p8` and a `.p8.png`.
2. Official PICO-8 (the user's own Raspberry Pi build, as dArkOSen and
   muOS): `muos-pico8` for muOS's ext-pico8-scale / -pixel cores
   (`-home MUOS/save/pico8`, `-root_path`, `-joystick 0`,
   `sdl_controllers.txt`); S91 unpacks `pico-8_*_raspi.zip` in
   `MUOS/bios/pico8` and shows the Splore app while PICO-8 is there; Fn+Start
   quits it. T2 with the user's 0.2.7: both modes and Splore run (640x480
   GLES2, PipeWire, muOS-Keys) and quit in ~1 s.
3. GNU wget with OpenSSL (BusyBox wget has no HTTPS).
4. Docs (README, CHANGELOG, known issues, findings, LICENSING: the
   official PICO-8 is never distributed); `t2-pico8.sh`; public checks.
Splore's BBS downloads: T3 round 1 OK.
5. **v1.1.1 T3 fixes (m12c, done to T2 2026-11-26):** `sdl_map_line`
   falls back to `board/sdl_map` (fresh cards had A/B swapped in SDL
   programs: ports, PortMaster, official PICO-8, PPSSPP, Flycast); SDL2
   patch 0004 (no default KMSDRM cursor); `muos-levelbar.so` preloaded
   into ports, applications and PICO-8 (GL, EGL, SDL renderer; dlsym
   wrappers for frt and pysdl2); FAKE-08 patched to A = O.
   `t2-levelbar.sh` PASS (board mapping on a fresh store, bar in
   PortMaster's GUI / TurboTableTennis / PICO-8, cursor plane off);
   t2-pico8 (both cores 60.0 fps), t2-portmaster and NES 59.99 fps PASS.
6. **Round 3 item 4 (m12f, 2026-11-27):** updates over Wi-Fi are manual:
   Task Toolkit "Check for Online Update" (`SORT_AFTER: Install Firmware
   Update`, frontend patch 0013) offers a release only when its version
   is newer, asks before downloading (progress) and before installing;
   `muos-update auto` removed; `flock` on stage/fetch; `update-task.sh`
   helper; texts in all 31 languages; the port's glyphs `muxtask/update`,
   `muxtask/cloud`, `muxapp/splore` in the MustardOS theme (the internal
   theme: every theme falls back to it). T2: `t2-online-update.sh unit`
   PASS (GitHub's v1.1.0 not offered to v1.1.1; latest; Cancel; Download
   + Later with progress), menu run (order, icons, pt-BR, "latest"
   dialog), and the full install of m12f from the menu (download, unpack,
   trial boot with the finishing screen, write-p2 verified).
6. **One bar (round 2 request, m12d):** `muxretro --level-assets`
   (patch 0005) exports the in-game bar of the active theme;
   `muos-levelbar.so` draws it (GLES2 / SDL textures, muxretro's hold and
   fade) in ports, applications, PICO-8 and the standalone emulators
   (launchers preload it; DraStic after its hook). T2 on the bench:
   t2-levelbar.sh PASS with the theme's bar in PortMaster's GUI,
   TurboTableTennis, PICO-8, Mupen64Plus (60.1 VI/s), PPSSPP 2021,
   Flycast, DraStic (A/B: no cost beyond scene noise). YabaSanshiro and
   ScummVM standalone unverified (no test content).
7. **Round 3 (m12e):** the bar rounded as the menu's in muxretro and
   muos-levelbar.so (panel, track, indicator in slices; checked in
   muxretro's own frame with the grab-only mode, PICO-8 and the GL path);
   N64 Fn+Start: Mupen64Plus's own Stop mapping off, fade then SIGTERM
   (`t2-quit-fade.sh` PASS, autosave written). t2-levelbar, t2-pico8,
   t2-portmaster, NES 60.00 fps PASS.

### M11 — PortMaster (and muOS applications)

Goal: Aplicativos → PortMaster installs and runs ports as on muOS
(PortMaster's own muOS variant, `muos.portmaster.zip`, unmodified), and
ports start from the Ports system with saves, the volume bar and a quit
chord. Survey (2026-11-26): PortMaster 2026.11.17-0700; 1518 ports, 933
aarch64-only, 204 armhf-only (no 32-bit userland: unsupported); all
runtimes checked (mono, weston_pkg, frt, gmtoolkit, dotnet, godot, zulu,
renpy, pyxel) are zlib squashfs, which the kernel mounts (loop + squashfs
zlib built in): no kernel change.

Items:
1. Python 3 in the rootfs (Buildroot: ctypes/libffi, ssl, zlib, json,
   sqlite as harbourmaster needs; pyc only) for harbourmaster/pugwash
   with pySDL2 on the system SDL2.
2. Applications in the frontend loop: action `app` (muxapp writes
   `/run/muos/application`) runs `mux_launch.sh` as upstream frontend.sh
   (governor, foreground, requests cleared, back to the app menu); app
   folders from `/opt/muos/share/application` and `MUOS/application`;
   `/run/muos/storage/application` for PortMaster's app ports.
3. muOS shims PortMaster and its ports use (port-own, MIT):
   `/opt/muos/script/var/func.sh` (GET_VAR/SET_VAR/LOG_*),
   `/usr/lib/gamecontrollerdb.txt` (muOS-Keys under PortMaster's
   "Deeplay-keys" name, as upstream gamecontrollerdb.sh),
   `/roms/ports/PortMaster` → `MUOS/PortMaster`.
4. Install on first launch: the PortMaster app downloads the pinned
   release zip (sha256-checked) or takes `MUOS/update/muos.portmaster.zip`
   offline, unzips it to p3 (`MUOS/PortMaster`, `ROMS/Ports`), then
   PortMaster updates itself. Not in the image: gptokeyb is GPL and 7zzs
   LGPL (no source duty for the port; LICENSING records it).
5. Ports launch: core `external` content (`ROMS/Ports/*.sh`) runs under
   bash with the SDL/audio environment, governor, Activity tracking;
   Fn+Start quits (muhotkey, as the standalones); the Ports system
   assignment and catalogue (`External - Ports`).
6. Graphics for ports: SDL2 KMSDRM on libmali, PortMaster's gl4es
   (`libgl_muOS.txt`), weston_pkg; T2 with free ready-to-run ports (one
   SDL2, one GL/gl4es, one runtime squashfs such as frt or love).
7. Native touches (as for the heavy systems): volume/brightness bar in
   ports, sleep/resume while a port runs, the low-battery guard.
8. Docs and licences (README, known issues: armhf ports unsupported;
   LICENSING; procedures), image v1.1.1 at the end.

**Progress (2026-11-26):** items 1–5 and 8 implemented; item 6 by T2
with real ports; item 7: the volume/brightness keys work in ports, no
on-screen bar (as the standalones; known issue), libretro ports get
muxretro's bar through the `/usr/bin/retroarch` shim. T1: Python 3.12.15
imports harbourmaster and its deps under qemu. T2 on m11a (trial root):
network install 6 s; harbourmaster CLI installed sdlsopwith,
turbotabletennis (+ frt_3.5.2 runtime), 2048; Sopwith and the Godot port
ran and quit in 1–4 s; the install task ran on the progress screen.
Fixed on the way: the quit chord waits for the whole process group
(Sopwith ignores SIGTERM), leftover groups and runtime mounts are cleaned
after a session, the installed check (harbourmaster deletes
pylibs.zip), SDL2_image JPEG (the GUI crashed on `no-image.jpg`), busybox
tar `.tar.xz` (Noto fonts) and `timeout`. m11b (p2 `bd535fda…`) carries
the fixes; `t2-portmaster.sh` is the repeatable T2.

T2 tests: Python T1 (qemu imports of harbourmaster deps), app launch
loop, PortMaster install from the zip and from the network, port
launch/quit/return × 3, sleep in a port. Expected T3: PortMaster UI
navigation and a port download; a played port with sound; quit chord;
volume bar; one GL port.


## M10 — experimental hardware reach (done 2026-11-26, v1.1.0)

Plan, items and T2 results (moved from STATUS):

Goal: v1.1 runs on more R36S units and with more Wi-Fi dongles, labelled
experimental (decisions 43–44; the port can't test them: feedback via
issues). Wi-Fi first (no bootloader write), then the variants.

Items:
1. Worker: any USB Wi-Fi dongle the kernel drives (modalias → wireless
   module, vendor Realtek drivers first; 8188fu is built in), interface
   by phy80211, radio off unloads it; the 8821cu-only paths (CD-ROM
   switch, warm-reboot reset, C2H watchdog, stuck-scan reset) stay
   gated on the 8821cu.
2. Hotplug rule + adapter row for any such dongle; autoload blacklist
   for the USB Wi-Fi modules (the worker loads them).
3. Firmware for the mainline drivers (mt7601u, rt2800usb, rt73usb,
   rtl8192cu, r8712u, r8723au) from linux-firmware, pinned, licences in
   LICENSING/THIRD-PARTY.
4. T1: detection against a fake sysfs; T2: the 8821cu regression set
   (radio, toggle loop, wake, hotplug, liveness).
5. Model DTBs (`dtb-survey.sh`, log `build/logs/m10/dtb-survey.tsv`):
   wave 1 = the 22 dArkOSen models on the port's board type (rg351mp
   U-Boot DTB) at 640x480 with the port's input names and key codes
   (Panel 0 keeps the port DTB: dArkOSen's Panel 0 has the glitching
   29 MHz timing). Build: dArkOSen DTB + the mmc aliases (`fdtput`),
   as `model-<sha12>.dtb` keys in dtb-variants.txt, in p1 and in p2's
   boot files. Not yet: 13 rg351v clones and R50S (other input names),
   7 soysauce (rg351p board), 1024/720 panels (frontend resolution).
6. Card-root selectors (`.bat`, `.sh`, `.command`) writing p1
   `model.txt` (a model id or `default`) from p1 `models.txt`.
7. `muos-model` (Linux, as `muos-undervolt`): early in the boot, a
   `model.txt` that main doesn't boot arms a one-shot trial with that
   DTB (same kernel) and reboots; the menu up 20 s promotes it; a
   failed trial renames `model.txt` to `.failed`. No U-Boot change, so
   v1.0 users get it through the update; boot-sync keeps the model
   across kernel updates; the undervolt rows say unavailable on a model.
8. Audio and battery come with each DTB (all wave-1 models: speaker +
   jack detection, dArkOSen `alsa_path` SPK_HP; no gamma key there).
9. Docs (README driver and model lists, hardware-findings,
   known-issues), v1.1.0 image at the end.

**Done to T2 (2026-11-26):** all 9 items.
- Wi-Fi (1–4): detection 15/15 fake IDs + the real 8821cu
  (`t2-wifi-detect.sh`); radio, toggle loop, C2H watchdog with the new
  hotplug path, wakes 9.3/8.9 s.
- Models (5–8): 22 model DTBs (exact deltas); `muos-model` both ways +
  give-up path on the bench with a Panel 4 test DTB (input names, root,
  Wi-Fi under it; `t2-model.sh`); selector T1.
- m10a through the update path from m9k: p2 written, boot-sync put the
  model files and selectors on p1, undervolt kept; detection, radio,
  4-cycle toggle, NES 59.97, wake 9.0 s: all pass.
- **v1.1.0** public built at `ce15e0f` (raw `8378de0c…`, p2 `8bedd242…`,
  32 checks), source zips packed (`build/release`), notes
  `build/release/v1.1.0-notes.md`; publishing after the T3:
  `build/release/publish-v1.1.0.sh` (the user runs it).
 **T3 (v1.1.0 public on original32,
2026-11-26):** 8/8 ok — update from v1.0.0 with progress screens, Build =
v1.1.0, Wi-Fi at power-on, toggle, replug, wake, the selector (item 7
first failed: `./select-model.sh` is "permission denied" on the FAT p1,
which udisks mounts `showexec`; the docs now say `sh select-model.sh`
and give a hand-written `model.txt` as fallback; scripts unchanged),
Undervolt rows. Extra: the user's TP-Link 2357:0115 (RTL8822BU)
hot-plugged in place of the 8821cu: 88x2bu, 5 GHz at 867 Mb/s, RSSI
-38 (hardware-findings "USB Wi-Fi drivers"). m10a promoted to recovery,
m9k + v1.0.0 local files retired.

## M9 — public v1.0 (done 2026-11-26, v1.0.0)

**Close (2026-11-26):** v1.0.0 T3 ok (update screens, Build = v1.0.0,
Task Toolkit in Português, Wi-Fi at power-on); m9k recovery, m9f retired.
The user's first publish run pushed main + tag but the release API gave
403 (token read-only on Contents); after the token fix the re-runnable
script created the release (latest) with the 8 assets. README: only
Panel 0 and RTL8821CU tested, others planned, feedback welcome.
Hardkernel's forum answer: ask Rockchip; strategy unchanged (decision 47).

Logs `build/logs/m9/`. Plan in STATUS. M8 closed first: **M8g T3
(2026-11-22):** 1, 3, 5 ok; 2 ok with two keyboard findings (the
preview showed every letter as `[l]`; a name typed for the game's own
save dialog arrived as its last letter only); 4 ok (fonts render, no
empty boxes) but Japanese mostly and Chinese partly in English (upstream
text). Decision 29: the standalone stays the ScummVM default. m8g
written to p2 with the user present (old p2 `0b1e8978…` kept as
`MUOS/trial/p2-previous.img`) and promoted to recovery, m8d retired.

**Licences and publication round (2026-11-25, decisions 33–38):**
docs cleanup (decisions.md, STATUS trimmed, M1–M7 and the M8
experiments archived, roadmap M9 rewritten). L1 `docs/LICENSING.md`
(single source, request log, community-practice reference; absorbs
license-requests.md); pending-licenses.json and THIRD-PARTY.txt
reconciled; Gambatte/FCEUmm into `build-cores.sh` (T2 NES 59.98, GB
59.99); rtl8821c BT firmware out (firmware-inputs remove list; a stale
copy in the Buildroot target was caught by the new public check); the
U-Boot "dirty" banner closed (patched source tree). The libmali ships
unmodified (post-build copies the Hardkernel binary over the patchelf'd
one; T2 DC 59.9 Hz with it bind-mounted). L2 MustardOS compliance: boot
logo "MustardOS", THIRD-PARTY/NOTICE/README unofficial-port and support
notice, Information → Device Details help texts (EN, pt-BR), credits + CC BY-NC.
L3 `make-source-bundle.sh check` covers the whole public image (frontend
and muxretro trees, submodules, YabaSanshiro deps, dArkOS patches,
legal-info: fixed for the 4.4 headers' COPYING). L4 history scan: no
secrets (device Wi-Fi/SSH values searched in all 2936 blobs: 0), no
ROMs or third-party binaries; README, NOTICE, LICENSE; updates from
laurorual/MustardOS-R36S-port. L5 `prepare-image.sh` (Plan B; T1 strip →
inject → present on m9c and on the public rc1; dn.odroid.com blocks
scripts: manual browser download into the cache). L6
`MustardOS-R36S-port-v1.0.0-rc1` built (public: 24 checks pass, `.img.xz`
+ p2 update assets) with the developer twin m9d (same rootfs) for the
trial-root T2. Polish: install guide EN/pt-BR, CHANGELOG, known issues,
release notes template.

1. **ScummVM virtual keyboard — done to T2:** `port/patches/scummvm/0001`
   (both builds; `build-scummvm.sh` applies `port/patches/scummvm/*` to
   the standalone's archive and once to the tree for the core): a plain
   character shows as itself, named keys keep brackets; the submitted
   keys go through a paced event source (one event per 60 ms: key down,
   up, next key) instead of all at once, because SCUMM keeps one key per
   game tick (`_keyPressed`). T2: core 100 % audio, standalone starts;
   the typing itself is T3.
2. **Decision 29 — done to T2:** core-assign.txt `SCUMMVM|ext-scummvm-sa`;
   `coredb-governors.py` now sets the system's `runtime` from the
   default's section (external → `"runtime": "external"`, libretro →
   none). Saturn had the same latent gap (external default, no runtime;
   only the S91 seed made it work).
3. **CJK menus — done to T2:** upstream's pack (also the 2026-11-22
   release `cc36ab2`) leaves Japanese ~86 %, Chinese Traditional ~80 %
   and Simplified ~39 % in English. Port overlays
   `port/packaging/language/{Japanese,Chinese (Simplified)}.json`: the
   1552 short labels (≤ 60 characters, one line) still in English, from
   every visible screen (not muweb, Bluetooth, HDMI, USB link, terminal,
   media), translated by the agent; format specifiers checked against
   the frontend's `translation_safe` rule. Help texts stay English;
   Traditional Chinese unchanged (an OpenCC conversion was blocked: pip
   install denied). T2 screenshots `build/logs/m5/shots/m9-*.png`.
4. **Undervolt opt-in (decision 28) — done to T2:** frontend patch 0012
   adds "Undervolt" below "Processor Maximum" (label and help through
   `translate_specific`, no lang-struct change; pt-BR, ja, zh in the
   overlays); `muos-undervolt` (sync, arm, promote, status); the image
   build generates the undervolted DTB (`make-dtb-uv.sh … 50 25`, the
   same `84611ef0394d` as this unit's) and writes p1 `dtb-variants.txt`.
   T2 on the device: off via the script (trial boot, promoted after 20 s
   of menu), then on through the UI (Right, B: arms, reboots, promoted):
   main = undervolt, previous = stock again. Fixed after: the booted DTB
   is cached per boot (arm rewrites the trial record a trial boot came
   from), the row reuses the overclock glyph.
5. **Image m9a** (raw `093d64ce…`, p2 `ed83f5f4…`): T1 373 ELFs, 0
   missing; trial-root T2 `build/m9/t2-m9a.sh` (logs
   `build/logs/m9/trial-m9a/`): checks (undervolt available, coredb
   default/runtime), sweep 44 ok, NES 59.96, sdcard, SFTP jail, ScummVM
   core + standalone, Flycast standalone, wake (1 slow frame): all pass.
   Written to p2 2026-11-22 with the user present (old p2 `678e3766…`).
   **M9a T3 (2026-11-22): 1–5 ok** → m9a recovery, m8e retired.
6. **Decision 31 — done to T2:** Traditional Chinese overlay converted
   from the Simplified texts (upstream + port) with OpenCC `s2twp`
   (`build/tools/opencc-venv`): 2062 strings; English left only where
   Simplified has none.
7. **Manual undervolt values (the user, M9a T3) — done to T2:** rows
   "Processor Undervolt" (−25…−100 mV) and "Graphics Undervolt"
   (0…−75 mV) below Undervolt (patch 0012, `danger/uv_cpu|uv_gpu`, mV),
   default −50/−25; the image build writes all 16 DTBs and `uv-C-G=`
   lines to `dtb-variants.txt` (the bench p1 got the same set); `sync`
   reads the values back from the booted DTB. Screenshot
   `m9b-danger-uv.png`; voltages beyond the default are untested (user's
   choice: visual check only).
8. **Items 5–6 (licences, source):** `third-party.sh` →
   `THIRD-PARTY.txt` in the image (every pinned component, licence,
   source offer); `docs/license-requests.md` (drafts for Hardkernel,
   Exophase, trngaje, steward-fu, MustardOS); `make-source-bundle.sh
   check|bundle` + `build-image.sh legal-info`; public variant: 18/18
   `check-public-image.sh` checks pass.
9. **Item 8, update path — done to T2:** `muos-update stage|resume` +
   Task Toolkit "Install Firmware Update": NAME.p2.img.gz + sha256 in
   `MUOS/update`, unpacked to the trial root, armed, reboot; after 30 s
   of menu `write-p2`, reboot (a failed trial falls back and is marked
   failed). Image m9b (raw `dcd4276e…`, p2 `ce6694f8…`, T1 0 missing)
   installed on the bench this way (stage → trial → write → main m9b).

### M9 rounds 2026-11-25/26 (moved from STATUS)

**Round of 2026-11-25 — done to T2:** docs cleanup; L1 LICENSING.md
(Gambatte/FCEUmm in `build-cores.sh`, BT firmware out, unmodified
libmali); L2 MustardOS name and support notice (logo, README, NOTICE,
THIRD-PARTY, Device Details help, EN/pt-BR); L3 source bundle covers the
public image (`make-source-bundle.sh check` passes); L4 history scan
clean, README/LICENSE/NOTICE, updater repo; L5 Plan B `prepare-image.sh`
(T1 on m9c and rc1); L6 rc1 built (24 checks) + m9d trial-root T2 10/10
(sweep, NES 59.97, GB 59.98, slot 2, SFTP jail, DC 59.99 Hz, DraStic,
N64, PSP 15.5 swaps/s), m9d written to p2. Polish: install guide EN/pt-BR,
CHANGELOG, known issues, release notes template.

**rc1 T3 round (2026-11-25):** fresh-card defaults (English, 50 %,
startup volume "previous", debug_mode 0), `/etc/issue`, boot logo from
the press-kit boot screen; check-public-image 29 checks; m9e T2, on p2;
history rewritten to the no-reply e-mail; m9d promoted to recovery.

**rc2 published** as a GitHub pre-release by the user (2026-11-26).
**Next (was):** the GitHub pre-release of rc2 (T3 ok):
`make-source-bundle.sh bundle`, assets, notes (decisions 40–41). The
repository is public (pushed by the user 2026-11-25, `a62c25b`); later
commits are pushed by the user too. **Done 2026-11-26:** kernel/DTB
updates through the update path (`muos-boot-sync`, procedures.md; m9g
T2: two failed tries → given up, success path, the full stage → trial
root → write-p2 → arm → trial → promote with the undervolt DTB mapped,
boot-slot 4/4, NES 59.96); bench back on test128 (m9f, p3 restored), now
p2 = m9g. v1.0.0 built (29 checks); source zips via `make-source-bundle.sh
pack`. **Next:** v1.0.0 T3 (above) → the user publishes v1.0.0 as a normal
release (bundle + pack at that commit). **Done 2026-11-26 (night,
autonomous):** update progress screens (frontend patch 0013 + `muos-update
finish`), faster write, battery guard, Task Toolkit texts in 31 languages
(`task-texts.py`), Build = release; m9k + v1.0.0 built, v1.0.0 tagged,
source zips packed; publishing left to the user (the push was refused to the agent). **Next:** v1.0.0 T3 (above); then
post-v1.0 (roadmap: variants, dongles, next MustardOS release). Done 2026-11-25 evening: kernel patch 0011 (battery finish), trial
boot T2, promoted; rc2 rebuilt with it.

## M8 — card layout and the heavy systems (done 2026-11-22)

Logs `build/logs/m8/`. Image `test128-m8-20261120` (raw `fbd4871c…`, p2
`0f723304…`) on p2 since 2026-11-20 ~03:05; U-Boot `159e086c…` written
the same night (user's exception for that night: U-Boot, partition table
and p2 writes allowed while away, avoiding writes likely to lose SSH).

1. **Slot 1 = mmcblk0 (decision 16) — done to T2:** kernel patch 0009
   (host and mmcblk index from the `mmcN` DT alias, upstream v5.9/v5.10
   behaviour) + DTS aliases mmc0 = sdmmc (slot 1), mmc1 = sdio. Trial
   kernel T2 (mmc0/mmcblk0 = ff370000, t2-sdcard, NES 59.97), promoted
   (main `Image-331eebd4a643` + `panel0-c97151d0ec1a.dtb`).
2. **U-Boot: root by device, quiet boot, boot logo — written, T2 passed:**
   bootargs `root=/dev/mmcblk0p2`, `console=ttyFIQ0` only, `quiet
   loglevel=3`; no autoboot delay (stock odroidgoa value, was 3 s); no
   diagnostic LCD text (probe-quiet.patch, boot profile only:
   `uboot-ref` still byte-identical to the M2 card); `muos_boot` shows p1
   `bootlogo.bmp` after validating it (640x480, 24 bpp, uncompressed,
   pixels inside the file: the decoder has no bounds checks); text only
   on failures. T0 37/37 (ASan/UBSan, 10 new logo cases). Written from
   main with read-back (previous U-Boot `65fb3dcd…` saved: p3
   `MUOS/trial/uboot-previous.img`, host `build/m8/`). First boot: cmdline
   as above, frontend loop at 10.9 s uptime (12.7 s before) plus ~3 s
   less in U-Boot; `t2-boot-slot.sh` 4/4 (main, corrupt main -> previous,
   bad trial consumed, main again).
3. **Boot logo:** `make-boot-logo.py` (greys only, Noto Sans; own art, no
   MustardOS assets): p1 `bootlogo.bmp` for U-Boot and the same picture
   from muos-rc start (`muos-splash bootlogo.fb.gz`) until the frontend.
   Visual result is T3.
4. **p2 1 GiB, slot-2 swap — not done:** the card's p3 holds the Wi-Fi
   profile and the trial root, so moving it remotely risks SSH; needs
   the user (host reflash + p3 restore, or a planned migration).
5. **Wake in a game (M7 T3 note) — done to T2:** woken in a game, Wi-Fi
   stays down until the game ends (watcher, network/deferred quiets the
   USB watchdog; T2 hook `wifi-wake-in-game`). T2 (real mem sleep, RTC
   wake, NES): 40 s in game after the wake with Wi-Fi down, dwc2 unbound,
   no watchdog rebind; Wi-Fi up 9 s after the game quit; 3161 frames
   after the wake: 10 at 18.5-25 ms, 8 at 25-50, 2 over 50 (peak 40 ms
   in the steady window).
6. **Cores (decision 20) — built, T1:** parallel-dc (libretro/flycast,
   installed as `flycast_libretro.so`, `arm64_cortex_a53_gles2`), melonDS
   (`odroidgoa`), YabaSanshiro (`arm64_cortex_a53_gles3`), PPSSPP libretro
   (built, not shipped). coredb post-build: unshipped externals dropped,
   "extra" unmarked on the defaults.
7. **dArkOSen's choices (the user, 2026-11-20):** dArkOS RK3326
   `es_systems.cfg`: PSP standalone PPSSPP (v1.20.4 + its patches,
   `ppsspp.ini`/`controls.ini` RG351MP), NDS DraStic, DC flycast (32-bit
   default; 64-bit flycast here), Saturn YabaSanshiro standalone (HLE).
   Clone `build/darkos-src` (tree only, blobs on demand).
8. **PSP — standalone PPSSPP, done to T2:** `build-ppsspp-sa.sh` (SDK gcc,
   dArkOS flags; no SDL2_ttf, as dArkOS: atlas fonts), `muos-ppsspp`
   (memstick p3 `MUOS/port/ppsspp`, dArkOS defaults copied once, OpenGL
   forced, muOS-Keys label mapping), `muos-frontend` dispatches
   `ext-ppsspp`, sleep stops/continues it, Fn+Start quits
   (`QUIT_STANDALONE` hotkey -> `muos-standalone-quit`, SIGTERM). T2:
   God of War starts, 30 Hz content, after menus mostly 7-8 presented
   frames/s with auto frameskip (heaviest PSP game; verdict is T3);
   Fn+Start quits PSP and N64 from the frontend. libretro PPSSPP: GoW at
   15 of 30 Hz (960x544 muxretro default).
9. **NDS:** melonDS 22-23 fps (JIT on, threaded renderer ~23):
   unplayable. DraStic r2.5.2.2 (dArkOS binary) runs on this rootfs
   (all libraries present) once SDL renders with vsync
   (`SDL_RENDER_VSYNC=1`; without it KMSDRM pageflip -22, black screen);
   ~70% of one core in NSMB. Not integrated: licence (decision 23) and
   its controls need remapping to muOS-Keys (select 8, start 9, hat).
10. **DC and Saturn need BIOS:** parallel-dc's HLE (REIOS) hangs at boot
    on Power Stone 2 (no frame in 75 s, also without threaded rendering);
    YabaSanshiro refuses to start without the real BIOS (HLE only by a
    debug option). Decision 24.
11. **Trial root T2 (m8):** sweep 44 ok / 10 bounces (same set as M7),
    NES 59.96, t2-sdcard, t2-sftp-jail, Wi-Fi toggle 3/3, PSP and MK64
    start/quit; written to p2 (previous p2 `50a5c24d…` saved).
12. `trial-guard.sh` (p3 user init, unattended trial boots) is in the
    repo now; removed from the card at the end (user_init back to 0).
13. **Night-1 T3 (2026-11-20, the user):** 1, 2, 4, 6 ok; 3 PSP runs but
    slow (asked: dArkOSen's PPSSPP settings, or its other PSP emulator);
    5 micro stutters after a wake, and the Power press felt slow (game
    froze late, screen off later); 7 after the new emulator. Decisions:
    23 the fastest emulator for every system, closed source allowed; 24
    BIOS provided (`dc_boot.bin`, `dc_flash.bin`, `saturn_bios.bin`); 25
    layout session accepted (user present).
14. **Sleep/wake (T3 5) — done to T2:** muos-suspend turns the screen off,
    stops a standalone emulator and mutes first (muxretro's ~1.3 s
    auto-save now runs behind a black screen; dArkOSen's sleep hook also
    blanks first). Woken in a game, the paused frame shows for 3 s
    (`settings/power/wake_hold`, ms), then sound and game resume:
    `t2-wake-frames.sh` (NES, 2 wakes) 10-11 slow frames up to 238 ms in
    the first 2.8 s (page flip) -> none. dArkOSen does nothing special on
    wake (kernel thaw, then its post hook).
15. **PSP (T3 3) — done to T2:** dArkOSen runs `ppsspp.ini.sdl` (copied
    over ppsspp.ini each start; not the file we had seeded) and offers
    `standalone-2021` (v1.12.3). `t2-psp-fps.sh` (the user's states; v1.12
    loads its state with L3): see hardware-findings "PSP performance".
    Default now `ext-ppsspp-2021` (`build-ppsspp-sa.sh build 2021`: dArkOS
    2021 patches, `-include` fixes for GCC 13, `-no-pie` for its
    non-PIC bundled FFmpeg; own memory stick p3
    `MUOS/port/ppsspp-2021/ppsspp`, SAVEDATA linked to the 1.20 one;
    defaults from dArkOS 2021 sdl ini with InternalResolution 1 and
    FrameSkip 1). v1.20.4 stays as `ext-ppsspp`. God of War ~31 emulated
    fps (full speed) in the user's scene.
16. **NDS — DraStic, done to T2:** `build-drastic.sh stage` (dArkOS
    binary r2.5.2.2 + BIOS replacements, database, logos; no usrcheat.dat),
    `muos-drastic` (working dir p3 `MUOS/port/drastic`, binary copied in),
    drastic.cfg = dArkOS RG351MP with the controls moved to muOS-Keys;
    `ext-drastic` added to the coredb (upstream has no NDS external).
    NSMB full speed; sleep/wake ok; Fn+Start quits (SIGKILL after 2 s).
17. **DC — Flycast v2.7 (flyinghead), done to T2:** `build-cores.sh`
    row `flycast2` (CMake, LIBRETRO, GLES3), installed as
    `flycast_libretro.so`; Power Stone 2 with the BIOS 36-43 fps.
    Saturn with the BIOS ~21 fps (Sonic R).
18. **One-shot migration `m8-heavy-defaults` (S91):** folder seeds and
    per-game assignments equal to the old defaults move (PSP ext-ppsspp
    -> ext-ppsspp-2021, NDS melonDS -> DraStic).
19. **Image `test128-m8b-20261120` — p2 1 GiB (items 3):** firmware.defconfig
    1G; firmware-image.sh moves the M2 base p3 behind the new p2 and
    rewrites the MBR (same disk id); `firmware-inputs.py pin-tree/pin-file`.
    Trial root T2: sweep 44 ok / 10 bounces, NES 59.98, t2-sdcard,
    t2-sftp-jail, Wi-Fi toggle 2/3 then 4/4 (one cycle SCANNING 150 s),
    PSP/NDS/DC start and quit, wake frames 2/2. Flashed with the user
    present (2026-11-20 ~17:25, host reader): `card-p3.sh backup`,
    `flash-card.sh host ... --grow`, `card-p3.sh restore` (6539 entries);
    first boot: p2 1 GiB (468 MB free), p3 116 GiB, migration ran, NES
    59.98, menu sleep 1/1. `make-recovery-image.sh`/`device.sh capture`
    now take the 1152 MiB prefix.
20. **m8b T3 (2026-11-20 evening, the user):** 1, 2, 5, 7, 10 ok; 3 sleep
    good but the 3 s wake hold felt slow; 4 GoW playable with frameskip 1
    but with graphics problems; 6 NDS ok, a small black cursor at the top
    left, no auto load of the state, wants dArkOSen's two-screen layout;
    8 DC not playable; 9 Saturn slow (try dArkOSen's standalone). New
    rule (AGENTS.md "Heavy Systems"): heavy systems = maximum performance
    first (closed source, standalone, R36S settings, overclock), dArkOSen
    first reference; native touches second. Decisions 26 (slot-2 swap,
    the spare card may be erased) and 27 (DraStic and other closed parts in
    the developer and the public image; publication only after the
    licence answers).
21. **PSP graphics — done to T2:** screenshots of GL emulators
    (`t2-swapstat.sh grab`, `t2-psp-fps.sh` T2_PSP_GRAB): dArkOSen's
    v1.12 ini renders non-buffered (`RenderingMode = 0`): no sky, no
    post-processing. Buffered: ~8 % slower at a fixed clock; default now,
    applied once to a seeded ini (`.muos-buffered`).
22. **NDS — advanced DraStic, done to T2:** `build-drastic.sh stage-adv`
    (trngaje advanced_drastic `d445a56` dArkOS lib, drastic_layout
    `e8dc3eb` 640x480 art, upstream muOS's drastic-trngaje drastic.cfg with
    the muOS-Keys controls and dArkOS's performance settings), installed at
    the m8b path `/opt/muos/share/emulator/drastic`; `muos-drastic` keeps
    p3 `MUOS/port/drastic` (saves kept; the m8b drastic.cfg becomes
    drastic.cfg.plain once). Layout vh_s0 by default, auto save state on
    exit/SIGTERM (slot 10, ~0.5 s) and auto load; no cursor plane. NSMB 60
    fps. `libmucursor.so` (upstream cursor shim) built and shipped.
23. **DC — Flycast 2022, done to T2:** `build-cores.sh` row `flycast2022`
    (libretro/parallel-dc `4c293f3` + dArkOS's makefile/per-pixel patches
    from `port/patches/cores/`, goadvance platform tuned for the A35, no
    OpenMP), coredb "Flycast 2022 (dArkOSen)" default, migration
    `m8c-dc-2022`. `t2-dc-fps.sh` (user's fight state on v2.7: 38 ms
    frames; attract: core 6.5 ms vs 11.6 ms).
24. **Wake stutter — root cause, done to T2:** the slot-2 card's resume
    rescan spins on CPU0 (hardware-findings "Wake in a game"). Kernel patch
    0010 (dw_mmc set_ios waits sleep; trial boot, t2-sdcard, NES 59.94,
    promoted: main `Image-be499e33d4eb`), muos-suspend resumes the game on
    CPU1-3 while Wi-Fi is deferred, wake hold default 0.
25. **Saturn:** dArkOSen runs YabaSanshiro standalone (christianhaitian
    `pi4-1-9-0`, retro_arena port, low-res mode, SH2 cache off); it needs
    Boost (system, filesystem, date_time, locale), not in the SDK/rootfs.
    The libretro core runs with threads off (only the sound thread).
    Done in the M8c T3 round (item 30).

**M8c T3 (2026-11-20 night, image m8c):** 1 wake in NES, 2 PSP buffered
(a little slower, kept), 3 NDS layout, 6 NDS sleep, 8 regression ok;
4 stylus on the left stick (wanted right), 5 NDS resume loads an old
state and Fn+Start freezes for seconds, 7 DC better but uneven speed and
half resolution; 9 slot-2 swap: spare card flashed with m8c.

26. **NDS quit — done to T2:** Fn+Start reached DraStic twice: the hook's
    own HOT_QUIT started the auto save state, muos-standalone-quit's
    SIGTERM arrived during it ("busy saving old one", deadlock), SIGKILL
    5 s later left an empty `_savestate_temp.dss`, so the next start loaded
    the old slot 10. muos-standalone-quit now only waits for DraStic
    (SIGTERM after 8 s, SIGKILL 5 s later); muos-drastic drops an empty
    temp state. T2: quit in ~1 s, slot 10 rewritten, the next start loads
    it.
27. **Quit indicator — done to T2:** muos-standalone-quit drops the
    backlight to a sixth while a standalone emulator saves and quits and
    restores it after (65 → 11 → 65).
28. **NDS stylus on the right stick — done to T2:** touch cursor on a2/a3,
    the vertical d-pad on the left stick (build-drastic.sh, the shipped
    drastic.cfg and a one-time migration of the user's, marker
    `.muos-rstick`).
29. **DC Flycast 2022 options — done to T2** (`t2-dc-fps.sh`, now per the
    DC folder's core, test state `MUOS/t2/dc-fight-2022` = the user's
    fight): base (320x240) 25 ms mean frame, 16/33 ms alternating, 81
    underruns; 640x480 costs nothing (23 ms); + `reicast_framerate=normal`
    a steady 33 ms (30 shown), 60 emulated fps, 4 underruns; synchronous
    rendering 59 shown but 53 emulated (slow motion) and 0.5 s audio
    missing. Default by migration `m8d-dc-2022-opts` (640x480 + normal).
30. **Saturn standalone YabaSanshiro — done to T2:**
    `build-yabasanshiro-sa.sh` (static Boost 1.83.0, offline deps
    zlib/json/libchdr/libpng pinned, GLES3 by EGL without a desktop
    libGL), `muos-yabasanshiro` (p3 `MUOS/port/yabasanshiro`, ES-style
    input.cfg for muOS-Keys), Fn+Start SIGTERM (quit ~1 s), default by
    migration `m8d-saturn-sa` (libretro selectable). Sonic R: title 23-24
    fps, intro/race 10-20 swaps/s at 1008 MHz (thermal, 81-83 °C); the
    libretro core in the race 18.6 of 60 emulated fps (31 %). Game speed
    of the standalone not measured (frame skip): T3 compares both.
31. **Image m8d** (raw `c7520a89…`, p2 `37d7194d…`): trial-root T2
    (`build/m8/t2-m8d.sh`): sweep 44 ok, NES 59.96, sdcard, SFTP jail,
    Wi-Fi toggle, DC 640x480 steady 33 ms frames (75 °C), NDS quit ~1 s
    with the state written, Saturn start/quit, PSP 11.9 presented (m8c
    11.7), wake 3 slow frames ≤ 25 ms: all pass; written to p2
    2026-11-20 ~23:50. m8c promoted to recovery, m7d retired.
32. **Slot-2 swap (decision 26):** the spare card flashed with m8c boots in
    slot 1 (SDR50); test128 in slot 2 runs at SDR104, ~62 MB/s, no errors:
    the slot-2 problem was that card in slot 2. Slot 2 stays empty.

**M8d T3 (2026-11-21 night, image m8d, the user):** 1 stylus, 2 NDS
resume/quit, 3 PSP closing, 7 regression ok; 4 DC still fast in the BIOS
and Capcom logos and slow mid-fight; 5 Saturn standalone slow (sound
fine), Select closed the game or left a black screen; 6 the only other
Saturn core offered was Yabadabadoo, which fails. Notes: NDS touch on R3
(the user's choice, default from now on); Fn+Start should fade, not jump
to dark. The rest of the night unattended.

33. **DC speed — done to T2:** `t2-coremeter.c/.sh` (dlsym hook entered by
    a tail jump, so RTLD_NEXT callers keep working) measures the core's
    audio frames per second. Flycast threaded + muxretro's Speed Limiter
    off by default: ~830 ms audio queue, 108-123 % catch-up bursts.
    Migration m8e-dc-limiter turns it on in both Flycasts' core settings:
    queue ~30 ms, the user's fight at 100 % (~52 pictures/s at 1008 MHz),
    heavy attract scenes ~86 % (frame skipping 1: 100 % at ~28/s, left
    off). Threaded rendering off hangs the 2022 core.
34. **Saturn — done to T2:** our YabaSanshiro patches (vblank page
    flips: the ~30/s refused async flips; the SCSP realtime wait's broken
    deadline; MUOS_YABA_FPSLOG; a crash stack handler) and the menu crash
    root cause (nanogui's older nanovg ABI; build copies src/nanovg):
    Select opens the menu 4 of 4, Fn+Start quits without the SIGSEGV.
    Sonic R race 20-25 of 60 emulated fps (the sound thread is the limit;
    C68K no better): the game is too heavy for the RK3326 (T3 note).
35. **Core lists — done to T2:** `coredb-governors.py` marks libretro
    entries extra by installed cores (151 hidden, YabaSanshiro and melonDS
    shown).
36. **NDS touch on R3, Fn+Start fade — done to T2:** build-drastic.sh and
    the shipped drastic.cfg (touch 1036, fake microphone 1035 = L3), a
    one-time migration of the user's config (`.muos-r3touch`; their R3
    touch kept, the microphone moved off R3); muos-standalone-quit fades
    the backlight to black in ~0.35 s over the game picture before the
    signal, keeps it dark until the emulator is gone, fades back in ~0.3 s.
37. **Image m8e** (raw `2f0293a2…`, p2 `e43458ce…`): trial-root T2
    (`build/m8e/t2-m8e.sh`, logs `build/logs/m8e/trial-m8e/`): migrations
    (both Flycast limiters, DraStic R3/L3), coredb (Yabadabadoo hidden,
    YabaSanshiro shown), sweep, NES 59.97, sdcard, SFTP jail, Wi-Fi
    toggle, DC 98.8 % speed, NDS quit ~1 s with the state written, Saturn
    race + Select menu + quit without SIGSEGV, quit fade, PSP 11.6
    presented (thermal), wake: all pass; written to p2 2026-11-21 ~03:50
    (unattended, pre-authorized). m8 retired. Not done tonight: ScummVM
    (no game data to test; a full scummvm build), CJK fonts, overclock.
    **M8e T3 (user, 2026-11-21): 2–9 ok** (Saturn picture, menu, save
    and load state also across a restart, quit, core lists, NDS R3/L3,
    fade, regression). 1 DC: no longer accelerated, but the fight felt
    like heavy frame skipping at 60 fps shown; the user turned on the
    core option Synchronous Rendering and off Anisotropic Filtering:
    smooth at 60, with random returns of the skipping feel (thermal?).
    6: two DraStic entries for NDS: keep only the advanced one. m8e
    promoted to recovery (better than m8c everywhere); m8b retired.
38. **Thermal research (2026-11-21):** dArkOSen ref updated to 28f5427;
    its DTB thermal zones, CPU voltages, caps and game governors equal the
    port's (hardware-findings). `t2-thermal.sh` (per-second temperature,
    clocks, cooling states, battery mA joined with the core's real speed):
    DC baseline 79.3 °C, 94.7 %, 159 s below 95 %; throttling to 1008 MHz
    is the "frame-skip feel" (88 % there). Cap 1200: 77.4 °C, 96.5 %.
39. **Undervolt (T6, the user asked to include it):** `make-dtb-uv.sh`
    trial DTBs. CPU+GPU −50: 75.9 °C, 97.0 %, 102 s; −75: 74.8 °C but Mali
    GPU faults in PSP (also at GPU −50). CPU −50 / GPU −25
    (`84611ef0394d`): PSP 5 min and DC 8 min clean; trial-boot T2 (NES,
    DC, PSP, `build/logs/m8f/trial-uv`), **promoted as the main DTB**
    (previous = the stock DTB). Charger: +5 °C and throttling to 408 MHz;
    a test kernel patch for the RK817 charge/input limits (0011) wrote the
    fields but changed nothing measurable: dropped, kernel back to
    be499e33.
40. **DC defaults (M8e T3 1):** migration m8f-dc-sync: Synchronous
    Rendering on, Anisotropic Filtering off (the 2022 core's LOW_END
    default drops a frame whenever the GPU is late).
41. **NDS (M8e T3 6):** upstream's "Drastic - Standalone" coredb row
    dropped; one "DraStic (Advanced)".
42. **Flycast standalone (T9):** dArkOSen's binary is damaged in their
    repo (eol=lf), so `build-flycast-sa.sh` builds v2.7 as dArkOS does
    (system SDL2), `muos-flycast` (dArkOSen's emu.cfg + auto save/load
    state), coredb "Flycast - Standalone (dArkOSen)". T2: runs, quits in
    ~4 s, state saved; ~15 presented fps, CPU-bound (Flycast 2022: ~51).
43. **ScummVM (item 5):** v2026.4.0 (dArkOSen's version; their binary
    needs Debian libs), `build-scummvm.sh` builds the standalone and the
    libretro core from one tree with the 34 "lite" engines, FLAC/Vorbis,
    MT-32. The core deadlocked under muxretro (libco context created on
    the main thread, retro_run on muxretro's worker): built with
    USE_LIBCO=0 (pthreads). Content as upstream: NAME.scummvm next to the
    game folder (S91 creates it; the standalone detects and writes the
    id). T2 (Monkey Island CD): core 100 % speed, 14.5 ms/frame, 50
    frames/s (the core's own thread pacing); standalone ~24 % CPU, quits
    in ~1 s. `muos-suspend` now also stops YabaSanshiro (missing since
    M8), ScummVM and Flycast.
44. **Image m8f** (raw `fe44baad…`, p2 `15b51793…`): trial-root T2
    (`build/m8f/t2-m8f.sh`, logs `build/logs/m8f/trial-m8f/`): sweep, NES
    59.97, sdcard, SFTP jail, ScummVM core + standalone, Flycast
    standalone, DC 2022 97.8 %, NDS, Saturn, PSP, wake: all pass; p2
    written 2026-11-21 ~15:30.
    **M8f T3 (user, 2026-11-21): 2, 6, 7, 8 ok**; 3 PSP as before the
    undervolt (no faults); 1 DC: the short "frame-skip" spells remain
    (more often, shorter); 4 two Monkey Island entries, the first fails;
    no way to type a save name; 5 only one ScummVM entry in the core
    list. No visible change from the undervolt (expected: DC 94.7 → 97 %).
    Decisions: 28 agreed (opt-in toggle), 30 keep Flycast standalone.
45. **ScummVM (M8f T3 4, 5) — done to T2:** the core launcher's copy of
    NAME.scummvm into the folder made the folder a second explorer entry
    (muxshare `folder_has_launch_file`: NAME/NAME.scummvm), which handed
    the inner file to muos-scummvm (no NAME/NAME folder: exit 1). Layout
    now upstream's self-contained one: NAME/NAME.scummvm, the folder is
    the one entry (S91 moves the outer file in; hidden .NAME/_NAME keep
    the outer one); both launchers take it. Upstream's coredb gives the
    libretro and external ScummVM the same key "scummvm" and muxassign
    lists one row per key: the external is "scummvm-sa" / "ScummVM -
    Standalone" (`coredb-governors.py`), the system's runtime preference
    dropped (fresh folders get the core), migration m8g-scummvm-sa moves
    old assignments. Virtual keyboard: the standalone built with
    `--enable-vkeybd` + vkeybd_default/small packs, the core finds them
    (and the engine data) through BIOS/scummvm/extra → the standalone's
    data directory (S91); Select opens it in both.
46. **CJK (decision 17):** Chinese (Simplified/Traditional), Japanese and
    Korean ship with upstream's fonts (share/font/internal/<Language>,
    ~33 MB); their language files were also in firmware-inputs.json
    "remove" (the M7 exclusion), dropped from it.
47. **Overclock (item 18) — measured, dropped:** 1512 MHz on battery is
    heat-bound for DC (95.6 % vs 97.0 % at 1296) and PSP (12.3 vs 12.6
    fps); Flycast DSP off: no gain (hardware-findings "M8 thermal block").
48. **Image m8g** (raw `81613024…`, p2 `4ca8c058…`): trial-root T2 of the
    same build before the CJK language fix (p2 `ff031e2f…`,
    `build/m8g/t2-m8g.sh`, logs `build/logs/m8g/trial-m8g/`): sweep 44 ok,
    NES 59.96, sdcard, SFTP jail, ScummVM core 100 % (vkeybd pack
    loaded) + standalone from NAME/NAME.scummvm (VirtualKeyboard), the
    S91 move and migration, Flycast standalone, DC 2022 98.1 %, NDS,
    Saturn (race, menu, quit), PSP 12.5, wake: all pass. m8c retired.
    The reboot back to main after the batch (2026-11-22 01:12) left the
    device off the network (Wi-Fi; the user reconnected it). The final
    p2's short trial T2: CJK menus render (`build/m8g/t2-cjk.sh`), NES
    59.96. `write-p2` refused by the auto-mode classifier (user leaving):
    the trial root re-armed from it (`/media/etc/muos-root-trial`) and the
    device powered off, so the T3 runs on m8g as a trial root.


M1–M7 (2026-11-10 to 2026-11-20): [archive/milestones-m1-m7.md](archive/milestones-m1-m7.md).
