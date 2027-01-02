# Hardware findings — R35S, Panel 0

These are durable technical facts consolidated from the Phase 1–4 reports.
Sources are given as `(file)` and refer to [archive/phase4/](archive/phase4/).
Current state and progress are in [STATUS.md](STATUS.md).

Where two documents disagree, the entry is marked **⚠ Conflict** and left
unresolved.

Everything below was measured on **one unit**, so it does not prove anything
about other R35S/R36S panels or revisions.

## Support summary (2026-12-25)

Replaces the old compatibility matrix (its Phase 4 version is in
[archive/phase4/compatibility-matrix.md](archive/phase4/compatibility-matrix.md)).
T3 = confirmed by the user on the device; T2 = over SSH only.
The open problems behind each "partial" are in STATUS.

| Layer | State | Summary | Section |
|---|---|---|---|
| CPU / ABI | T3 | A35, glibc 2.41, 1296 MHz by default; stock OPPs to 1512 MHz as an opt-in (M7, T2) | Power and battery |
| Boot chain | T3 | Own U-Boot (destructive paths removed), rkbin payloads, boot records main/previous, trial kernel | Boot chain |
| Kernel / DTB | T3 | 5.10 (DavOS-5.10 + `port/patches/kernel-5.10`) by default since v1.3.0, `4.4.189-muos-r35s-p4` + patches 0001–0015 as the option; own Panel 0 DTB for both; the other models from dArkOSen's DTBs + port deltas | Boot chain |
| Root FS / init | T3 | ext4 p2 (ro at runtime), BusyBox init with rcS/rcK, trial root, p3 auto-grow | Storage |
| Display | T3 | 640×480 @ 60.0046 Hz, brightness, blank | Display |
| GPU | T3 | Mali-G31, libmali g29p1 (GLES, Vulkan 1.3) on 5.10, the r13p0 blob (GLES) on 4.4; SDL2 KMSDRM | Graphics (GPU) |
| Controls | T3 | All buttons, sticks, volume keys, Power key (sleep, long press) | Input |
| Audio | T3 partial | Speaker, headphone switching (jack contact faulty); underrun bursts | Audio |
| Battery / charging | T3 | RK817 gauge % (port patches on both kernels: end of charge, learned capacity), low-battery poweroff, charging screen | Power and battery |
| Sleep / poweroff | T3 | mem sleep and wake (~9 s to Wi-Fi), shutdown timer, hard power-cut recovery | Power and battery |
| Wi-Fi (RTL8821CU dongle; TP-Link RTL8822BU 2357:0115 and RTL8812AU 2357:0101 user-tested, table in "Network and USB"; the built-in RTL8188EUS, RTL8188FTV and RTL8723DU by users; others experimental since M10) | T3 partial | Profiles, scan, sleep/wake, replug; warm-reboot H2C 1 in 7, dwc2 missed events (watchdog), firmware error loop with no traffic (once, M5) | Network and USB |
| SSH / SFTP | T3 partial | Developer SSH/SFTP; menu SFTP jailed on 2022 (FileZilla saved site open) | Network and USB |
| RTC / clock | T3 | RK817 RTC in UTC, time zone, NTP | Power and battery |
| LEDs / rumble | T3 | Centre LED via `muos-led` (M22): R35S GPIO 77 one bicolour line (high red, low blue: no off, no both; the Power rows offer blue/red only there, `/run/muos/led.lines`); clones red GPIO 17 + blue GPIO 0 (needs kernel 0015); Configuration → Power rows; the red charge LED is hardware; no rumble motor | Power and battery |
| Colour temperature | T3 | VOP gamma LUT (256 entries, `drmModeCrtcSetGamma`, as dArkOSen's night filter): `muos-colour`, −10…10 (M22) | Display |
| Bluetooth | T3 | Through the RTL8821CU dongle (btusb/btrtl, bluez, M20); headsets, controllers | Network and USB |
| Slot 2 (`ff380000.dwmmc`) | T3 | exFAT/FAT32/ext4 at /mnt/sdcard, hotplug; the clones' card detect needs a pull-up (`muos-sd2-detect`, M22) | Storage |
| Emulation | T3 | Libretro cores at full speed with saves/states; standalone PSP, PS1, NDS, N64, DC, Saturn (the heavy ones heat-limited) | Emulation stack facts |
| Other panels / clones | T3 one clone | The clone "R36S-V12 2023-08-18 Variant 1 Panel 3 A" T3 (M22); 22 other dArkOSen board models and 12 clones experimental (model selector) | Device identity |

## Device identity

- **SoC and model:**
  - Genuine RK3326 (Cortex-A35, AArch64).
  - DT model `R36S-V12 2023-08-18 Panel 0`, compatible
    `rockchip,rk3326-odroidgo3-linux`.
  - (phase1-muinput.md, compatibility-matrix.md)
- **Stock bench system:**
  - dArkOSen Debian 13.7 (trixie), glibc 2.41.
  - Kernel `4.4.189 #1 SMP`, Image SHA256 `31bdb671…b0577`.
  - Boot cmdline includes `max_cpufreq=1512 boot_cpufreq=1296`.
  - (phase1-muinput.md)
- **Memory:**
  - MemTotal is about 916.9 MB: 916920 kB on the diagnostic kernel and
    916904 kB on the monitor.
  - RAM banks are 0x00200000–0x08400000 and 0x0a200000–0x40000000.
  - (phase4-linux-diagnostic.md, phase4-memory-monitor.md)
  - U-Boot takes the size from PMU os_reg2/3 (0xff010208, 0xff01020c), written by
    the DDR blob. The R35S: 0x000062B1, DDR3, 1024 MB. An R36S-V20 2025-12-05
    2604 (issue #17): 0x4000C2B0, LPDDR3 with the "3/4 of the rows" flag (bit
    30) = 768 MB, MemTotal 703 MB. **Most likely the real size
    (2026-12-29):** the DDR blob probes the rows, and rkbin's v2.12 (2025) finds
    the same on that board as our v1.10 (2018): 0x4000C280, 480 MB tested without
    errors. The chip is marked XINYUWEI XY6C256M32 (1 GB by its name) and
    ArkOS 2.0 (K36) shows 975 MB there, but that number is known from other clones
    with less: an XF40H shows 975 MB on its stock firmware and 730 MB on AURKNIX
    (arkos4clone #459; also #453, #33: "fake 1 GB"). arkos4clone ships the same v2.12.
    v2.12 works on the R35S too (T2 on both kernels); its change notes: v2.10
    fixes LPDDR3 boards that sometimes don't start, v2.11 DDR4 boards that
    sometimes lose memory. Worth a try only for a board that doesn't start.

- **Two clones share the DTB name `rf3536k3ka.dtb` but not the panel (issues #8, #24;
  M26):** both have the wiring of "R36S-V12 2023-08-18 Variant 2 Panel 1 A" (stick mux
  G2_B4/B7/C0, speaker G3_A7, panel reset G3_B7 and enable G0_B5). #24 (sha `a23769dd…`)
  sends the 420-byte init sequence of dArkOSen's Y3506 V05 20251215 2601 and runs at 40 MHz,
  762x518 = 101 Hz; dArkOSen's `.hfront.bak` of that model stretches the front porch to 60 Hz.
  #8 (sha `8e28af71…`) sends only sleep-out and display-on, 30 MHz, 732x512 = 80 Hz. The name of
  the DTB is no model: compare `panel-init-sequence`. The model for #24 (`models.txt`
  "@panel") was never on a real console.
- **Other R36S models (M10, dArkOSen `boot/dtb` at 28f5427,
  `dtb-survey.sh`):** 53 model folders (`boot.ini` names the DTB; 2602
  names one the folder lacks). 640x480: 23 on the port's board type
  (`rg351mp-uboot.dtb`) with the port's input names ("GO-Super Gamepad",
  "odroidgo3-keys") and key codes; 13 clones on the rg351v board without
  a gpio-keys node; R50S with `rg351-keys`; 7 Y3506 "soysauce" on the
  rg351p board. 6 at 1024x768, 2 at 720x720/720x1280. Against the port
  DTB, dArkOSen's Panel 0 differs only in the mmc aliases, the panel
  timing (29 MHz rk351, the glitching one), battery (3140 vs 2500 mAh),
  CPU max-volt and a GPU 600 MHz OPP; Panel 4 and the V21/V22 models add
  their panel init sequence, backlight PWM period and battery table, and
  Panel 4 limits slot 2 to 3.3 V (`no-1-8-v`, no UHS modes).
  Panel 4 timing variants (2026-11-27): dArkOSen's Panel 4 ran the
  native 60Hz mode at vfp 16 (vtotal 512, ~77 Hz at 29 MHz) until its
  final update (2026-11-14, our pin: vfp 165, 59.94 Hz, plus CPU
  max-volt 1.35 V, a 3380 mAh table, slot 2 at 3.3 V); a user's working
  08-31 dArkOSen and arkos4clone's "origin panel4 type1" keep vfp 16,
  same init sequence and inputs. arkos4clone
  also has an "origin panel4 type2" (58 MHz, another init sequence);
  its selector says the two types mainly differ in whether Wi-Fi works.
  No public tool builds such a DTB: arkos4clone's web DTB tool only
  switches native-mode between existing timing nodes (plus joypad
  inverts/remaps, battery capacity, Wi-Fi slot).
  A Panel 4 DTB on the bench's Panel 0 (2026-11-27 trial) garbles the
  picture; after a warm reboot to Panel 0 the picture came back with a
  white haze around it (the panel keeps part of the foreign init state
  through a warm reboot). A cold boot (1 min off) did not clear it,
  though the mode (50 MHz, 1618x515), backlight (75/160, 40 us) and
  config were back to normal: residual charge in the liquid crystal
  (image retention), expected to fade with time. Bench rule: no
  foreign-panel DTB trial on the bench without the user's consent; after
  one, power off fully. A model DTB boots the bench (Panel 4 test DTB with the
  port battery node, 2026-11-26): same input names, root mmcblk0p2,
  Wi-Fi; the screen is not checked (another panel's init sequence).

## Display

- **Colour temperature / gamma (2026-12-01, audit against dArkOSen):** the
  RK3326 VOP has a 256-entry gamma LUT (`dsp_lut_en`, DSP_CTRL2 bit 5;
  LUT RAM at the VOP's second reg range, `0xff460a00`, readable only while
  the LUT is off). The legacy `DRM_IOCTL_MODE_SETGAMMA` works as root
  while the frontend holds the display (dArkOSen's `gamma` tool and night
  filter use it on the same kernel family); the driver rewrites the LUT
  and re-enables it on the next frame and restores it on CRTC enable
  (`vop->lut_active`). Debugfs `dri/0/ff460000.vop/gamma_lut` shows the
  driver's copy without touching the display. T2 on the clone (m22f
  files): the hardware LUT held a warm value through menu sleeps, NES
  (muxretro) sleeps, and PSP/NDS/N64 standalone runs with an in-game sleep
  and the quit. A raw LUT read during play must pause the game process
  (its page flips re-enable the LUT mid-read and the read returns junk).
  The port listed colour temperature as "no hardware": wrong. `muos-colour`
  (port/utils) maps −10…+10 to gains (+10 ≈ 3400 K, −10 ≈ 10000 K) for
  upstream's Colour Temperature screen (frontend patch 0017: −10…10
  instead of upstream's −255…255, round 10: too many steps) and
  S08sunrise; a
  value equal to the last applied one is skipped (no one-frame flash on
  S08sunrise's per-minute rewrite). S08sunrise rewrites the file from
  `settings/colour/sunrise_temp`/`sunset_temp` every minute, so a test
  must set those, not only the file (the "back to identity after a sleep"
  of the first test was this).

- **Panel:**
  - Panel `elida,kd35t133`: DSI with 4 lanes, RGB888, 640×480, mode flags
    0xa03.
  - The 370-byte init sequence (SHA256 `972f6148…1a91`) is shared by the
    U-Boot and Linux DTBs.
  - (compatibility-matrix.md, phase4-uboot-panel.md)
- **Linux DRM mode (measured):**
  - CRTC 60, 640×480, pixel clock 29000 kHz, htotal 732, vtotal 661,
    59.935683 Hz.
  - That clock and totals imply h 46/2/44 and v 165/2/14.
  - The mode is identical before and after each test, because SDL restores
    the CRTC.
  - Connector DSI-1, `/dev/dri/card0`.
  - (phase4-native-graphics.md, phase2-display-input.md)
- **U-Boot DTB timing:**
  - 50 MHz, h 450/70/450, v 17/5/13, prepare/reset 20/150 ms, PWM period
    62745 ns, default index 51.
  - **Do not unify it with the Linux DTB timing.**
  - The node named "60Hz" is not a refresh-rate measurement.
  - (phase4-uboot-panel.md)
- **Panel timing, resolved (M1, measured):** the two figures describe
  different DTBs.
  - Port DTB (`rk3326-muos-r35s-panel0.dts`, from the rk351
    `rk3326-r35s-linux.dts`): single node "60Hz", 29 MHz, h 46/2/44,
    v 165/2/14, htotal 732 / vtotal 661 = 59.9357 Hz. Measured on the device:
    live DT, DRM CRTC 60 (`muos-drm-mode-probe`: 29000 kHz, 732×661,
    59.935683 Hz), and muxretro reports the display locked at 59.94 Hz.
  - Stock dArkOSen Linux DTB (`rk3326-r36s-linux.dtb`, `5634eb3e…`):
    native-mode "60Hz" is 50 MHz, h 450/46/450, v 17/5/13 (1586×515,
    ≈61.2 Hz), plus unused "50Hz" (25.5 MHz) and "75Hz" (30.6 MHz) nodes.
- **Bottom-rows glitch → M3d timing (2026-11-12):** with the rk351 timing
  (v 165/2/14) the bottom rows intermittently showed the top rows; once
  started it persisted in game and menu and across a warm reboot (panel
  power stays on). The DRM plane/CRTC state was correct (win1 640×480 at
  0,0, XR24), so it is panel-side: the ST7703 init (`b3 10 10 28 28 03 ff`,
  SETRGBIF) is set up for short porches, as on stock and ROCKNIX (both
  50 MHz, v 17/5/13). M3d DTB `d2cef0b6…`: 50 MHz, h 466/46/466,
  v 17/5/13, htotal 1618 × vtotal 515 = **60.0046 Hz** (`device/config/screen/refresh` 60.004560, moved from the pinned inputs to the overlay) (stock h 450/46/450
  is 61.2 Hz, ROCKNIX 450/70/450 60.3 Hz). Measured: real_clk 50000,
  DSI link 330 × 4 Mbps; the glitch was gone in the menu right after the
  trial boot (user-checked). The trigger was never identified, so the
  long-run check stays a T3 item.
    compatibility-matrix.md quoted this one.
  - The U-Boot DTB is 50 MHz h 450/70/450 (see above). Keep all three
    separate.
- **Framebuffer:**
  - `/dev/fb0` is 640×480, 32 bpp XRGB, stride 2560, with an empty `fix.id`.
  - **mmap returns EINVAL**, so muOS musplash needed a pread/pwrite fallback
    (patch0001).
  - musplash/mmap also triggered `Bad page map` / `Bad rss-counter` on the
    stock kernel, so that path stays excluded.
  - muxretro leaves its last frame on the framebuffer after exit.
  - M4a: once the UI has stopped, a raw 640×480 BGRX write to `/dev/fb0`
    (plain `write`, no mmap) lands byte for byte (`muos-splash`); fbcon
    is on `tty0` (`console=tty0`), so the cursor is hidden first.
  - (phase2-display-input.md, phase3-storage-stop.md,
    phase4-launcher-retro-cycle.md)
- **Backlight:**
  - `/sys/class/backlight/backlight` is pwm-backlight with period 40000 and
    levels 0–160; the default is 80.
  - The muOS default is 255, so values must be mapped. The UI's integer
    percentage turns 80/160 into "50", and it moves several points per
    step of 5.
  - The prefs store keeps brightness as 40..160 in panel units.
  - **fb0 unblank over the UI blinks (M7):** `echo 0 >
    /sys/class/graphics/fb0/blank` while the frontend owns the display
    makes the kernel restore the fbdev mode (DRM log: FB:69 on the
    primary plane, the other planes off) for one frame, then the UI's
    next flip returns. muOS `bright.sh N` forces that unblank on every
    call (the frontend at each screen start, tweak.sh after a theme
    save): the "blink after the fade-in". The post-build skips the forced
    unblank on rk-r35s-p0 (a real 0 → N still unblanks).
  - (compatibility-matrix.md, phase4-network-controls.md,
    phase4-preferences-preparation.md)

## Graphics (GPU)

- **Kernel driver:** Mali-G31 with the kernel kbase `bifrost_for_linux`,
  ioctl UK **11.7**. Device nodes are `/dev/mali0`, `/dev/dri/card0` and
  `renderD128`. (phase4-graphics.md, phase4-bsp-foundation.md)
- **Working userspace blob:**
  - The **Hardkernel r13p0** ZIP (`ef1a18fa…`) contains an AArch64 member
    `2a067ea3…` (40,867,064 B), with SONAME set to `libmali.so.1`.
  - It reports EGL 1.4 and "OpenGL ES 3.2 v1.r13p0-01rel0".
  - (phase4-r13-runtime.md, phase4-private-foundation.md)
- **Rejected blob:**
  - Buildroot's rockchip-mali `libmali-bifrost-g31-rxp0-gbm.so`
    (38,901,128 B) fails with "user 10.6, kernel 11.7".
  - Earlier notes blamed a "UK 10.6" kernel; that was later corrected (it
    came from an unused legacy header).
  - The dArkOSen library with the *same file name* works on the stock bench,
    so the two are different binaries.
  - The ROCKNIX rxp0 blob is untested.
  - (phase4-graphics.md, phase2-display-input.md)
- **Panfrost on DavOS-5.10 (M24 round 1, 2026-12-17):** the tree's
  `drm/panfrost` drives the G31 (id 0x7093, one shader core) with the
  DTB's GPU node changed to `rockchip,px30-mali`, `arm,mali-bifrost` and
  interrupt names `gpu mmu job`. It probes before rockchip-drm, so the
  GPU is `card0`/`renderD128` and the display `card1` (tools that open
  card0 for KMS must scan). Its devfreq cooling device has no power
  model: in soc-thermal's power_allocator map it oopses
  (`devfreq_cooling_power2state` NULL) at the first passive trip and
  panics; the map is removed. Programs built against the sysroot link
  `libmali.so.1` (the soname of libmali's EGL/GLES/GBM), so a Mesa swap
  needs a shim of that name. Mesa 24.0.9: GLES 3.1, glmark2 451 vs
  libmali 471, vertex-heavy scenes −55–70 %, PSP GLES −18 %; PanVK 24.0
  exposes no VK_KHR_display (Wayland only). Kernel has no overlayfs.
- **GLES context for libretro cores (M7):** muxretro's hw_render gives
  a GLES2 core a 2.0 context, but the blob still lists
  `GL_EXT_buffer_storage`: GLideN64 (mupen64plus-next) then picks its
  BufferedDrawer and `glMapBufferRange` returns NULL → SIGSEGV at the
  first fill-rect (core dump + `build-cores.sh CORE_DEBUG=1`). Built for
  GLES3 (`GLES3=1 FORCE_GLES3=1`) it runs: Mario Kart 64 59.9 fps,
  Donkey Kong 64 ~60 fps with ~100 missed frames in 3 min, SoC 80–83 °C
  with short throttling to 1008 MHz.
- **Sharing Vulkan images with GL (libmali g29p1, 5.10, 2026-12-26; muxretro
  patch 0008):** `vkGetMemoryFdKHR` returns success with fd -1, so an image
  can't be exported. Works: allocate from `/dev/dma_heap/system-uncached`,
  import the dma-buf in Vulkan (DRM format modifier) and in EGL (EGLImage).
  All 13 modifiers of RGBA8888 plus linear give the right pixels; sync fds
  are accepted. With both APIs on the GPU the page flip's small GL job waited
  behind the core's next frame (`present_flip` 14 ms): a Vulkan queue with
  `VK_KHR_global_priority` LOW brings it to 2.4 ms. Vulkan memory must not be
  touched by a second device: the core owns its device, GL only samples.
- **SDL KMSDRM async flips (M7):** with swap interval 0 SDL asks for
  `DRM_MODE_PAGE_FLIP_ASYNC`; this 4.4 kernel refuses every such flip
  (`DRM_IOCTL_MODE_PAGE_FLIP` ret -22, `drm.debug=0x06`) and nothing is
  shown. Standalone programs must enable vsync (Mupen64Plus:
  `Video-General[VerticalSync]=True`).
- **SDL:**
  - SDL2 2.30.12 runs KMSDRM with the opengles2 renderer at 640×480:
    59.63 fps average, frame median 16.687 ms, p95 16.904 ms.
  - With the GBM provider it needed 3 local patches.
  - (phase4-native-graphics.md, phase4-graphics.md)
- **The present blocks for the GPU's frame (2026-12-02, public v1.2.0,
  muxretro perf capture):** `SDL_RenderPresent` returns only after about
  7.5 ms (≈ the Mali's busy time per frame, its load ~44 % at 520 MHz)
  whatever the time to vblank, so on one thread core + draw + flip run in
  series. Pokemon R.O.W.E. on gpSP with Dot Matrix - Advanced, colour
  correction and frame mixing: core 5–13 ms, colour pass 2.4 ms, flip
  8.4 ms → 58.3 fps, 8 % of frames over 18.5 ms, 104 audio underruns in
  ~70 s. With the core on muxretro's run thread (as
  pcsx_rearmed; since patch 0007 adaptive, decision 74): 60.0 fps, 1.4 %, 6; with the DDR floor at 786 MHz too
  (dmc_ondemand sat at 528 MHz; colour pass 3.4 → 2.6 ms): 0 underruns.
  Without a shader the single thread kept 60 fps (p95 17.8 ms).
  Earlier captures (one thread, no shader, 60 fps, < 0.15 % missed):
  core ms mean–p99 GB 2.5–3.2, GG/SMS 2.6–5.7, 2600 4.7–7.1, Lynx
  4.1–7.0, GBA 4.0–5.5, PCE 6.3–8.3, MD 5.9–9.3, NES 6–9.9, 7800 7.2–9.6,
  32X 9.3–10.1, SNES 9.4–10.6; PSX 8–31 (missed 4–16 % before patch
  0003); NDS (melonDS) 40–62. The run thread pays off where the core
  nears ~9 ms or varies (SNES chips, 32X/Sega CD, arcade, PSX, a colour
  shader on top); hw-render cores (N64, PSP, DC) are excluded by
  muxretro and the standalones thread themselves. No core in the build
  cache calls libco from its own code (atari800: a comment; ScummVM
  built without it). dArkOS (`retroarch/configs/retroarch.cfg.rg351mp`)
  runs RetroArch with `video_threaded = "true"` for every core,
  `video_max_swapchain_images = 3`, `audio_driver = "alsathread"`,
  `audio_latency = "128"`.
  Adaptive run (muxretro patch 0007, decision 74, T2 on the clone
  2026-12-02): an allowlisted core starts on one thread and moves to
  the run thread at once when a colour shader is live (Golden Sun with
  Dot Matrix - Advanced: in < 1 s, 59.94 fps) or after 6 frames over
  1.2 periods in a 5 s window (DKC at 1008 MHz with 8 busy loops: moved
  at 17 s); Golden Sun and DKC without a shader stayed on one thread
  (60 fps, ≤ 0.34 % missed), as DKC at 1008 MHz alone (0.22 %). The
  release build writes no muxretro log: the move shows as a third
  `muxretro` thread in /proc/PID/task.

## Input

- **Physical sources:**

  | Node | Device | Notes |
  |---|---|---|
  | event0 | `rk8xx_pwrkey` | KEY_POWER 116 |
  | event1 | RK817 headphone jack | |
  | event2 / js0 | `GO-Super Gamepad` (`odroidgo3-joypad`, 0019:484b:1100) | |
  | event3 | `odroidgo3-keys` | volume 114/115 |

  (phase1-muinput.md, phase2-display-input.md)
- **Pad codes:**
  - D-pad: BTN_DPAD 0x220–0x223.
  - Face buttons: A=0x131 EAST, B=0x130 SOUTH, X=0x133 NORTH, Y=0x134
    WEST. There is **no G350 A/B swap**.
  - L1/R1/L2/R2: 310–313.
  - TRIGGER_HAPPY1–5: Select, Start, L3, R3, **Fn = HAPPY5**.
  - Physical sticks report −1800…1800, fuzz/flat 32.
  - (phase2-display-input.md, compatibility-matrix.md)
- **Volume keys need a module:** the volume keys come from `gpio-keys`,
  built as a **module** (`CONFIG_KEYBOARD_GPIO=m`). Without `gpio_keys.ko`,
  `odroidgo3-keys` does not appear, so coldplug must load it.
  (phase4-linux-diagnostic.md, phase4-service-diagnostic.md)
- **Virtual pad (muinput backend `rk-r35s-p0`):**
  - `muOS-Keys`: bus 0x06, vendor 0x756d, product 0x3504, version 0x736f.
  - Sticks are normalised to ±32767 on ABS 0/1/3/4. The D-pad becomes
    HAT0X/HAT0Y.
  - The 4.4 headers lack `UI_DEV_SETUP`, so the legacy uinput setup is used
    (patch0004).
  - (phase4-native-input.md, phase2-display-input.md)
- **SDL mapping:**
  - GUID `06004ca66d750000043500006f730000`. It contains a CRC, so do not
    hand-build it.
  - Buttons: a:b1, b:b0, x:b2, y:b3, shoulders/triggers b4–b7, back b8,
    start b9, guide b10, L3/R3 b11/b12, vol−/+ b13/b14.
  - SDL sees 15 buttons and joydev sees 13. The BSP's `JSIOCG*MAP` returns
    a byte count, not 0.
  - (phase3-native-menu.md, phase4-full-frontend.md)
- **Hotkeys:**
  - Fn maps HAPPY5 → BTN_MODE (SDL GUIDE).
  - Fn+Start exits a game, Fn+R2 quicksaves, Fn+L2 quickloads. Fn must be
    pressed first.
  - (phase4-gb-hotkey-exit.md, phase4-gb-state.md)
- **Double volume steps:** reading both the physical and the virtual volume
  caused double steps; patch0006 fixed this. (phase4-full-frontend.md)
- **Known glitch:** L3 fired twice once in Phase 2. It was accepted as
  margin of error and should be re-investigated if it recurs.
  (phase2-display-input.md)

## Audio

- **PipeWire sink stall (M7, 2026-11-19):** now and then (3 times in ~10
  full screen sweeps, i.e. ~50 menu restarts each; never with single
  screens) PipeWire's ALSA sink stops writing while the PCM keeps
  running: `/proc/asound/card0/pcm0p/sub0/status` shows `hw_ptr` moving
  and `appl_ptr` frozen; nodes still "running", `pw-profiler` records
  nothing. Every SDL client starves until PipeWire restarts: muxretro
  plays silence ("Audio ring overran and discarded … seconds of sound"),
  the standalone Mupen64Plus blocks in audio-sdl's sync (SDL_Delay of
  ~419 ms per VI). Not tied to the volume (0 % boots fine 5/5). Likely
  the M3d no-sound report. Handled: `muos-frontend` checks the pointers
  for 0.1 s before each game and runs `S80pipewire.sh restart` if stuck.
  Root cause open (the trigger is likely a menu instance killed during
  its audio setup).
- **Java stops the whole sound (2027-01-01, v2.0.1):** Java pauses its ALSA stream after each
  sound. PipeWire's ALSA plugin (1.2.8) then takes the node out of the graph and brings it
  back; within about a dozen short sounds the graph stood still (`hw_ptr` a few hundred frames
  forth and back, `pw-record` gives 44 bytes) until the program ended. `alsa.keep-active`
  (our patch, `phase4-graphics/pipewire/0001`) keeps the node with silence; FreeJ2ME's core sets
  it through `PIPEWIRE_ALSA` for its Java only. `trigger_time` of the PCM always moves and says
  nothing: measure `hw_ptr` (44100 a second).
- **Underruns (M7, muxretro's `audio_underrun_events`):** light systems
  0 in 75 s (6 of 7 new-system games; one had 2 events, 4 ms); CTR at
  1296 MHz 20 in the first 20 s (launch and state load), then 5 in 6
  min; CTR thermally throttled at the 1512 cap (1008–1200 MHz) 433. The
  "bursts" are the game start; a steady game only underruns when the
  core runs short of CPU.
- **Codec:**
  - RK817 codec (`rockchip,rk817-codec`), card0 `rockchiprk817co`, driver
    asoc-simple-card, PCM `ff070000.i2s-rk817-hifi`, mclk-fs 256.
  - I2S MCLK is 12.288 MHz at 48 kHz.
  - (phase4-core-audio.md, phase4-native-audio.md)
- **Mixer:**
  - `Playback` is 0..237 with no dB mapping.
  - `Playback Path` options include SPK and SPK_HP (=3).
  - `Headphone Jack`.
  - G350's `digital volume` control does not exist here.
  - (phase4-core-audio.md, phase3-native-menu.md)
- **Speaker route:**
  - **SPK is inaudible on this unit and SPK_HP is audible.** SPK_HP also
    enables the HP/charge-pump stages (rk817_codec.c:558–585, 620–647). This
    is similar to ROCKNIX's HP/SPK inversion quirk.
  - The DTB has hp-volume 20 and spk-volume 3, and no hp-ctl/spk-ctl GPIO.
  - The SPK_HP cause is a hypothesis for this unit only.
  - (phase4-native-audio.md, compatibility-matrix.md)
- **Gain history:**
  - 95 (stock) → 157 (C05) → 195 (C26) → **215 (C27, current, approved)**.
    The calibration record is
    `port/device/rk-r35s-p0/speaker-calibration.json`.
  - Mixer numbers are not comparable across drivers: stock 95 gives DAC
    0x70, while the candidate driver at 157 gives DAC 0x62.
  - (phase4-image-volume-calibration.md, phase4-native-audio.md)
- **PipeWire:**
  - Sink `alsa_output.platform-rk817-sound.playback.0.0`; ACP/UCM disabled.
  - The WirePlumber rule limits output to 2 channels (FL/FR). Without it,
    enumeration asks for 64 and gets 8.
  - **`clock.force-quantum=1024`** removes the idle hiss and the "out of
    buffers" errors (the default quantum of 256 caused them).
  - `api.alsa.disable-tsched=true` (IRQ mode) gives period 1024 / buffer
    4096.
  - Do not add RT_PROCESS to SDL 2.30.12.
  - (phase4-core-audio.md, phase4-audio-buffers.md,
    phase4-irq-rate-negotiation.md)
- **udev root cause (C05):**
  - eudev rule 78 exits early for platform devices, so card0 had no
    `ID_PATH`, ACP stayed on and no sink appeared.
  - Fix: a custom rule 79 does `IMPORT{builtin}=path_id` for
    `platform/rk817-sound` cards.
  - (phase4-native-audio.md)
- **Shutdown root cause (C05):** the mulog logger held a writable FD on a
  `/opt/muos/log` file, so the read-only remount failed. Fix: SIGTERM the
  logger after its clients stop. (phase4-native-audio.md)
- **Half-rate fault after reboot (open):**
  - The PCM counter advanced at ~22050 fps for a declared 44100. This was
    seen on boots 54–57 and on the first stream of boot 60. Forcing 48 kHz
    gave 23999.7.
  - A direct `aplay` never reproduced it.
  - The driver showed I2S at 11.2896 MHz, CKR 0x00033f3f.
  - **Workaround (C36):** S95 plays 44100 frames of zeros through `aplay`
    (S32_LE, stereo, MMAP, 1024/4096) before PipeWire starts. The PCM must
    be closed before and after, with a 45 s cap. The sink is in RW mode.
  - The root cause is unknown. The planned next experiment is to reproduce
    PipeWire's sw_params with libasound, one variable at a time.
  - (phase4-calibrated-boot-audio-clock.md, phase4-rw-audio-startup.md,
    phase4-irq-rate-negotiation.md)
- **Formats seen:**

  | Path | Format | Rate | Period / buffer |
  |---|---|---|---|
  | PipeWire | S32_LE stereo | — | 512 / 2048 |
  | SDL frontend | F32LE | 44100 | 2048 samples |
  | GB core | 32768 Hz | 48000 at ALSA | 1024 / 4096 |
  | Stock dArkOSen | S16_LE | 44.1 kHz | — |

  The GB core's rate is converted by PipeWire.
  (phase4-native-frontend-audio.md, phase4-gb-content.md)
- **Volume curves and policy:**
  - wpctl volume is cubic: 0.55 → 0.166375, about −15.6 dB.
  - The muOS policy `settings/advanced/volume=2` forces 35%. Policy 3 gives
    100.
  - (phase4-core-audio.md, phase4-native-frontend-audio.md)
- **muOS help sounds:**
  - `info_open.wav` / `info_close.wav` are bass-heavy and inaudible on the
    speaker.
  - `navigate.wav` was boosted +8.80 dB to peak 30000 (SHA `adac7879…`)
    and info_open/info_close high-passed until M19, when the user asked
    for MustardOS's own sounds again (the image's originals; `muos-seed-share`
    puts them back in p3 MUOS/theme where the old boost is unchanged).
  - (phase3-audio-resume.md, phase4-native-frontend-audio.md)

## Boot chain

- **Trust image = rkbin (M4d, 2026-11-16):** the BL31 in the U-Boot tree
  (`rk3326_bl31_v1.14.elf`, 800 KB) and rkbin efff42ab's (210 KB) have
  identical LOAD segments (0x10000, 78704 B; 0xff0e0000, 12288 B; same
  `v1.3(debug):1b8f3f9` build); the extra bytes are debug sections.
  trust_merger output with either is the same `3531668a…` = sector 24576
  of the card and of every image (`rkbin-trust.sh`).
- **Stock raw layout** (from dArkOSen `flash_uboot.sh`; read it only, **never
  run it**):

  | Component | Sector | Offset |
  |---|---|---|
  | idbloader | 64 | — |
  | uboot.img | 16384 | 8 MiB |
  | trust.img | 24576 | 12 MiB |

  - trust.img matches the reference (`3531668a…`).
  - The installed idbloader and U-Boot differ from the reference even
    though the banners match: `DDR Version 1.10 20181114`,
    `U-Boot 2017.09-g5606e804ff-dirty`.
  - No valid saved environment was found.
  - (phase4-boot-chain.md)
- **Own U-Boot:**
  - Source `christianhaitian/RG351MP-u-boot` @`5606e804` (GPLv2).
  - Payloads: DDR 333 MHz v1.10, miniloader v1.12, BL31 v1.14, BL32 v1.10.
  - The stock odroidgoa config has **destructive automatic paths**:
    `spi_recovery.img` → `rksfc write` + `mmc erase 0x1 0x7FFF`, `saveenv`,
    and RG351-only `hwrev` ADC DTB selection. The port removes them
    (ENV_IS_NOWHERE, PANIC_HANG, no CMD_GO/rbrom; patch0007). **Never use
    `saveenv`.**
  - (phase4-boot-chain.md, phase4-uboot-sd.md, phase4-uboot-panel.md)
- **Linux mmc numbering (M8):** the 4.4 BSP numbers hosts and mmcblk in
  probe/detection order (no DT alias support), so a card in slot 2 that
  initialises first would be mmcblk0. Kernel patch 0009 + DTS aliases
  (mmc0 = sdmmc ff370000 = slot 1, mmc1 = sdio ff380000 = slot 2) make
  slot 1 always mmc0/mmcblk0; the root is `/dev/mmcblk0p2` since M8 (an
  image copy in slot 2 shares the PARTUUID).
- **Device numbering:** U-Boot sees the SD card as `mmc 1`; Linux sees it as
  `mmcblk0`. These are separate enumerations, so do not swap them.
  (phase4-uboot-sd.md)
- **Memory map:**
  - U-Boot entry 0x200000; control FDT reserved at [0x01e00000, 0x01e40000).
  - Linux DTB at 0x01f00000; Image at 0x02000000, effective entry
    0x02080000, end 0x02ec0000. Initramfs area at 0x0a200000.
  - U-Boot relocates to 0x3dd08000; video 0x3de00000–0x3fff0000; RAM top
    0x40000000.
  - (phase4-linux-diagnostic.md, phase4-memory-monitor.md)
- **Port kernel:**
  - `christianhaitian/linux` rg351 @`d8402159`, `rg351p_tweaked_defconfig`,
    Linaro GCC 6.3.1.
  - Release `4.4.189-muos-r35s-p4`, 555 modules.
  - DTB `rk3326-muos-r35s-panel0.dtb`, based on `rk3326-r35s-linux.dts`
    (GPL-2.0+ OR MIT). OPPs capped at CPU 1296 MHz / 1.35 V and GPU 520 MHz.
  - The stock config, recovered from the hidden `/boot`, differs from the
    public defconfig only in 2 Wi-Fi symbols.
  - (phase4-bsp-foundation.md, phase4-modules-firmware.md)
- **U-Boot boot records (M3b; replaced the M2 compiled-in asset pins):**
  the port U-Boot (`uboot-boot/boot.c`, command `muos_boot`) reads three
  512-byte records in the unused MBR gap: sector 32 main, 33 previous, 34
  trial (`bootrec/bootrec.h`; CRC32, file names, sizes, SHA256). An armed
  trial is rewritten to "consumed" on the card *before* it is tried, so a
  bad trial kernel costs one power cycle; then main, then previous. Each
  file is size- and SHA256-checked; a failure falls through to the next
  record. U-Boot appends `muos_slot=<slot>` (trial also `panic=10`). Kernel
  window: 0x02000000 + 32 MiB (fallback 0xec0000, which the M2 kernel
  filled exactly; the M3b kernel ends at 0xed0000). Kernel/DTB updates no
  longer touch the bootloader: `muos-boot-slot install-trial`, reboot,
  `promote`. Never overwrite a p1 file a record points to (new files go
  under content names, `Image-<sha12>`, `panel0-<sha12>.dtb`).
- **TRNG (M3b):** `rockchip,cryptov2-rng` at 0xff0b0000 is already "okay"
  in the port DTB; `CONFIG_HW_RANDOM_ROCKCHIP=y` drives it. The 4.4 hwrng
  core keeps the *first* registered RNG as current, and `tpm-rng` (no TPM
  on this board; reads fail with EIO) registered first, so
  `HW_RANDOM_TPM` is off. Result: the RNG is ready at 2.6 s instead of
  7–11 s.
- **Boot command and root check:**
  - Kernel cmdline (M8): `console=ttyFIQ0,115200n8 root=/dev/mmcblk0p2
    rootfstype=ext4 rootwait ro init=/sbin/muos-ext4-diag quiet
    loglevel=3 ...` (until M7: PARTUUID, `console=tty0 loglevel=7`), no
    initramfs, `booti 0x02000000 - 0x01f00000`. U-Boot autoboot delay 0
    (stock odroidgoa value; it was 3 s). The kernel DT's `drm-logo`
    reserved node is empty: U-Boot's picture is not handed over, fbcon
    takes the display at ~4 s.
  - U-Boot draws a BMP with `show_bmp`/`bmpdecoder` (no bounds checks:
    only a validated 640x480 24-bit uncompressed file is passed, M8).
  - Compare root MAJ:MIN using `findmnt -rn`; padded output once caused a
    false "Root device mismatch".
  - (phase4-ext4-diagnostic.md, phase4-card-image.md)
- **Init (M1):**
  - U-Boot passes `init=/sbin/muos-ext4-diag` (env never rewritten). Since
    M1 it is a guard-free shim: mount proc/sys, optional trial-boot
    fallback, `exec /sbin/init`. Any check that fails in it halts PID 1
    before SSH exists, so keep it trivial.
  - BusyBox 1.37.0 init runs its SHUTDOWN actions, then `kill(-1)`. A
    failing script **does not cancel** the shutdown; `muos-rc stop` bounds
    each service stop instead.
  - `muos-rc` order: seedrng/syslog/sysctl → udev → D-Bus → S41 network
    (background) → S85 root ro → S89 p3 rw + p1 ro → S90 storage binds →
    S91 runtime views → S95 core/audio/muinput → S96 input mapping → S99 UI.
    Menu at ~15 s uptime; the stop sequence takes ~2 s.
  - Services need the muOS environment (HOME=/root, XDG_RUNTIME_DIR,
    PIPEWIRE_RUNTIME_DIR, D-Bus address, frontend LD_LIBRARY_PATH);
    without it S95 audio fails.
  - `muxfrontend` SIGTERMs itself if its parent is PID 1; the
    `muos-frontend` loop owns it. `start-stop-daemon -b` double-forks, so
    signal the process group read from `/proc/PID/stat`, not `-PID`.
  - The frontend leaves per-launch request files in `/run/muos`
    (`governor`, `controller`, ...). If they are not removed, the next
    start opens an "option" screen.
  - muOS writes `/opt/muos/config`, `/opt/muos/share/info/{content,config}`,
    `/opt/muos/share/volume`, `/opt/muos/device/config`, `/opt/muos/log`,
    `/root`, `/usr/share/wireplumber`, `/etc/asound.conf` and
    `/usr/share/alsa/alsa.conf`. With root ro these are p3 or tmpfs binds
    (S91). BusyBox `cp -f` unlinks first, so it cannot replace a
    bind-mounted file: seed the ALSA copies from muOS's own templates.
  - (phase4-boot-coordinator.md, phase4-init-services.md)
- **Entropy:**
  - Up to M3a, HW_RANDOM_ROCKCHIP was off and the RNG became ready only
    after about 7–11 s. Since M3b the TRNG makes it ready at 2.6 s (see
    "TRNG (M3b)" above).
  - Buildroot's stock S01seedrng (`-d /var/lib/muos-seedrng`) runs while
    root is still rw. Nothing waits for RNG readiness any more: the dropbear
    host key is persisted, and a missing one is generated in the background
    network worker. Images ship without `seed.*` (M1 retired the C05
    entropy gate and the "never replay the seed" rule).
  - Buildroot's S01seedrng hides failures with `|| true`.
  - (phase4-entropy-diagnostic.md, phase4-service-diagnostic.md)
- **Userspace:**
  - Buildroot 2025.02.19, GCC 13.4 (`--with-cpu=cortex-a35`), glibc 2.41,
    SDL 2.30.12; 308 ELF files as of C78.
  - BusyBox quirks: no `stat -f` (use `findmnt`), `dirname //` loops, `tar`
    has no `-z`.
  - Tools missing on the device: `pw-top`, `unshare` (use
    `/usr/libexec/muos-session/mount-namespace`), and the `jq` `test`
    function.
  - (phase4-rootfs.md, phase4-save-store-installed.md,
    phase4-irq-rate-negotiation.md)

## Storage

- **Stock card (original32):**

  | Partition | Type | Start sector | Size |
  |---|---|---|---|
  | p1 | vfat (0x0c), BOOT | 32768 | 204800 sectors |
  | p2 | Btrfs root | 237568 | — |
  | p3 | exFAT EASYROMS (0x07) | 21193545 | — |

  - The stock fstab's `compress=zlib:1` is not supported on 4.4, where zlib
    levels do not exist yet; it was changed to `compress=zlib`.
  - (phase1-muinput.md, storage-recovery.md)
- **Test card (test128):**
  - 249872384 sectors, disk ID `4d554432`.

  | Region | Contents |
  |---|---|
  | sector 64 / 16384 / 24576 | idbloader / U-Boot / trust |
  | p1 (16 MiB, 100 MiB) | FAT32 `MUOSDIAG`, boot flag |
  | p2 (128 MiB, 1 GiB; 512 MiB before M8 m8b) | ext4 `ROOTFS`, PARTUUID `4d554432-02`, mounted RO |
  | p3 (1152 MiB to end, ~116 GiB; 640 MiB before m8b) | ext4 `MUOSDATA`, PARTUUID `4d554432-03`, UUID `6d756f73-c020-4000-8000-000000000001` |

  - (phase4-userdata-offline.md, phase4-card-image.md)
- **Write and data rules (M1):** the whole card is disposable and is
  rewritten with the images in `dist/recovery` (STATUS). These hold
  0–1152 MiB (bootloader, p1, p2; 0–640 MiB before m8b) plus a 1 GiB p3. `flash-card.sh --grow`
  extends p3 to the end of the card.
  - p3 holds `ROMS/<system>` (`ROMS/GB/private.gb`), the muOS storage tree
    `MUOS/*` (saves and states in `MUOS/pickles`), `MUOS/port`
    (persistent config and assignments), `MUOS/log`, and the older C21
    `MUOS/preferences` and `MUOS/port-saves-v1` stores (imported once,
    no longer written).
  - (phase4-root-migration.md, phase4-p2-write-core.md)
- **ext4 feature flags:**
  - Root and data ext4 are created **without** 64bit, metadata_csum(_seed),
    orphan_file or fast_commit, to stay compatible with kernel 4.4.
  - The resulting images report compat 0x3c / incompat 0x242 / ro_compat
    0x46b.
  - (phase4-rootfs.md, phase4-gambatte-image.md)
- **Private state on p2:**
  - Network config and host key: 0600.
  - SeedRNG seed: created per card at first boot; never in images.
  - The C07 boot counter (`boot-seq`) was retired in M1. Boots are
    identified by `/proc/sys/kernel/random/boot_id`.
  - Root directory: 0755.
  - (phase4-root-migration.md, phase4-candidate-update.md)
- **Card-handling quirks:**
  - `blkid` exits 0 on bare PART_ENTRY tags.
  - Whole-disk and partition page caches are separate, so flush each alias
    (BLKFLSBUF).
  - e2fsprogs 1.47.2 leaks external EA blocks when an inode is removed.
  - (phase4-userdata-offline.md, phase4-recovery-image.md)
- **Steam Deck reader quirks:**
  - SteamOS automount runs `chmod 777` on the mount root
    (`steamos-automount.sh:99`). This turned the p2/p3 roots into 0777
    twice.
  - Mitigation: a UDISKS_IGNORE udev rule for the card CID plus BLKROSET.
    Neither survives a Deck reboot.
  - The Deck's reader reports a different last CID byte.
  - (phase4-backup-native.md, phase4-root-permissions.md)
- **Slot 2 signalling (M7):** both slots use `vqmmc` = `vccio_sd`
  (RK817 LDO5, fixed 1.8 V; io-domains vccio1/vccio2) and `vmmc` =
  `vcc_sd` (LDO6, 3.0 V, shared), as stock and ROCKNIX's R3xS DT: SD
  cards start at 1.8 V signalling here. The user's spare card: CD reads
  present, the controller STATUS 0x206 (DAT0 busy, DAT3 low) before
  CMD0, every retry times out; a controller rebind (unbind/bind
  `ff380000.dwmmc`, safe: slot 1 is ff370000) repeats it. Stock U-Boot's
  board init sets no slot-2 power or pin state that the port lacks
  (GPIO3_B6 = the slot-2 CD; its "wifi_en" output-high is overridden by
  Linux's CD input).
- **Slot 2 card detect on the clones (M22 round 10):** the 13 clone
  DTBs put slot 2's CD on GPIO0_A2 (active low) with no pinctrl; its
  reset pull is down (PMU GRF GPIO0A_P 0xff010010 bits 5:4 = 2; the
  slot-1 CD GPIO0_A3 is pulled up by its `sdmmc-det` group). An empty
  slot reads "present" (the kernel tries 400–100 kHz at boot and fails)
  and a card inserted later gives no edge, so it is never seen; a card
  in place at boot works. The stock clone DTB has an unreferenced
  `sdio-det` pull-up group for that pin. `muos-sd2-detect` (S90) sets
  the pull-up when the booted DTB's slot-2 CD is a GPIO0 pin on
  pull-down; the other 22 model DTBs use GPIO3_B6 (fine on the R35S).
- **MMC timeouts (Phase 3, stock image):**
  - `mmcblk0: error -110` and an I/O error at sector 17400328 aborted Btrfs
    and forced the root read-only.
  - The cause is unknown: card, contact, controller, power or kernel.
  - `statvfs` did not report read-only, so check `/proc/mounts`.
  - (phase3-storage-stop.md)

## Network and USB

- **Controller:** the only USB controller is DWC2 at `ff300000.usb`.
  (phase4-network-warm.md)
- **USB Wi-Fi drivers (M10):** the kernel builds 52 modules under
  `drivers/net/wireless`; the USB ones are the vendor Realtek 8821cu,
  88x2bu, rtl8812au, 8188eu, 8192cu, 8723bu (firmware inside; 8188fu is
  built in) and the mainline rtl8192cu, mt7601u, rt2800usb, rt73usb,
  r8712u, r8723au, rtl8187, rt2500usb (firmware from linux-firmware,
  `wifi-firmware.txt`). No ath9k_htc.
- **8188fu on 4.4 (GitHub issue #2, 2026-12-18):** the built-in driver
  creates `wlan0` and a Wi-Fi Direct `p2p0` (both with `phy80211`; dmesg
  "port switch - port0(p2p0), port1(wlan0)"). `p2p0` sorts first, so the
  worker picked it until the fix: the lease landed there and the menu
  (reads `wlan0`) showed no IP. The worker now takes `wlan*` first and
  never `p2p*`.
- **8188 drivers on 5.10:** `r8188eu` (`drivers/staging`, 0bda:8179) and
  `rtl8188fu` (`extra/`, 0bda:f179) are outside `drivers/net/wireless`,
  so the worker finds them only through `wifi_pref`. `r8188eu` has no
  cfg80211 (wireless extensions only): its `wlan0` has `wireless/` but
  no `phy80211`; the worker accepts either (issue #3, 2026-12-19).
  With it the V30's chip scans and joins a phone hotspot, but a router
  in WPA2/WPA3 mode (the phone shows WPA3-Personal) drops 0.1 s after
  every association; dArkOSen (vendor `8188eu`, cfg80211) connects to
  the same router. Since 2026-12-20 5.10 also builds Realtek's vendor
  driver (aircrack-ng rtl8188eus v5.3.9, `extra/8188eu.ko`, firmware
  inside, 12 of r8188eu's 15 IDs); `wifi_pref` prefers `8188eu`,
  so r8188eu remains only for its 3 other IDs. Confirmed on a user's V30
  (v1.3.1.1; "WPA2/WPA3 routers" below).
- **Built-in Wi-Fi (GitHub issue #3, 2026-12-18; works since v1.3.1.1):** 1 of the
  35 model DTBs (R36S-V30 2025-11-18 2603; also dArkOSen's R50S-V30, not
  a port model) has a `vcc_wifi` PMIC regulator (LDO_REG9, 3.3 V, always
  on); a user's V30 has an RTL8188EUS on the board and v1.2.1 found no
  Wi-Fi. Every dArkOSen DTB (119) keeps EHCI `usb@ff340000` and OHCI
  `usb@ff350000` disabled while the PHY's host-port is okay. dArkOSen's
  Wi-Fi manager (`wifi_enable.sh`: 8188eu first, `1-1`) sets
  `usbcore.old_scheme_first=1` and rebinds dwc2, so its built-in chips
  sit on the OTG bus. The port covers both wirings on vcc_wifi boards
  only: the model DTB turns EHCI/OHCI on (make-dtb-model.sh), the worker
  sets old_scheme_first and rebinds dwc2 once when no Wi-Fi device is
  there; `network-last.log` lists the USB devices of every bus.
  The reporter's V30 (board print "2552") on 5.10 with that step: the
  chip is `1-1 0bda:8179` on the OTG bus, EHCI/OHCI stay empty
  (2026-12-19 log). On 4.4 the same DTB registers EHCI and OHCI first
  (buses 1, 2), so dwc2 is bus 3 and the chip `3-1` (2026-12-21 log):
  the USB watchdog and `muos-usb-role` used a fixed `1-1` and rebound
  dwc2 every ~38 s; both now take dwc2's own bus number
  (`ff300000.usb/usbN/busnum`).
- **WPA2/WPA3 routers and wext-only drivers (issue #3, 2026-12-21):**
  4.4's `8188eu` is wext-only too (Rockchip's tree, no cfg80211), like
  5.10's staging `r8188eu`: both pass only the WPA, RSN and WPS elements
  of a scan result. A WPA3-capable router also sends an RSNXE (`f4 01 20`,
  SAE H2E) in EAPOL-Key message 3/4; wpa_supplicant 2.12 finds none in
  its scan entry and drops the connection itself (reason 17), ~0.13 s
  after "assoc success". The kernel log tells the side: no "sta recv
  deauth reason code" line = the console dropped it, not the router.
  Reproduced at T1 with hostap's own authenticator and supplicant; the
  patch in `port/patches/phase4-graphics/wpa_supplicant` accepts it for
  non-SAE networks (a wrong password is still refused). Confirmed
  on the reporter's V30 (2026-12-21). There the staging r8188eu also took
  40-90 s to get an address and was slow, power save on or off; Realtek's
  8188eu (cfg80211): 3 s, 0 % loss, 3-6 MB/s.
- **Phone USB tethering (issue #2, 2026-12-19, POCO X7 Pro):** on the
  OTG port in host mode (OTG adapter; the console powers the phone) the
  phone enumerates as `2717:ff40`, then `2717:ff80` RNDIS when tethering
  is switched on; `rndis_host` makes `usb0` (operstate stays `unknown`:
  no carrier events) and the phone's DHCP gives 172.22.95.x, gateway and
  DNS `.122`. The phone forwards to the internet only ~20 s after the
  lease, and in one run of five not at all (phone side; it worked again
  with the phone's screen on). Swapping the 8821CU back in once left it
  in CD-ROM mode for two worker attempts (~100 s); a replug fixed it.
- **Dongles tested by the user** (Wi-Fi connects, SSH answers):

  | USB ID | Chip, driver | Product | Radios | Tested |
  |---|---|---|---|---|
  | 0bda:c820 (storage mode 0bda:1a2b) | RTL8821CU, 8821cu | generic "802.11ac NIC", the bench dongle | Wi-Fi + Bluetooth | 4.4 and 5.10 |
  | 2357:0115 | RTL8822BU, 88x2bu | TP-Link "802.11ac NIC" | Wi-Fi only | 4.4 (v1.1.0: 5 GHz, 867 Mb/s, RSSI -38), 5.10 (round 19) |
  | 2357:0101 | RTL8812AU, rtl8812au | TP-Link Archer T4U AC1200 (the driver's table; reports "802.11n NIC") | Wi-Fi only | 5.10 (round 19, m19c) |

  Hot-plugged in place of the 8821cu, the new driver binds and the old
  one stays loaded until reboot (harmless). `modprobe -R <modalias>` on the
  device resolves an interface to its modules (kmod 33), several for one
  ID (8192cu and rtl8192cu): the worker prefers the vendor driver.
- **Wi-Fi liveness (M7):** `muos-usb-watchdog` checks every 60 s while
  the network is ready: C2H errors since the radio came up, or two checks
  without a received packet and without an ARP answer from the gateway →
  dwc2 rebind (at most once per 10 min). T2 (`t2-wifi-liveness.sh`):
  injected C2H line detected after 50 s, Wi-Fi back 16 s after the rebind;
  the silent-gateway path with test hooks passed too. M21: a rising
  `rx_packets` no longer counts as alive (it includes broadcasts, which
  keep arriving when only the send path is stuck; the 8821cu leaves the
  `multicast` counter at 0): every check asks the gateway by ARP.
- **Wake timeline (M7 T2, 2 cycles, menu):** address 9.3/10.2 s after the
  wake: USB enumeration 1 s (CD-ROM mode), the 4 s settle, switch 0.8 s,
  8821cu load + firmware 2.1 s, association 0.75 s, DHCP 0.5 s. Only the
  settle could shrink (2 s passed 3/3 in M4c, 0.27 s failed): 2.5 s
  since v1.3.1.1.
- **Dongle:**
  - Realtek, starts in storage mode `0bda:1a2b`.
  - `usb_modeswitch -K -v 0bda -p 1a2b` (StandardEject) switches it to
    `0bda:c820`. The generic D-Link entry does not apply.
  - Interfaces 1.0/1.1 are Bluetooth (btusb, btrtl, `rtl_bt/rtl8821c_fw.bin`
    + config); 1.2 is Wi-Fi (`8821cu`, firmware embedded).
  - `8821cu.ko` is built for `4.4.189-muos-r35s-p4`. **Never load it on the
    stock kernel.**
  - (phase4-network-ssh.md, phase4-modules-firmware.md)
- **Warm-reboot failure, root cause and fix:**
  - On warm reboot, EP0 control transfers time out (−110), including the
    vendor read of SYS_CFG2/0xfc. HALMAC then reports status 54 "chip id
    undefined", which is a side effect of the timeout, not an
    incompatibility.
  - Trigger: btusb probe → `hci_power_on` sends HCI commands even with no
    bluetoothd running.
  - **Fix:** `/etc/modprobe.d/90-muos-r35s-wifi-only.conf` blocks btusb
    autoload (recipe `muos-r35s-wifi-only`). A manual modprobe still works.
  - **Dead ends — do not retry:** USB reset (-R), drivers_probe, unloading
    8821cu, ordered network/udev stop, SET_CONFIGURATION 0→1, and DWC2
    unbind/bind both after the failure (C15) and before reboot (C17).
  - `rtw_drv_log_level=3` hides RTW_INFO, so "zero failures" proves nothing.
  - (phase4-network-warm.md, phase4-usb-control.md)
- **Network stack:**
  - Dropbear 2026.93, wpa_supplicant 2.12, libnl 3.11.0, usb_modeswitch
    2.6.1, BusyBox udhcpc, all from the pinned Buildroot SDK.
  - LAN only until M4a; since M4a the DHCP hook writes the resolver
    (`/etc/resolv.conf` → `/tmp/resolv.conf`).
  - wpa_supplicant 2.12 keeps counting network ids across `reconfigure`
    (ids 11+ after a few), so "the first network in the file" is the
    first id in `list_networks`, not id 0 (M4a).
  - Daemons started by a script that holds a `flock` fd inherit it: an
    SSH session from such a dropbear kept the worker's lock held (M4a);
    the worker closes fds 7/8 for every daemon.
  - (phase4-network-ssh.md)
- **SSH:**
  - Developer images: port 2222, root, key only. M4a adds muOS's web
    services: password SSH on `web/sshd_port` (22) and SFTP-only on
    `web/sftp_port` (2022), both off by default; root's password is
    `root` on both image variants (developer images since m19c: dropbear
    refuses an empty one). The host key is generated on the device after
    the RNG is ready.
  - 2612's `musftpjail` starts `/usr/libexec/sftp-server` (it was
    `/opt/muos/bin/aarch64/sftp-server`) inside its chroot, which has no libraries:
    that path must lead to the static server (a link in our rootfs since v2.0.1). In
    v2.0.0 the login worked and the connection closed at once; `t2-sftp-jail.sh`
    was not run on M25. Run it on every rebase.
  - Use `port/scripts/device.sh` (find/run/sh/push/pull/reboot/capture).
    It finds the device by the pinned fingerprint below, because DHCP
    changes the IP, and logs to `build/logs/device.log`.
  - Host key fingerprint
    `SHA256:fDW+/iNaWgqPwqBtO/ESuKPSQHvYN1PSo2RHfilOxK0`.
  - (phase4-network-ssh.md, phase4-resume-checkpoint.md)
- **Bounded runs:** `muos-run-bounded` rejects limits over 120 s with rc 125.
  (phase4-network-ssh.md)

### Bluetooth on the RTL8821CU dongle (M20, 2026-11-29)

- **0bda:c811 (issue #4, BrunoNRS, R36S panel 4):** another RTL8821CU
  (CD-ROM mode 0bda:1a2b like the c820). With the 8821cu power save on
  (rtw_power_mgnt=1 rtw_ips_mode=1, the port's default since M3e) it drops
  off USB after ~1 min and comes back as the CD-ROM, then AUTH_TIMEOUT,
  on 4.4 and 5.10; both at 0 (dArkOSen's setting) kept it up 7+ min (4.4)
  and 11+ min (5.10). Since M21 the worker passes both at 0 for c811 by
  default (Network Settings → Power Saving; off = the same for every
  Realtek driver with these parameters, others unchanged; no `iw` on the
  image) and resets a c811 kept across a warm reboot as it does c820.
  The bench c820 is stable with power save on (546 → 454 mA menu idle).
- 0bda:c820 has two BT interfaces (class e0/01/01, 1-1:1.0 and 1.1) next
  to the Wi-Fi one (rtl8821cu). Mainline btusb + btrtl (4.4 BSP backport)
  match it: "lmp_subver=8821 hci_rev=000c", firmware
  rtl_bt/rtl8821c_fw.bin + rtl8821c_config.bin.
- With linux-firmware's rtl8821c_fw.bin of 2022+ (54636 B, `dfe7ef77`) the
  first download command (0xfc20) times out (-110); afterwards even
  READ_LOCAL_VERSION times out until the dongle is power-cycled (replug).
  dArkOSen's BT Manager ships the 2020 file (37356 B, `d42b2164`,
  linux-firmware 20190717..20200122): with it the download completes
  ("total sz 21678"), hci0 gets its address, bluetoothd powers it and a
  15 s scan lists the devices around (T2 2026-11-29, live on m17b).
- The BSP's rtk_btusb (Realtek 4.1.5) is built with CONFIG_BLUEDROID=1:
  it claims the interfaces but registers no hci device (Android stack
  only): blacklisted.
- Warm reboot: the OTG port keeps VBUS, so the dongle keeps the firmware
  loaded before and reports "lmp_subver=a99e hci_rev=826c"; the 4.4 btrtl
  refused it ("unknown IC info", Bluetooth unavailable until a replug).
  Kernel patch 0013 (mainline 7af3f558a) sends the vendor command 0xfc66
  (drop firmware): 200 ms later the ROM version (8821/000c) is back and
  the firmware loads as on a cold boot.
- USB gadget on the same port: with libcomposite + usb_f_fs loaded and
  configfs mounted (S77muos-gadget) an ADB gadget binds the UDC
  (ff300000.usb, state "not attached") while the dongle stays in host
  mode; Wi-Fi keeps working (dwc2 logs "ep_disable: called in host mode?").
- **The port never leaves host mode by itself** (T3 round 5, 2026-11-30:
  MTP/ADB, nothing on the PC): the ID pin reads low (usb2phy_grf
  0xff2c0120 bit 6 = 0, GOTGCTL ConIDSts 0) and the DT's otg-port is
  disabled (no id/bvalid irqs). No hub on the R35S (the dongle is 1-1,
  unlike dArkOSen's hub boards). The GRF override (0xff2c0100: bit 9
  iddig_en, bit 10 iddig_output, hiword mask) forces ID high: write
  `0x06000600` → dwc2 switches to device mode at once (GINTSTS CurMod 0,
  GOTGCTL 0x000D0000 = B-session valid, the dongle disconnects; the
  GRF write sets no bvalid override, so the PHY's own comparator saw
  VBUS above the B-session threshold with only the dongle, a sink, on
  the port: the console's own 5 V); MTP to a PC works in this mode
  (user, 2026-12-05);
  `0x02000000` (back to the pin) → host again, the dongle re-enumerates
  by itself, Wi-Fi and Bluetooth back in ~10 s (T2 2026-11-30, no
  rebind). `muos-usb-role` does this for USB Function; HPRT0 is
  meaningless in device mode (muos-usb-watchdog skips while CurMod 0).
- `echo 0/1 > /sys/bus/usb/devices/1-1/authorized` re-enumerates the
  dongle but once left Wi-Fi down for good (SSH lost; a replug restored
  it): never reset the dongle that way remotely.

## Power and battery

- **RTC and cut-off (M4d, 2026-11-16):** the RK817 RTC (`rk808-rtc`,
  rtc0) kept UTC to within 40 s over days off (set earlier by dArkOSen);
  the kernel sets the clock from it at boot. DT: `power_off_thresd` 3300
  mV (VSYS), `zero_algorithm_vol` 3850, `bat_res` 100 mΩ; with
  `CONFIG_ARCH_ROCKCHIP_ODROIDGOA` the BSP itself powers off after 1 min
  below 3300 mV (or at once ≤ 3250). The zero algorithm aims dsoc at 0
  where the loaded voltage reaches that threshold at the present load, so
  the ~10–18% left at a game's cut-off (OCV ≈ 3.50 V at 730 mA) is not
  reachable at that load: the CTR run hit 3% at 3352 mV loaded, falling
  ~5 mV/min, ~1%/min. Cutting at 1% instead of 3% gains ~2–3 min.
- **5.10 cut-off (M19, round 20 cycle, 2026-12-17):** the 5.10 BSP gauge
  (`rk817_battery.c`) has no zero algorithm, only the linek smoothing;
  its `rk817_bat_lowpwr_check()` calls `orderly_poweroff()` after 1 min
  of `voltage_avg` below `power_off_thresd` (3300) or at once ≤ 3250. In
  Flycast at ~0.8–1 A the shown % fell 1%/min and the kernel powered off
  at **10% shown** (3256 mV at 1012 mA; 13% at 3326, 10% at 3305): a
  clean stop, but no warning beyond the 25% overlay and no "battery
  empty" splash. Since m19e `muos-lowbattery` also powers off cleanly
  (splash, LED) after three checks below 3300 mV while discharging,
  whatever the %, and `muos-rc stop` shows the splash when a stop finds
  the battery discharging below 3330 mV (the kernel's own cut-off). m19e
  discharge on the menu (~0.5 A, 2026-12-18): the guard fired at 4 %
  shown, 3296 mV (2 h 33 min from 70 %), splash, clean `rc stop`; the
  first boot on the charger read 3688 mV, 4 %.
- **5.10 charge (M19, round 20 cycle, 2026-12-17):** 9 → 100 % "Full" in
  3 h 57 min on the menu (backlight 85, then 0 from 87 %): CC 1.1–1.55 A
  (1.1–1.3 A in the first 18 min while the SoC ran at 70–86 °C, then
  1.5 A at 60 °C), CV at 4.16 V from ~32 % shown; the counter reached
  the FCC (rsoc 100 %) at 98 % shown, the taper went 118 → 90 mA, and
  patch 0001's fake finish (rsoc ≥ 99 %, |I| ≤ 100 mA) gave 100 % at
  minute 233 and "Full" 4 min later. No % jump; muOS's capacity equals
  the kernel's. FCC stayed 2500 (the BSP never learns it).
- **Rumble (M4e):** the R35S has no motor (user, 2026-11-17); some R36S
  do, and every R36S-family DT (dArkOSen, ROCKNIX) declares the joypad's
  PWM anyway. FF_RUMBLE through the gamepad's evdev node reaches the PWM
  even while muinput grabs the pad. Probe: RK817 averaging current
  (0x7A/0x7B, raw × 172 / 1000 mA, ~0.7 s update) read over i2c without
  forks is steady to ±3 mA at menu idle; with the motor driven the R35S
  shows −2…+3 mA (no motor).
- **OFF_CNT (0x6F) is stale after warm reboots (M4e):** it read 141 min
  on every boot of 2026-11-16/17 (also earlier: 15 min across M4b boots),
  so the BSP's OCV calibration ran on warm reboots with the power-up OCV
  register (3880 mV): +12 points (57 → 69%). Kernel 0008 clears it after
  reading: the register is writable (`i2cset -f -y 0 0x20 0x6f 0` sticks;
  RK817 at i2c-0 0x20, ID 0x8174); a power-up on the charger read 0.
  Closed by M4g T3: 55 % before a power-off of ≥ 10 min off the charger,
  55 % after; the idle logger (`build/logs/m5/discharge-report.txt`,
  2026-11-17/18, 32 boots) shows every warm reboot since keeps the % (±1).
- **Displayed % lags the gauge (dsoc vs rsoc), idle log M5:** on charge
  dsoc trailed rsoc by 11 points (29 % shown, rsoc 39.9 %) and a reboot
  snapped it to rsoc (29 → 40 %). On the 2026-11-17 night discharge the
  shown % reached 2 % at 3352 mV, −450 mA, with rsoc 13 % and 331 mAh
  left on the coulomb counter, then the log stopped (no low-battery
  poweroff line survived the log rotation over the later boots). The
  shown % errs low near empty, never high. Same BSP smoothing as problem
  (d).
- **End of charge (M9, 2026-11-25, kernel patch 0011):** 23 → 98 % in
  ~2 h 40 at 1.56 A → CV taper; the counter reached FCC (rsoc 100.0 %) at
  98 % shown, then the taper ran 240 → 45 mA at a constant 4.16 V (gauge
  reading; charger set to 4.20 V) for over an hour without a
  CHARGE_FINISH. In the taper CHG_STS (0xEB bits 4–6) read 0 (charge
  off) with `ac/online` 1 and current still flowing (0xEB 0x80, 0xF0
  0x82, 0xE4 0xa2; DT `chrg_finish_cur` 52 mA, analog term → 150 mA).
  The BSP's fake finish was dead three ways: `rsoc == 100` (rsoc is
  % × 1000), the CC/CV state test, and `update_info` resetting
  `finish_base` outside CHARGE_FINISH. Patched: rsoc ≥ 99 %, charger
  online, |I| ≤ 100 mA → finish mode, +1 % per ~92 s: 98 → 100 % "Full"
  in 2 min after boot.
- **The user's second R36S, a clone (2026-11-30, its stock card's DTB,
  `build/rf3536k3ka.dtb` = `rk3326-evb-lp3-v12-linux.dtb`, md5
  `86aa365c…`):** a generic Rockchip "evb lpddr3 v12" BSP DTB (st7703
  panel, rk817, a disabled seekwave sv6160 node, design capacity 3124
  mAh). Input: a `micro,gamepad` node (vendor driver built into its
  kernel; input name "gamepad"; 18 active-low key GPIOs, 4 SARADC stick
  channels, rocker GPIOs, red/green/blue LED GPIOs) and `adc-keys` for
  volume (SARADC ch 2, KEY_VOLUMEDOWN/UP). Its ES map has no separate
  Fn: hotkey = select (button 8). Its panel
  init sequence equals dArkOSen's clone models G80CA-MB V1.2 (0422/0423)
  Panel 9, G80C-MB V1.1 Panel 9 and R36S-V12 Variant 1 Panel 3 A (all
  rg351v U-Boot DTB, 3124 mAh, joypad only); the stock timing runs the
  panel at ~80 Hz (hfp 46, hbp 44), dArkOSen's at 59.97 Hz (168/161).
  The web tool r36s.dpdns.org calls it "Clone Type 1 Panel 5".
- **The clone's stock card (2026-11-30, read-only copy in
  `build/clone/stock/`, MANIFEST.txt):** GPT (p1 vfat boot, p2 ext4
  root, p3 exFAT EASYROMS); idbloader DDR **V2.08 20220817** (the port's
  is v1.10 20181114), Rockchip U-Boot `2017.09-g5830f5c-dirty #bruce`
  (`evb_px30`, extlinux, sectors 16384/24576 as ours), kernel **Linux
  5.10.160** Rockchip BSP (LibreELEC toolchain), `root=/dev/mmcblk1p2`,
  an ArkOS userland. Wi-Fi only by USB dongle (no sv6160 firmware). The
  power LED is GPIO 77 (sysfs export, `fix_power_led`); volume comes from
  evtest on the adc-keys event (`r36s.sh`). (GPIO 77 = G2_B5 is the clone's L3 button: the
  stock script's LED line does nothing there.)
- **The clones' centre LED (M22 item 12, 2026-12-01; confirmed on the
  user's clone with kernel patch 0015: GPIO 17 = red, GPIO 0 = blue,
  each alone, both, or off; the BSP rk817 charger's LED worker had been
  driving GPIO 0 every second because no DTB names `chg_led_gpio`; the
  R35S's GPIO 77 as input still lights blue, so it can't turn off):** dArkOSen has no clone LED support. arkos4clone (MIT) drives it
  from a kernel driver, `drivers/leds/leds-arkos4clone.c` in
  lcdyk0517/arkos.bsp.4.4, reading a DT node `arkos4clone-leds` that all
  14 of its clone DTBs (types 1 and 2, every panel) carry: `led-red` =
  GPIO0_C1 (17), `led-blue` = GPIO0_A0 (0), active high. Its logic: every
  2 s, charging → red, full → blue; discharging with a threshold set →
  red below it, blue above; threshold 0 → user control. The same DTBs add
  a pull-up for the slot-2 card detect (`sdio-det-gpio0-a2`), as
  `muos-sd2-detect` does.
- **rg351v U-Boot DTB (M22, 2026-11-30, dArkOSen clone folders
  `rg351v-uboot.dtb` vs the port's `rk3326-muos-r35s-panel0-uboot.dtb`,
  `dts-delta.py`):** the SD controller (dwmmc ff370000, cd-gpio) is the
  same; it differs in the panel (reset-gpios G3_D3, `enable-gpios` G3_A3
  = the stock vcc18-lcd; the Panel 9 one carries the clone's exact init
  sequence and the stock ~80 Hz timing; 6 distinct U-Boot DTBs over the 13
  models), the backlight PWM, the debug UART (serial-id 5 vs 2),
  charge-animation values and the battery node. The port's U-Boot loads
  this control DTB from p1 (`init_kernel_dtb`, hwrev fixed to rg351mp):
  on a clone it matters for the boot logo, the charge screen and pin
  safety: the R35S control DTB drives G3_C0 (panel reset), the clone's A
  button. The port's Panel 0 kernel DTB does too (panel reset G3_C0).
- **dArkOSen's 13 clone models (M22):** all `odroidgo3-joypad` "GO-Super
  Gamepad" with the port's key codes (only GPIOs and labels differ;
  Variant 2 swaps the X/Y labels and amux-en G2_B4), volume `rockchip,key`
  on SARADC ch 2 (input name "rk29-keypad", `rk_keys.c`, built in); the
  joypad GPIOs equal the stock firmware's `micro,gamepad` key-gpios but
  G3_B7 (unused), the amux pins its "rocker" GPIOs.
- **Clone bring-up on the user's clone (M22, 2026-11-30, m22a, model
  Variant 1 Panel 3 A, T2 over SSH):**
  - *First start on the R35S Panel 0 DTB hung before userspace* (U-Boot
    logo, then black, LED off, PMIC still on; no p3 write, no trial
    armed). Cause: LDO1 (`vcc_1v0`, 1.0 V) has no consumer in either DTB
    but is always-on in the clone's; the R35S DTB let the late regulator
    cleanup cut it. A trial of the Panel 0 DTB with only LDO1
    always-on reached the menu (with picture and the Wi-Fi dongle);
    LDO1+LDO7 too. The Panel 0 DTS now keeps LDO1 on (unused on the
    R35S). Other R35S-DTB effects on a clone, harmless for the few
    seconds before the model switch: gpio-keys take G2_A0/A1 (the clone's
    RGB LED, so it goes dark), panel reset G3_C0 = the clone's A.
  - *Regulator map differences* (R35S DTB vs clone): LDO7 is the R35S
    backlight supply but the clone's vccio1 + slot-2 vqmmc; LDO8 the R35S
    panel supply (2.8 V) but the clone's slot-2 vmmc (3.3 V); DCDC4/LDO4
    3.3 V vs 3.0 V; LDO9 (1.5 V) only on the clone.
  - *Sticks:* the clone DTBs set `amux-channel-mapping = <2 3 1 0>`
    (all 13), which this kernel's odroidgo3-joypad ignores: left stick on
    ABS_RY/RX, right stick on -ABS_X/-ABS_Y. muinput `rk-r35s-clone`
    (layout_r35s_clone) maps them back (T3: OK). 5.10's driver follows the
    mapping: there the axes are the R35S's (issue #13).
  - *G2_B4 (2026-12-28):* the stick multiplexer's enable (active low) on the
    two Variant 2 Panel 1 models is also UART2 TX m1, which our U-Boot leaves
    selected. 4.4 sets a pin's mux to GPIO when a driver uses it; 5.10 does
    not, so the enable stays high and all four axes float together (issue #11).
    GRF 0xff14002c bits 3:0 (write mask in the upper half): 2 = UART, 0 = GPIO.
  - *Speaker:* the stock DTB has `spk-ctl-gpios` G3_A7 and the internal
    class-D (no `use-ext-amplifier`); dArkOSen's Variant 1 Panel 3 A sets
    `use-ext-amplifier`, which left this unit silent. Without it the
    port's SPK_HP path drives the class-D and the HP/line output, so
    both wirings play: make-dtb-model drops it on the 3 clone models that
    set it (T3: background music heard). spk-ctl follows the codec's
    digital mute (only a new stream raises it).
  - *Jack switch:* the stock DTB's hp-det-gpio (G2_C6) is active high;
    the dArkOSen DTBs say active low, so the clone read "headphones in"
    with none; S95 sets `jack_inverted` on clones.
  - *S95 model check:* every model DTB keeps its own model string, so S95
    refused all non-Panel-0 models (no muinput, no audio) until
    `muos-model running` (M22).
  - Battery 3124 mAh design, 4.03 V at 78 %; 640x480p60; 895 MB RAM.
  - *CPU bin (2026-12-01):* bin 0, leakage 12, pvtm-volt-sel 1 (the bench
    R35S: leakage 19, sel 2), so the clone runs the L1 column: vdd_arm
    1125/1275/1300/1350 mV at 1008/1200/1248/1296 MHz. The clone models
    carry the same OPP tables as the Panel 0 DTB (cpu0-opp-table with
    L0–L3 bins, gpu-opp-table). Undervolt −50/−25 (`muos-dtb-uv` copy of
    the model DTB) read exactly the table −50 mV at every step (no
    irdrop offset seen at this bin).
  - *Slot 2 regulators:* slot 2 (dwmmc ff380000) takes vqmmc from LDO7
    (1.8–3.3 V, init 3.0 V, fed by a 3.0 V rail): "regulator.14: Failed to
    increase supply voltage" at every card-detect poll is the 3.3 V
    request failing, the same in the stock DTB. 3.0 V signalling is within
    SD spec; a 64 GB FAT32 card runs at SDR104 (round 10/11, 2026-12-01).
  - *Off on the charger:* only the charger LED (red); no charge screen, as
    on the R35S (the port's U-Boot has no `DM_CHARGE_DISPLAY`).
    Plugging the charger into a powered-off R35S lights the LED and does not
    start it (user, 2026-12-29); an R36S-V20 2025-12-05 2604 starts and boots
    to the menu (reported in #11). The kernel logs what started the PMIC:
    `rk808 0-0020: source: on=0x80` is the Power key (bit 6, 0x40, should be
    the charger: not seen yet). The value survives a restart, where
    `/sys/kernel/boot_mode` says `normal` instead of `coldboot`; both kernels
    have both. `muos-charge` uses them for the battery screen.
- **Counter past the FCC after charging while off (2026-11-30, kernel
  patch 0014):** a night on the charger, console off: stored 2256 mAh,
  counter 4066 at boot (FCC 2434), OCV 4161 mV. The halt path took the
  counter (dsoc 167 %) and boot sanity reset it to the voltage estimate,
  96 %: the OCV table reads 96 % at the ~4.16 V a full cell rests at.
  0014: a counter at or past the FCC with the voltage estimate ≥ 90 %
  starts at 100 %.
- **Charging while switched off, the % (issue #19, 2026-12-29):** the RK817
  charges by itself while off (neither kernel touches the charger at
  shutdown) and its coulomb counter runs. R35S, 46 min off from 70 %
  (984 mA in): stored 1748, counter 2517 mAh (+769) and 324 mA still going
  in at "100 %", so it reads somewhat high; after a night it is far past
  the FCC (+1810 mAh with room for ~180). The driver took the counter only
  when it had moved by more than 10 % of the FCC ("halt") and else wrote
  the stored capacity back over it: a short charge was lost. An R36S-V20
  2025-12-05 (FCC 3500, limit 350 mAh): 30 min off, 613 -> 277 mA in, 89 %
  before and after. `nac=` in `battery-history.log` is the value taken, not
  the raw counter; that is `now_cap=` in dmesg ("muos-gauge: stored").
  Fixed by kernel-5.10 0007 / kernel 0016 (a gain above 1 % counts): R35S,
  5.10, 10.9 min off, 2027 -> 2204 mAh, 79 -> 86 %.
  OFF_CNT steps about once per 9 min, not per minute (5 after 46 min), and
  stays 0 with the charger in (that R36S; unplugged it counts, next item).
- **The counter can fall while switched off (issue #19, 2026-12-30, the
  same R36S-V20, from its log):** 6.6 h off, nothing plugged: 3000 -> 1895
  mAh (~167 mA) with the same voltage before and after (4.11 V at -0.3 A):
  the cell was full, 63 % was shown. The halt path took the counter. Falls
  under 10 % of the FCC were always ignored; after 10.7 h off the counter
  was below 0 and the stored % was kept. Kernel 0017 / 5.10 0008: a counter
  that fell while off counts only if the voltage fell too, and a cell at
  >= 4.15 V (load-corrected) at boot, not charging, starts at 100 %.
  The R35S does it too: 32 min off on 2026-12-30, ~177 mAh gone by itself (~330 mA)
  at the same voltage; the new driver kept its 70 %.
  `OFF_CNT` runs at 1/9 of real time there and on the R35S (44 for 397 min, 71 for
  642, 5 for 46, 4 for 36).
- **Missed USB disconnect (M4e T3):** a dongle unplugged while Wi-Fi ran
  produced no "USB disconnect" (dwc2, otg port 1-1, runtime PM off) until
  a port reset 15 s later; the first unplug of the same session was
  seen. The AP then kept the stale association (deauth reason 2 on the
  next connect, ignored by the 8821cu driver).
  M4e.1 T3: a plug was missed too: HPRT0 (0xff300440) 0x00021401 =
  connected, line state D+, not enabled, for 53 s with no enumeration
  and no PrtInt in GINTSTS; a normal attach reads 0x1005 once enabled.
  dwc2 `dr_mode = "otg"`, its PHY node `otg-port` disabled (no PHY
  driver, rockchip_usb2phy irq count 0); ROCKNIX's R3xS DT is the same.
- **RK817 BOOST** is `RK817_POWER_EN_REG(3)` = 0xB4, enable bit 1 with
  write mask bit 5 (0x20 off, 0x22 on). It is **not** the USB port's 5 V
  (M4f): with it off (0xB4 read 0x00) the dongle stayed connected, on
  battery and on the charger. The port's supply is not in the DT. So the OTG port puts out 5 V whatever its role: in
  USB Function's device mode (muos-usb-role, ID forced high) a PC's 5 V
  meets the console's on VBUS. User-facing caution (README, 2026-12-01):
  MTP/ADB without the charger on the DC port, never USB-C to another
  console. Not measured with a meter.
- **VBUS in the DTBs (2026-12-05):** 101 of dArkOSen's R36S-family
  kernel DTBs have RK817 BOOST `regulator-always-on` + `boot-on` and
  OTG_SWITCH `boot-on` only, no `vbus-supply` on dwc2 (ours too). Only
  R36S-V22 2024-12-18 2534/2535 describe a port supply: `vcc_host`,
  regulator-fixed from vccsys, GPIO0_B7 active high, always-on (the same
  pin is pwm0's pinmux, the rumble PWM on V12). On the R35S OTG_SWITCH
  read disabled with the dongle working (phase 4), so the RK817 switch
  is not in the port's path. Open: a disabled boost converter normally
  passes VSYS (~3.6–4.2 V) through, which can keep a dongle alive, so
  M4f's BOOST-off test does not fully rule BOOST out; a USB meter on the
  port with 0xB4 = 0x20 (5.x V vs ~4 V vs 0) settles it. If BOOST is
  the source, device mode could switch it off (needs the user present:
  PMIC write; BOOST may feed other loads).
- **dwc2 rebind** (`/sys/bus/platform/drivers/dwc2/{unbind,bind}`
  `ff300000.usb`) re-detects the port and re-enumerates the dongle in
  < 1 s (M4f; muos-usb-watchdog uses it).
- **Wi-Fi dongle self-reset (2026-11-17):** with the firmware deaf (H2C
  errors every 2 s from 13 s), the dongle disconnected by itself at 53 s
  and re-enumerated in CD-ROM mode (1a2b) at 72 s: a real chip reset.
- **Battery (M2):** RK817 fuel gauge, design_capacity 3140, qmax 3454.
  `/sys/class/power_supply/battery/{capacity,voltage_now,status,health}`.
  The charger is `ac/online` (1 when plugged in; `usb/online` stays 0), the
  same as the RK817 G350 config upstream. Charge LED: the DTB
  `blue:heartbeat` gpio-led (GPIO0_C1) is disabled in stock too.
- **Battery % (M3d step 2):** the rk351 BSP's `capacity` was not the fuel
  gauge but an rg351p hack, `rk817_battery_rg351p_capacity_get()`: linear
  3.3–3.9 V, 100% at ≥ 3.9 V, only allowed to fall while discharging. A
  rested battery (cold boot) or the charger lifts the voltage above 3.9 V
  → 100% (the M2 "84→100% on plugging" and the M3d T3 "back to 100% after
  a cold boot"). dArkOSen reads the same kernel value. The driver's own
  Rockchip gauge ran all along (`dbg_level` 1 prints it: `dsoc`, `rsoc`,
  `remain_cap`, FCC 3380 mAh from the PMIC). `port/patches/kernel/0001`
  reports `dsoc` (kept in PMIC registers across reboots, OCV-corrected
  after ≥ 30 min off). Below `zero_algorithm_vol` (3850 mV) under load it
  pulls dsoc toward the OCV table (seen: 66 → 58% at 3.73 V / 0.7 A, OCV
  ≈ 3.80 V ≈ 57%), so it should reach 0 at the 3.3 V cut-off; FCC learns on
  a full charge.
  Step 2 T3 (2026-11-13): after a reboot right after unplugging at ~90%,
  dsoc came up ~0 with the coulomb counter at 99% (remain_cap 3354 of 3380
  mAh); the smoothing then raised dsoc only at the charge rate. No BSP
  init message logged on the following boot; patch 0002 cross-checks dsoc
  against the coulomb SOC at boot (`muos-gauge:` lines). Related: in
  the BSP zero algorithm dsoc drops 1% per 15 s (`WAIT_DSOC_DROP_SEC`) and
  is zeroed after 30 s below `power_off_thresd` − 70 mV.
  **Root cause of the boot jumps (2026-11-13, patch 0003):**
  `rk817_bat_not_first_pwron()` compares `ocv_soc` (%) with the stored
  dsoc (1/1000 %): `abs(ocv_soc - pre_soc) >= 80` is true on every boot
  with `pwroff_min > 0` (a reboot counts ~2 min), so the counted SOC was
  replaced by the power-on OCV estimate (`dsoc force calib: 85020 -> 98`
  with the charger in; 75 → 81 after a 1-min rest) and dsoc was set to a
  % value read as 1/1000 % (the 0% boot). The max_soc_offset test (≥ 30
  min off) mixes units the same way. 0003 compares in 1/1000 %; a short
  power-off now keeps the counter (`now_cap` matches the stored cap:
  the coulomb counter persists across a reboot).
  **Unsampled OCV (2026-11-13, patch 0004):** on 5 of 20 warm reboots the
  OCV register read 18 mV (`muos-gauge: stored ... ocv_v=18`), the OCV SOC
  0%, so the forced calibration set dsoc and the counter to 0; the next
  boot looked like a halt (counter 1 vs stored 3333 mAh) and a later boot
  with a valid OCV jumped back. 0004 treats an OCV outside 3.0–4.5 V as no
  sample and keeps the stored SOC. Likely the cause of the first step 2
  T3 failure (0% after a reboot) too.
  Confirmed on hardware in step 6: boot 2341d3cf read 18 mV and kept dsoc
  100000 (`ocv 18 mV not sampled`).
  **Real capacity (2026-11-14, idle run 94% → 3%, archive/milestones-m1-m7.md M4a
  item 8):** ~2530 mAh (±10%), not the 3380 mAh FCC: 2209 mAh counted
  (host-integrated current agrees within 1%) over ~87 OCV-table points.
  Usable from full to the 3% / 3.36 V cut-off ≈ 2450 mAh, ~6.3 h at
  menu idle (389 mA). With FCC 3380, rsoc still reads 28% at the
  cut-off; the zero algorithm (< 3850 mV) makes dsoc fall ~45% faster
  below ~3.82 V (0.20 → 0.29 %/min at constant load). Loaded-step
  resistance ~200 mΩ (1-min samples, includes polarisation).
- **Wi-Fi dongle power (M4a T3 / M4b, 2026-11-14):** the RTL8821CU
  (`0bda:1a2b` CD-ROM mode → `0bda:c820`) loses power in "mem" sleep,
  also on the charger, and returns in CD-ROM mode; a DWC2 unbind/bind
  keeps it powered (no software power cycle). Switched 0.27 s after
  power-up its firmware failed `_btmpoper_cmd: Didn't get H2C Rsp
  Event!` and scans stayed empty until a power cycle; ≥ 10 s worked in
  19/19 wakes, and in M4c 5, 3 and 2 s passed 3/3 each (default now 4 s,
  6/6). `power/connected_duration` (ms) gives the powered time. A deaf
  dongle recovers with the next "mem" sleep (power cut, CD-ROM mode
  again), not with a warm reboot or a USB reset.
- **Wi-Fi dongle after a warm reboot (M4c, 2026-11-14):** it stays in
  `c820` mode, so udev autoloaded 8821cu at ~6 s; the worker's USB reset
  under the bound driver made the firmware fail H2C (45 errors, no AP).
  With autoload blacklisted (reset first, then `modprobe`): 5/5 clean.
  Wi-Fi off (driver unloaded) saves ~76 mA in CTR (737 → 661 mA).
- **Battery under game load (2026-11-14, CTR ~750 mA):** the 3.35 V
  cut-off comes with ~470 mAh (18%) still in the counter: ~2050 mAh
  usable from full vs ~2450 at menu idle; the zero algorithm brought dsoc
  to 3% at the cut-off. The coulomb counter also reads 0 after a plain
  low-battery poweroff (not only after charging while off).
- **Coulomb counter seeding (2026-11-15, i2cset on the R35S):** the
  RK817 copies Q_INIT (0x70–0x73) into Q_PRESS (0x74–0x77) when
  Q_INIT_L0 (0x73) is written, even with an unchanged value; H3 or L1
  writes alone load nothing. Q_PRESS is a signed counter (bit 31 = the
  BSP's CAP_INVALID) at ~20.93k raw/mAh (CAPACITY_TO_ADC, res_div 1).
  After the flat-battery poweroff it read about -3260 mAh and counted
  normally from there. Raw registers: `/sys/kernel/debug/regmap/0-0020/
  registers` (mount debugfs); BusyBox i2cset needs hex register numbers.
- **Battery capacity per unit (2026-11-29, T3 round 3):** R36S units ship
  with different batteries, but the BSP gauge only knows the DT's
  `design_capacity` (port DTBs: 2500, `design_qmax` 2550): the stored FCC
  (PMIC 0xA0–0xA2) was clamped to qmax at every boot and nothing in the
  driver learns it; the coulomb counter is capped at FCC while charging
  (smooth charge) and snapped to FCC at CHARGE_FINISH, so a wrong FCC
  never corrects itself (a bigger battery shows 100 % early and reaches
  0 % with charge left; a smaller one jumps at the end of charge).
  dArkOSen: no measurement; a DTB patcher stamps one table on every DTB
  (3140/3454 mAh) and "BatteryPlus" switches the shown % between a
  voltage curve and the PMIC. ROCKNIX: a fixed `simple-battery` node per
  device family (3380 mAh for the R3xS DTSI), no setting. The port
  (kernel 0012, `muos-battery-capacity`): `charge_full` reports and sets
  the FCC (1000–6000 mAh, counter scaled so the % doesn't jump); a charge
  from ≤ 25 % (open-circuit estimate) to the end of charge, integrated
  from `current_now` every 20 s, gives the capacity (charged mAh / (1 −
  start SOC)); Configuration → Power → Battery Capacity: Auto (learned,
  else the DTB's) or 2000–5000 mAh.
- **5.10 BSP on the R35S (M19, DavOS-5.10 trial, 2026-11-29 and
  2026-12-16 at `fec2d9b` with `port/patches/kernel-5.10`):** boots
  with the 4.4 DTB; the power key's input name is `rk805 pwrkey` (4.4:
  `rk8xx_pwrkey`; `muos-press` takes both). Its rk817 gauge (driver
  1.10) works in 1/1000 % (`MAX_PERCENTAGE` 100000) and its `vol2soc`
  saturates at 32767 in `ab_div_c` (an OCV read as 32 %): patch 0001
  carries the port's 4.4 gauge fixes adapted to those units plus the
  `vol2soc` fix; with it both kernels keep the same dsoc across
  switches. 5.10 also re-seeds the counter by its relax calibration at
  every resume (0005 gates it as 4.4), and its charge smoothing froze
  the shown SOC while charging (22 % shown, counter 92 %): CHG_STS reads
  "charge off" while charging (+270 mA; seen on 4.4 too) and the u32
  `pwroff_vol` turned the expected-voltage math unsigned, so linek
  divided by zero (0 on arm64); 0006 takes the direction from the
  current as 4.4. **Never read `/sys/kernel/debug/regmap/*/registers`
  wholesale:** the MMIO "dummy-*" regmaps (cpu-boost, the PMU at
  ff000000) hung the SoC at once (2026-12-17, power cycle); read the
  PMIC's `0-0020` only. The RTC: 4.4 applies the RK808 "November 31" calendar
  transitions on every PMIC, 5.10 and mainline only on RK808/RK818, so
  the date moved ±10 days at each switch; patch 0004 makes 5.10 do as
  4.4. The codec: the jack control is `Headphones Jack` (4.4: `Headphone
  Jack`), control numids differ, a DavOS `Playback Volume` (0–237 curve)
  and a 5.10 `DAC Playback Volume` (0–255) both drive DDAC_VOL, and
  resume keeps the DAC level; the DavOS curve reads 0x0a as 0, so a 5.10
  shutdown stores 0 in the shared `asound.state` (p2), which S80 restores
  as −95 dB on either kernel: `muos-headphone` takes the path through
  OFF at its first pass (the power-up list sets 0x0a on both kernels).
  Bluetooth: `btusb` + the port's btrtl patch (0003) load the rtl8821c
  firmware after a warm reboot from 4.4. kbase g29p1 needs a g-series
  libmali: `libmali-bifrost-g31-g29p1` (libmali-next, JeffyCN mirrors
  `bf621d15`; GLES, GBM and Vulkan 1.3 in one 60 MB file, Arm EULA) runs
  the menu and every core; `vulkaninfo` (Khronos loader 1.3.262):
  Mali-G31, driver 29.1, API 1.3.303, `VK_KHR_display`. 32-bit: the
  image's armhf r13p0 aborts on 5.10; libmali-next's armhf
  `libmali-bifrost-g31-g29p1-gles.so` (16 MB, GLES + GBM) works
  (`t2-gbm-gles`: GLES 3.2, readback OK) but only through
  `eglGetPlatformDisplay(EGL_PLATFORM_GBM_KHR)`: `eglGetDisplay(gbm)`
  gives EGL_BAD_DISPLAY (SDL2 takes the platform call).
- **5.10 as the default kernel (M19 item 5, 2026-12-17):** one DTB set
  serves both kernels (the port's Panel 0 DTB, undervolt copies and model
  DTBs). 4.4's userland stack lives in `kernel44.sqfs` (4.4's squashfs
  reads zlib only), mounted by `S05muos-kernel-stack` before udev: modules
  and both r13p0 libmali bound over the g29p1 paths, the Vulkan ICD folder
  hidden. Wi-Fi on 5.10: 8821cu, 88x2bu, 8812au, rtl8188fu out of tree
  (load T2 OK without hardware), r8188eu, rtl8192cu, rtl8xxxu, mt7601u,
  rt2800usb, rt73usb, rtl8187 in tree; no r8712u or r8723au (rtl8xxxu
  covers 8723AU). Clone models with `rockchip,key` (4.4 rk_keys, SAR-ADC
  values over 10 bits / 1.8 V) get the same keys as an `adc-keys` node.
  PSP God of War beach state on the image builds: 4.4 GLES 12.3, 5.10
  Vulkan 13.8 frames/s (Vulkan frames need `T2_FLIPS=1`).
- **Memory compaction (2026-12-28):** without `CONFIG_COMPACTION` (4.4, and
  5.10 up to release `-DavOS`) an order-3 request (32 KB in one piece, e.g.
  every open of /dev/kmsg: `dmesg` without `-S`) starts the OOM killer when
  the free memory is in small pieces; it ended Power Bomberman after 18 min
  with > 90 MB free. `t2-fragmem 80 900` (80 MB of 4 KB holes, then 900
  such requests): `-DavOS` ended the large program in 3 of 3 runs after
  609–715 requests; with the option (`-DavOS2`) 900 of 900 were served in 3
  of 3, at most 9.9 ms for one. The option changes `task_struct` and
  `struct zone` and modversions are off, hence the new release name: modules
  of one build must never load in the other. 4.4 stays without it (its
  Module.symvers is pinned).
- **Battery effective resistance (2026-11-14):** ~197 mΩ from 1-min load
  steps, ~217 mΩ at charge start (DT `bat_res` says 100).
- **RTC wake from power-off:** an alarm in `/sys/class/rtc/rtc0/wakealarm`
  (rk808-rtc on the RK817) set before `poweroff` doesn't power the R35S
  back on (2026-11-13). Unattended power-off cycles need another way
  (or hands).
- **Battery current (M3d step 2, `build/logs/power-m3d`, on battery,
  volume 10, backlight as set):** menu idle 559 mA (1008 MHz); per game
  performance / schedutil: NES 759/645, GB –/625, GBA 759/633, SNES 803/664,
  MD 779/666, PSX 821/718 mA. Missed vsyncs per 45 s with schedutil: 0–1
  for NES/GB/GBA/SNES/MD, ~420 for PSX (performance: ~30–45). The menu's
  559 mA idle is high (backlight, Wi-Fi, redraws: not yet split).
- **Menu idle discharge (M7, 2026-11-19, `t2-discharge.sh log-start`,
  backlight 60, Wi-Fi up, schedutil):** 407–425 mA (mean 423) at
  3.40–3.56 V; 22 % → clean low-battery poweroff in 91 min, ~486 mAh by
  1-min samples (FCC 2550). The 1-min sampler itself wakes the CPU
  (samples read 1200–1296 MHz).
- **Menu idle on 5.10 (M19 item 6, 2026-12-17, backlight 0, Wi-Fi up,
  60 s per variant, `build/logs/m19/idle-governors.log`):** schedutil
  359 mA (1200+ MHz 25 s of 60; the `sugov:0` kthread 5.2 s of CPU: the
  Rockchip cpufreq driver has no fast switch, every change is an I2C
  voltage write), rate_limit 40 ms 355, floor 1008 MHz 376, ondemand 334,
  interactive 321, conservative 320. The menu's pollers (muxlaunch ~7 %,
  muhotkey, muinput of a CPU) drive schedutil up; this is the "+33 mA vs
  4.4". A menu-only governor does not stick: the upstream frontend
  modules restore `device.cpu.dflt` after each turbo moment (explore,
  history, collections, tasks; `turbo_time`), and muhotkey restores what
  it saved at idle. Fix (decision 83, m19c): `muos-frontend` sets the
  menu governor (interactive on 5.10) at every return to the menu and
  writes `/run/muos/menu-governor`, which frontend patch 0018's
  `turbo_time` restores (T2: explore turbo → performance → interactive;
  NES schedutil in game, interactive after).
- **32-bit GLES on 5.10 (round 18 T3 5, 2026-12-17):** the arm32
  `libmali-bifrost-g31-g29p1-gles.so` (libmali-next) runs simple GLES
  (`t2-gbm-gles`) but GameMaker ports (gmloader, Hoopervania) crash right
  after the splash: a raise() from the driver's shader compiler (`_essl_*`
  frames, core dump decoded by hand). The libmali branch's arm32
  `g24p0-nocl-wayland-gbm` (15.7 MB, needs libwayland) deadlocks in the
  same place (all threads on futexes); `g24p0-gbm` (38 MB, GLES + GBM +
  OpenCL, `34f62629`) runs it on 5.10's g29p1 kbase (Hoopervania 64 %
  CPU, as r13p0 on 4.4). p2 has no room for 38 MB: it ships in
  `/usr/share/muos-r35s/mali32.sqfs` (xz, 18 MB), bound by
  S05muos-kernel-stack over an empty placeholder that `libmali.so.1`
  names (r13p0's arm32 member takes that path on 4.4).
- **PPSSPP pause menu and keys (round 18 T3 4):** Fn toggles PPSSPP's
  pause menu on press; its Save State key (R3) does nothing while that
  menu is open and is not queued. Fn+Start therefore leaves the menu open
  when the quit hotkey fires. An injected key press is dropped while the
  physical key is still down (the input core filters a repeated value),
  so `muos-press up:fn` releases Fn first. A 13 MB God of War state takes
  ~3 s to write (1.12.3; the .jpg first, the .ppst ~3 s later). m19c saved
  a state on Fn+Start (quit ~6 s); round 19 T3 found that too slow next to
  the other emulators, so from m19d states are manual only (L3/R3 or the
  pause menu) and Fn+Start quits in ~1 s (1.20.4: 1.5 s).
- **LEDs and rumble:** GPIO77 is the battery LED. LEDs and rumble are
  untested. (compatibility-matrix.md)
- **Power key:** `rk8xx_pwrkey` on 4.4, `rk805 pwrkey` on 5.10 (the
  RK817's, in all 49 model DTBs), event0 on the R35S with both kernels,
  `KEY_POWER`. The port board entry gives muhotkey ev0 for power; since
  frontend patch 0019 (m19e) `board_power_event_index()` finds the node by
  those names and KEY_POWER (table ev0 as fallback), so a probe order
  that moves it (clone adc-keys/rk_keys on 5.10) still works. muhotkey emits
  `POWER_SHORT`/`POWER_LONG` (400 ms) combos; `share/hotkey/sleep.json` maps
  both to sleep, as upstream. Evdev writes to a private `/dev` node inject
  real presses (`/run` is `nodev`). A long press also powers off from the
  U-Boot monitor.
- **Suspend (M2):** `/sys/power/state` offers `freeze mem disk`; no
  `mem_sleep`. The RK817 RTC (`rk808-rtc`, `/sys/class/rtc/rtc0/wakealarm`)
  and the power key wake from `mem`.
  - After `mem` the DWC2 USB host (`ff300000.usb`) does not recover: the
    dongle's LED stays off, and replugging doesn't help.
  - Fix: unload `8821cu` and unbind DWC2 before suspend, rebind after
    resume and restart the network. The dongle re-enumerates as 1a2b and
    is mode-switched again. 20/20 cycles passed.
  - `pm_test=devices` alone does not reproduce the failure.
  - Each fd a sleep script holds is inherited by the daemons it restarts.
    Close lock fds (`9>&-`), or the next sleep finds the lock taken.
  - **Sleep draw on 5.10 (M21, 2026-12-18, m21b, battery, `mem_sleep`
    deep, Wi-Fi dongle unbound as above):** one 1-h sleep woken by the RTC
    (`t2-sleep-cycle.sh 1 3600`): the RK817 coulomb counter (`charge_now`,
    µAh) fell 25.1 mAh over 3630 s, ~4 mAh of it in the 30 s awake around
    the sleep (450–530 mA, screen off, Wi-Fi up): **~21 mA asleep**, about
    5 days of sleep from a full 2500 mAh cell (upstream's default powers off
    after 600 s asleep on battery anyway). The resume restores the
    configured brightness, not a sysfs value set by hand.
- **CPU:**
  - The port caps the CPU at 1296 MHz (stock allows 1512).
  - Under load the governor read performance at 1296000 kHz.
  - M7: the DTB carries the stock Panel 0 OPPs 1368–1512 MHz (1.35/1.40 V
    entries; `rockchip,max-volt` stays 1.35 V, so the BSP's irdrop pass
    clamps the 1.40 V ones to 1.35 V, exactly as on stock dArkOSen; this
    unit: pvtm-volt-sel 2, avs 1). The kernel boots with the performance
    governor, so `muos-rc` caps at once; `muos-governor` applies Danger's
    `danger/cpu_max` (image default 1296000, 0 = highest) and `gpu_max`.
  - (phase4-bsp-foundation.md, phase4-nes-performance.md)
- **Reboot (M1):** `reboot` through init and the launcher's Reboot entry both
  run the ordered rcK (UI → input → core → runtime → storage → p3 unmount)
  and come back cleanly; p3 needs no journal recovery afterwards. Poweroff
  uses the same path (T3 since). Suspend: M2 on.

## Emulation stack facts

- **Host:** the native host is muOS `muxretro`, not RetroArch. Port patches
  0003, 0006–0012 and 0015 are in the lineage; 0013 and 0014 are
  experimental. (phase4-muxretro-integration.md, phase4-nes-performance.md)
- **gpSP's JIT** (2026-12-30): its cache must be within reach of the core's
  code; the core took any `mmap` address and fell back to the interpreter when
  another heap (64 MB malloc arenas) was in the way (2 of 12 starts). Patch
  `cores/gpsp/0001` keeps the cache inside the core's own image.
- **SDL_LockSurface in SDL 2 returns 0 for success**: 2612's code tests it the
  SDL 3 way (true = success), so the SDL2 build skipped the volume bar's icons.
- **picante8 `70ed664c` can't open carts in the old ":c:" format** (Celeste):
  held at `86236842` until MustardOS/picante8 pull request 1 is merged; test
  Celeste before taking a newer pin (`t2-pico8.sh` has only a text cart).
- **Vulkan pictures are XBGR8888 on the plane**, GL ones XRGB8888: a KMS grab
  must ask GETFB2 for the format (`muos-kmsgrab`).
- **`.local` names:** phones and computers without an own mDNS service ask from
  an ordinary port and expect a unicast answer there; `mudns` answered 5353 only.
- **NES (FCEUmm), M2 measurement:**
  - Real game, Super Mario Bros. 3 (MMC3): 59.9 fps, vsync-locked to the
    59.94 Hz panel. Core 5.9–7.1 ms per frame at 1296 MHz, under
    performance or schedutil.
  - The C47 figure (51.4 fps; 13.5 ms core + 5.6 ms present; O3/LTO
    53.6 fps) is specific to the synthetic `r35s-flight` demo ROM and
    reproduced exactly (51.6). It is not a general NES limit.
- **Measuring fps:** `MUXRETRO_PERF_CAPTURE=1` makes muxretro write
  `pickles/performance.csv` every 15 s (last 1024 frame intervals; frame,
  core and present means). Use `port/scripts/t2-nes-fps.sh`. The muxretro
  log line "Content rate window X Hz" is derived from audio and frame
  counts, not from wall time; it reads 60.10 even when slow.
- **Standalone programs (M7):** `port/scripts/t2-swapstat.sh` preloads a
  wrapper of `SDL_GL_SwapWindow`/`SDL_PumpEvents` into
  `muos-mupen64plus` (T2 hook, only with `/run/muos/perf-capture`):
  swaps/s, worst gap, ms inside the swap and, for Mupen64Plus, emulated
  VIs per second (the core pumps SDL events once per VI; 60 = full
  speed, whatever the game's own frame rate). On 5.10 its
  drmModeAtomicCommit/PageFlip hooks break libmali's Vulkan display
  surface (VK_ERROR_SURFACE_LOST_KHR ~3×/s, the swapchain is rebuilt
  and nothing shows); for Vulkan count presented frames with
  `t2-swapstat.sh flips SECS` (`t2-flipcount`: polls every plane's
  fb_id every 2 ms, any API) and keep the production preload only.
- **N64 speed (M7, 1296 MHz, from a cold boot, no input):** Donkey Kong
  64's intro (the DK Rap): libretro mupen64plus-next (GLideN64 GLES3)
  30.6 fps, core 30 ms/frame, i.e. half speed (the user's in-game save
  ran ~60: the intro is the heavy part); standalone Rice 58 VI/s
  (dips to 52–56), 29–31 swaps/s (the game draws at 30), drawn correctly;
  standalone GLideN64 (a04081a) 20–27 VI/s whatever the options
  (copies to RDRAM off: 38; FB emulation off: 33; the libretro core's
  legacy blending / no fragment depth write: 27). Mario Kart 64: Rice
  61 VI/s, standalone GLideN64 27, libretro 59.9.
- **M6 cores (synthetic, 1296 MHz):** an idle loop per system
  (`make-smoke-roms.py`) holds 60.0 fps on 2600 (core 6.7 ms), 7800
  (4.8), PCE (4.4), NGPC (6.3), WonderSwan (5.9), SG-1000 (6.2),
  Pokémon mini (6.6), DOS (5.1). Lower bounds only; real games pending.
- **BIOS:** muxretro reads the firmware list of the core's libretro
  `.info` (`share/emulator/retroarch/info`, upstream, M6) and refuses
  only its "BIOS-only" cores (gearcoleco here) when a file is missing;
  names match case-insensitively there, but the cores open the exact name
  (pcsx_rearmed never finds `SCPH5501.bin`; it wants `scph5501.bin`).
  Diagnostics → BIOS Report (port task) lists all of it.
- **Auto-assign:** an unassigned folder gets its system's coredb default
  core via `assign.json` (folder name lower-cased, " -_+" removed); the
  image post-build sets those defaults to the port's cores (M6).
- **M3c cores (1296 MHz, schedutil):** all vsync-locked at 59.9 except
  PSX (59.1). Core time per frame: GB 2.9 ms, PSX 3.6 ms (ari64 dynarec),
  GBA 4.2 ms (gpsp arm64 dynarec), MD 4.9 ms, NES 7.0 ms, SNES 9.4 ms
  (snes9x2005_plus, the tightest). pcsx_rearmed needs
  `HAVE_PHYSICAL_CDROM=0` (otherwise `cdrom.c` links without `dir_list.c`
  → `undefined symbol: dir_list_new` at load). gpsp needs `platform=arm64`
  for its dynarec (`unix` picks x86 from the host's uname). Changing the
  volume during a game drops frames (see below), so measure without
  touching the keys.
- **Level-change judder (M3b T3, `t2-level-fps.sh`):** SMB3 has no frame
  over 20 ms at rest. Changing volume or brightness in game drops frames
  (each about 33 ms, one missed vsync) for as long as the keys are
  pressed; average fps falls only 0.3–2 %.
  - Per 13.5 s of changes (about 1.5 per s): volume keys 30–70 slow
    frames, brightness keys about 33, the overlay alone (config value
    written, no script) 20–25, `bright.sh` without the overlay 0–3,
    `audio.sh`'s `wpctl` calls alone 0, `audio.sh` from a shell 9–46
    (large run-to-run variance).
  - Not the cause: GPU clock (pinned 520 MHz), `debug_mode` 2 vs 0, the
    SVG glyph decode (tiny glyphs), DDR devfreq (10 transitions per
    uptime), muhotkey's environment; nice 19, SCHED_BATCH and SCHED_IDLE
    for `audio.sh` gave no consistent gain.
  - Mechanism: while any HUD element is visible, muxretro leaves its
    video fast path and runs `lv_refr_now()` + composite every frame, and
    each value change redraws the bar. NES leaves about 6–8 ms of slack
    per frame (core 7 ms, upload 2 ms, present 9 ms incl. the vsync wait),
    so small stalls miss vsync. The scripts, `muxretro` and the overlay
    are upstream code (same on upstream's RK3326 GKD Pixel 2); not a port
    defect. A fix would be an upstream muxretro change.
  - *Fixed in M3d step 3* (muxretro patch 0001 `slow_frames` stage trace
    + `slow-frames.py`): per change, the LVGL bar cost one 22–30 ms frame
    in `present` (glyph + bar redraw through the UI render target); the
    level steps' cost was not the wpctl clients but WirePlumber's
    `node/store-stream-props` hook reacting to the sink's Props change (12
    slow frames per 14 s of `pw-cli` sets, 1 with WirePlumber stopped).
    Fixes: muxretro draws the in-game bar itself (patch 0002, video
    overlay hook, the LVGL layer stays hidden), `state.restore-props =
    false` on the sink, and `muos-volume-step`/`muos-volumed` (one Props
    write through a resident `pw-cli`). Result on NES (schedutil): vol 3–6
    frames of 20–23 ms and 0 > 25 ms per 14 s (was 46–53 up to 33 ms),
    bright 0–2 (was 10–35).
  - Port differences seen on the way, left as they are: `system/debug_mode`
    is 2 (upstream default 0; debug lines from every module go to p3), and
    the port's `r35s-bringup.json` volume/brightness combos lack
    upstream's `handle_hold` (holding a key does not repeat).
- **Frame stalls (M3d, `t2-stall.sh` + `stall-report.py`):** per-frame
  timeline from muxretro's capture against a 10 Hz sampler (CPU/DDR/GPU
  clocks, per-thread CPU, IRQs, card reads). ">25 ms" = a missed vsync;
  20–25 ms frames pair with ~13 ms ones and mostly don't show.
  - *schedutil was the main PSX cause:* the CPU sat at its 1008 MHz floor
    (scaling_min) through per-frame bursts (PELT averages them away); CTR's
    intro ran a 20/13/17/17 ms pattern, and `t2-nes-fps` read 59.09 fps
    (= 1000/16.92 ms). With `performance` (1296 MHz) the intro is clean:
    PSX cold run 540 → 152 slow frames, missed vsyncs 89 → 46.
  - *muxretro's own governor boost* (prebuilt muxretro, frontend.log
    "Governor boost"): `scaling_governor` → performance on content startup,
    on "sustained frame misses" and on state save, restored afterwards; it
    doesn't touch GPU, DDR or idle. With schedutil, volume/brightness
    presses trigger it; `muos-boost` (2 s CPU/GPU floor + idle off) acts
    sooner.
  - *DDR devfreq:* `dmc_ondemand` switches 528↔786 MHz without VOP sync
    (`failed to get vop bandwidth to dmc rate`, `rockchip-drm: devfreq is
    not set`); muOS upstream pins DDR to performance with the
    `performance` governor (`governor.sh` SYNC_*), as dArkOSen's `perfmax`
    does. The port now does the same (`muos-governor`).
  - *Card reads (cold page cache) are not the PSX cause:* the remaining
    CTR dip (~27–47 s after start, 52–58 fps with HLE) is identical warm
    and cold. With the real BIOS (scph5501) the deep dips are gone (worst
    5 s 58.5 fps, 21 missed vsyncs per 75 s vs 45 with HLE) but 20–24 ms
    jitter frames remain; core p95 17.6 ms, emulation thread only ~37%
    busy, so it waits on the GPU thread (`pcsxr-gpu`).
  - *BIOS vs HLE* (same kernel, `performance`, `t2-nes-fps` PSX 60 s,
    alternating runs): HLE 59.44 / 59.83, BIOS 59.79 / 59.85 fps, core
    6.1–6.2 ms either way: no measurable speed difference. CTR's attract loop
    dips to 54–56 fps for 5–10 s every 60–75 s (4.5 min run), with ~20
    missed vsyncs each: scene load, not system noise.
  - *Thermal:* sustained PSX at 1296 MHz levels off at 82–83 °C (M3c,
    schedutil: 64 °C). The soc zone uses `power_allocator` (trips 70/85 °C
    passive, 115 °C critical); no cooling device engaged in 4.5 min
    (CPU stayed at 1296 MHz). The margin to 85 °C is small in a warm room.
    M7 (`t2-long-play.sh --cap`, CTR mid-race from a fixed test state, 6
    min each, already warm): cap 1296 → 80–85 °C, the allocator trims to
    1248/1200 in the last minutes, min fps 59.88, 25 underrun events (20
    in the first 20 s); cap 1512 → 80–82 °C but the CPU sits at
    1008–1200 MHz the whole run (sustainable_power 750 mW), min fps 59.31,
    433 underrun events. Sustained load is thermally limited: 1512 only
    helps short bursts and costs more than it gives under a long load,
    which matches the user's CTR slowdowns at 1512 (M7 T3).
  - *dArkOSen does nothing different thermally* (ref updated to
    upstream 28f5427, 2026-11-14; live DTB vs stock Panel 0 DTB
    decompiled): the same soc/gpu thermal zones (power_allocator,
    sustainable 750 mW, trips 70/85/115 °C, CPU + GPU cooling maps), the
    same CPU voltages (1008 1175 mV, 1200 1300, 1248/1296/1368 1350,
    1416–1512 1400; L0–L3 identical, so no binning gain), PREEMPT_VOLUNTARY
    250 Hz. Boot: `max_cpufreq=1512 boot_cpufreq=1296`, then
    `/etc/cpu-settings.conf` GOV=ondemand FREQ=1296000 (scaling_max);
    games: `perfmax` = performance on CPU, GPU and DMC, as the port
    does; no GPU/DMC caps by default (`gpu-settings.conf`,
    `dmc-settings.conf` absent), no core pinning, no undervolt. Its
    stock DTB has no CPU OPP below 1008 MHz (the port adds 408). New in
    upstream: a standalone Flycast (`opt/flycastsa`, `dreamcast.sh
    standalone-Flycast`), standalone ScummVM (`opt/scummvm`), a beta BSP
    5.10 kernel (`BETA/BSP_5.10_kernel.zip`).
  - *Relative dynamic CPU power* (f·V²): 1296 MHz 100 %, 1248 96 %,
    1200 86 %, 1008 59 %. 1248 buys nothing over 1296; 1200 is the
    efficient step below the 1350 mV band.
  - *Charger:* RK817 input up to 2 A (`ac` CURRENT_MAX); charging during
    play adds heat inside the shell (many T2 runs were on the charger).
  - *M8 thermal block (summary; tables and runs in
    [archive/hardware-m8-experiments.md](archive/hardware-m8-experiments.md)):*
    the heavy systems are held by heat, not by the clock cap. DC on battery
    (8 min): stock 94.7 % speed at 79 °C; CPU −50 / GPU −25 mV (real
    vdd_arm = table −25 mV, `rockchip,evb-irdrop`) 97.0 % at 76 °C, the
    candidate for this unit (bin 0, leakage 19, pvtm-volt-sel 2; other
    units may have less margin). GPU undervolt beyond −25 mV gives Mali
    "GPU fault 0x4002" and freezes in PSP. Overclock to 1512 MHz throttles
    to 81–83 °C within ~3 min and the power allocator then cuts the GPU
    too: DC 95.6 %, PSP 12.3 vs 12.6 fps (no game overclock). Flycast
    2022 DSP off: no gain; the residual DC dips are heavy scenes. Charging
    during play is the largest heat source (DC 93.5 %, CPU down to
    408 MHz); the RK817 charge/input limits did not change it. Play heavy
    systems on battery.
  - *Wake:* muxretro was resumed before the USB/Wi-Fi bring-up: DWC2 up to
    32k IRQ/s, udevd, kworkers and the 8821cu firmware load stalled frames
    for ~3 s (max 89 ms). All device IRQs land on CPU0. With the game
    resumed after the radio is up: 5–10 slow frames, 2–6 missed vsyncs per
    wake; what's left is one 80–95 ms frame ~4 s after resume while the
    8821cu associates (`RTW_CMD_THREAD`). Moving the dwc2 IRQ to CPU3
    doesn't change it (`taskset` isn't in the image, so muxretro pinning
    was not tried). M3d step 4: pinning the Wi-Fi side (worker, wpa,
    udhcpc, `RTW_CMD_THREAD`) to CPU3 and the game to CPU0–2 removes the
    long frame (129 → 33 ms max); the dwc2 IRQ on CPU3 too adds nothing.
    The kernel is PREEMPT_VOLUNTARY: a driver busy-wait owns its CPU.
    M7 T3 (user, m7d): a libretro game (NES) is back almost at once and
    stutters briefly before it settles; the standalone N64 shows its
    last frame for ~1 s and then runs smoothly. Holding the game a little
    longer reads better than resuming into slow frames (M8).
  - *Volume/brightness (M3d; fixed later: the in-game bar and
    `muos-volumed`, above):* unchanged by the governor (vol 44–48,
    bright 22 slow frames per 14 s) and by priority (renice −10 of every
    muxretro thread, SCHED_RR 5 of the main thread: no gain or worse).
    Parts: the overlay alone ~20; `wpctl set-volume` alone 13 (2/s),
    `wpctl get-volume` 4 (4/s); during changes the audio queue drains
    (mean 45 → 24 ms, minimum 0). WirePlumber applies the volume in
    software (the ALSA `Playback Volume` doesn't change). Fixing the overlay part
    needs a muxretro source build (M3d step 2).
  - *Test artefact:* the capture writes performance.csv to p3 on muxretro's
    main thread every 15 s (one 35–45 ms frame); the report drops frames
    within 0.4 s of a dump.
- **muxretro signals:** SIGUSR1 → auto-save, then pause and write
  `/run/muos/muxretro_save_ready` (pid). SIGUSR2 → resume. Auto-save
  default `auto_save=3` (idle + quit) resumes the last state on launch.
- **Headphone jack:** ASoC control `Headphone Jack` (`amixer -c 0 cget
  iface=CARD,name='Headphone Jack'`) reads `off` with nothing plugged in.
  RK817 `Playback Path` items: OFF/SPK/HP/SPK_HP. Polarity is
  unconfirmed until headphones are inserted.
- **RK817, "playing" but silent (5.10, 2026-12-24):** `Playback Path` OFF and
  back on while a stream runs leaves the I2S clock off (0x15 = 0e, low digit
  must be f) and the gain in effect at ff (0x39/0x3a), while PipeWire, hw_ptr
  and the mixer controls look healthy; only a new PCM open ends it. So never
  switch it off under a stream, and check sound with 0x15/0x39, not hw_ptr.
  Normal: 0x31 = 0x39 = 0a. S80's `alsactl restore` gives 0x34 (-19.5 dB) on
  5.10; `DAC Playback Volume` 245 is 0a.
- **GB (Gambatte):**
  - 59.8 fps measured against 59.7275 nominal.
  - The green palette in C77 comes from `gambatte_gb_colorization=internal`,
    which is keyed on the core name `gambatte`.
  - (phase4-gb-content.md, phase4-installed-core-session.md)
- **Save state and store:**
  - Runtime state goes to `/run/muos/storage/pickles/state/<core>/…`.
  - The durable store is on p3 at `MUOS/port-saves-v1`. It holds immutable
    MUOSSAV1 bundles; HEAD holds CURRENT/PREVIOUS/NEXT, with a 32-commit
    limit and no GC.
  - (phase4-gb-state.md, phase4-save-store.md)

## Recovery facts

- **original32:**
  - The stock dArkOSen card until 2026-11-25, and the flasher station (boot
    it in slot 1 with the target card in slot 2, `/dev/mmcblk1`, and run
    `flash-card.sh darkosen`). Now it holds the public image: never write it.
  - Power off before swapping cards.
  - When booting any dArkOSen card, keep the test card out of slot 2. Otherwise it
    automounts its FAT as `/roms2`.
  - (phase4-memory-monitor.md, phase4-linux-diagnostic.md)
- **Black screen:** wait 2 minutes before powering off.
  (phase4-native-graphics.md)
- **Card guards (retired in M1):** the C01/C07 bootstrap and harness were
  locked to the test128 CID and exact capacity, and halted with
  "STOPPED - media guard" on any other card or with original32 in slot 2.
  The M1 init has no card guard. (The pre-M1 baseline image that still
  carried it was retired on 2026-11-12.)
- **Full-card images (M1):** `make-recovery-image.sh` composes them
  rootless on the host from a `device.sh capture` (consistent read:
  services quiesced, root ro, p3 unmounted, prefix hash re-checked). It
  runs e2fsck on p2 and p3 and rebuilds p3 with the same label, UUID and
  4.4-safe features (`has_journal ext_attr resize_inode dir_index filetype
  extent sparse_super large_file uninit_bg dir_nlink extra_isize`).
  The images are private: Wi-Fi PSK, SSH host key, authorized_keys.
- **Superseded:** the C89 p2-only Deck repair flow and the C82 offline
  backup (`build/phase4/offline-backup`, still kept, private).
- **Untested:** power loss or SIGKILL during any write.

## Standalone emulators (M8)

- **SDL renderer apps need vsync on KMSDRM:** without it SDL queues
  asynchronous page flips, which this 4.4 kernel refuses ("Could not
  queue pageflip: -22", nothing shown): DraStic needs `SDL_RENDER_VSYNC=1`
  (Mupen64Plus: `VerticalSync`, PPSSPP: `VSyncInterval = True`,
  YabaSanshiro: our patch calls `SDL_GL_SetSwapInterval(1)`). The
  symptom is "Could not queue pageflip: -22" in the frontend log.
- **Core lists (M8e):** the image's coredb marks every libretro entry by
  what is installed (installed = shown, missing = "extra", hidden unless
  Advanced -> Extra Cores; `coredb-governors.py` until v2.0.0, 2612's
  manifests and `core-manifests.py` since); upstream marked
  installed cores extra and missing ones not (Saturn offered only the
  missing Yabadabadoo).
- **Input:** SDL sees one pad, the virtual `muOS-Keys` (b0 B, b1 A, b2 X,
  b3 Y, b4/b5 L1/R1, b6/b7 L2/R2, b8 select, b9 start, b10 Fn, b11/b12
  L3/R3, hat d-pad, axes 0–3); the physical node is grabbed by muinput.
  muOS's label mapping (gamecontrollerdb `retro.txt`) matches dArkOSen's
  PPSSPP controls (Cross = B). Fn reaches PPSSPP as NKCODE_BACK (its
  pause menu), so an "Exit App" chord with Fn never fires: Fn+Start is a
  muhotkey combo (`QUIT_STANDALONE`) that SIGTERMs PPSSPPSDL.
- **muxretro core options:** `pickles/coreopt/core/<core>.ini`, section
  `[options]`, `key=value` without spaces (mini trims the key only).

- **PSP before DavPSP (the default since v1.3.2, emulator-survey; summary,
  details in
  [archive/hardware-m8-experiments.md](archive/hardware-m8-experiments.md)):**
  CPU-bound and thermally limited. God of War CoO: v1.12.3 is ~17 % faster
  than v1.20.4 at a fixed clock; FrameSkip 1 roughly doubles the emulated
  rate (~31 emulated fps = full speed for its 30 Hz). Buffered rendering
  (`RenderingMode` 1) is needed for the sky and post-processing (~8 %
  cost). States of the two versions are not compatible. Compare settings
  at a fixed cap: unpinned runs are dominated by heat.
- **PPSSPP v1.12.3 quirks:** `--state=` makes it die with SIGBUS (load
  with L3 instead); with the root remounted rw and 100 % full it died with
  SIGBUS at start until a reboot (seen once, cause not isolated).
- **DraStic (advanced, M8 T3 6):** trngaje's advanced_drastic hook
  (LD_PRELOAD `libadvdrastic.so`, the dArkOS build; upstream muOS's
  "drastic-trngaje") on the same r2.5.2.2 binary: layouts from
  `resources/bg/640x480/layout.json` (index 8 "vh_s0" = top screen 480x360
  at the top left, touch screen 160x120 at the bottom right), stored as
  `layout_index` in drastic.cfg (settings.json "mode" is not the layout);
  `enable_autosavestate` writes slot 10 on exit and on SIGTERM (~0.5 s for
  NSMB) and loads it on start; no SDL cursor plane (the plain DraStic
  showed a black cursor at the top left). Plain DraStic:
  catches SIGTERM but does not quit (Fn+Start: SIGKILL after
  2 s, as dArkOSen's killer_daemon); SIGINT ignored; SIGHUP kills it
  (rc 129). Its frame timer resyncs after SIGSTOP/SIGCONT (sleep). Codes
  in drastic.cfg: 1024 + button, 1088 + SDL hat value, 1152/1216 + axis
  (+/−). NSMB ~80 % of one core, full speed.
  The hook's HOT_QUIT is Fn+Start: it saves and quits by itself (~1 s);
  a SIGTERM during that save deadlocks it ("Can't savestate, busy saving
  old one", M8c T3 5), so muos-standalone-quit only waits for DraStic.
  Stylus: TOUCH_CURSOR on the right stick (1154/1218 a2, 1155/1219 a3).
- **Dreamcast before DavCast (the default since v1.3.3, emulator-survey;
  summary, details in the archive):** libretro/flycast
  (parallel_dc fork) never shows a frame; Flycast v2.7 waits for the GPU
  (slow motion in heavy fights). The default until v1.3.2 was the libretro
  Flycast of April 2022 (`flycast2022`, dArkOSen's choice) at 640x480 internal,
  `reicast_framerate=normal`, muxretro's Speed Limiter on (audio
  backpressure; without it the threaded core races ahead). Threaded
  rendering off hangs that core. Heavy attract scenes stay at ~86 %.
- **Saturn before YabaSanshiro-pirry (the default since v1.3.2,
  emulator-survey; summary, details in the archive):** YabaSanshiro libretro
  ~21 fps in Sonic R; the standalone (dArkOS retro_arena build + the
  port's patches: vblank flips, nanovg fix, SCSP deadline) 20–25 of 60
  emulated fps, limited by the real-time sound thread (68K + SCSP). Needs
  `-r 3`; reads an EmulationStation input.cfg; quits on SIGTERM (~1 s).
- **Wake in a game (M8 T3 5, `t2-wake-frames.sh`):** with Wi-Fi deferred,
  the slow frames after a wake all land in the first ~2.8 s, nearly all in
  the page flip (up to 75–238 ms), at the ~0.55 s rhythm of the slot-2
  card's init retries. Cause (m8b T3 round, sysrq-l backtraces with
  T2_WAKE_STACKS, per-thread CPU with T2_WAKE_SAMPLE): the resume rescan of
  slot 2 (a card that holds DAT0 busy, see the slot-2 problem) runs on a
  CPU0 kworker that busy-waits in dw_mmc (`dw_mci_wait_while_busy` and the
  CMD_START poll, 500 ms each per clock update): ~1.3 s of CPU in 3 s, and
  the other CPU0 work items, the DRM atomic commits of flips issued from
  CPU0, wait behind it. Vblanks stay regular. Kernel patch 0010 makes the
  set_ios clock updates sleep (kworker ~0.4 s); muos-suspend resumes the
  game on CPU1-3 while Wi-Fi is deferred (all four after 5 s): 2–4 frames
  of 21–27 ms per wake, no hold (the 3 s hold of m8b is gone, default 0).
- **Dongle back during the game (v1.3.1.1, `muos-game-wake`):** bound 1 s
  after the wake (it only enumerates and settles at first), the game on
  CPU0-2 from 3.5 s on, the network start and the Bluetooth services
  (dbus-daemon, bluetoothd, wireplumber) on CPU3. With a headset, NES,
  10 s asleep: sound on it ~8 s after the wake (~11 s after 100 s asleep),
  Wi-Fi ready at 10-14 s, 4/4/0 slow frames in 32 s (max 42 ms; dongle
  off: 2 and 1, max 47 ms). What did not work: the services left on every
  CPU (8-12 slow frames, clustered at 5-7 s: dbus-daemon 0.36 s of CPU);
  the game off CPU3 only at 5.5 s (10-15). First version (bound at 6 s,
  4 s settle, fixed waits): sound after ~20 s. PS1 (CTR) measured with
  that one only, heavy systems (PSP, N64, DC) not at all.
- **Bluetooth after a sleep (v1.3.1.1):** the dongle loses power, so a
  headset disconnects and soon stops looking for the console: the console
  must call it (`/run/muos/bt_return`, S75bluetooth.sh). WirePlumber saves
  mute per device (`default-routes`): the sleep's mute, saved as the
  adapter left, brought the headset back silent; muos-suspend unmutes it
  before the unbind. A headset that returns before bt_monitor.sh listens
  is routed by S75bluetooth.sh.

## PortMaster and ports (M11)

- **Package:** PortMaster's own muOS variant (`muos.portmaster.zip`,
  PortMaster-GUI 2026.11.17-0700, internal version 2026.06.23-0015)
  runs unmodified: it detects muOS by `/opt/muos/config/system/version`
  and the board by `/opt/muos/device/config/board/name` (`rk-r35s-p0`),
  640x480, 2 sticks, aarch64 only. Tools in `/mnt/mmc/MUOS`, ports in
  `/mnt/mmc/ports`, scripts in `/mnt/mmc/ROMS/Ports` (or the slot-2 card
  when mounted at `/mnt/sdcard`, unless `config/muos_mmc_master_race.txt`).
  harbourmaster deletes `pylibs.zip` after unpacking it.
- **Needs from the OS:** Python 3 with ctypes/ssl/zlib/bz2/lzma/expat;
  pySDL2 on `/usr/lib` SDL2 (`PYSDL2_DLL_PATH`), SDL2_image with JPEG
  (the GUI's `no-image.jpg`), SDL2_mixer OGG (stb), `tar` that unpacks
  `.tar.xz` (busybox SEAMLESS_XZ), `/opt/muos/script/var/func.sh`
  (GET_VAR), `/usr/lib/gamecontrollerdb.txt` with the pad under the name
  "Deeplay-keys", `/roms/ports/PortMaster/control.txt` (the ports'
  fallback path), `/dev/uinput` (gptokeyb).
- **Runtimes:** every aarch64 runtime checked (mono, dotnet, zulu JDK/JRE,
  weston_pkg, frt/godot, gmtoolkit, renpy, pyxel) is a **zlib** squashfs;
  the kernel has loop + squashfs (zlib only) built in. Ports mount them
  on `/root/<name>` and unmount at their own end.
- **Ports index (2026-11-26):** 1518 ports; 933 aarch64-only, 204
  armhf-only (no 32-bit userland: unsupported), 663 ready to run.
- **Quit:** PortMaster's gptokeyb quits on hotkey (guide = Fn) + Start
  itself by killing processes whose command line matches the port's
  binary (a test SSH command line containing that name dies with it).
  Some games ignore SIGTERM (SDL Sopwith): the session's whole process
  group must be ended (muos-standalone-quit, then SIGKILL).
- **Locale (v1.2.1):** pugwash takes the first of LANG, LANGUAGE,
  LC_ALL, LC_MESSAGES as its language variable, but its Choose Language
  screen reads `LANG` itself: with muos-frontend's `LC_ALL` alone it
  raised KeyError. `muos-portmaster` exports `LANG=C.UTF-8` (no
  PortMaster language: its default stays en_US).
- **Exit:** every pugwash quit ends in a segfault after SDL's "Could not
  restore CRTC" (rc 0 from PortMaster.sh, the menu returns, audio
  intact): harmless, at SDL/libmali teardown.
- **Scrappy's artwork size (v1.2.1):** its templates write full-screen
  640x480 box art; muOS fits box art into the screen minus header,
  footer and padding unless Configuration → Customisation → Content Box
  Art is Fullscreen + Behind/Front (muxshare.c
  `resolve_box_art_geometry`): with the default (Behind) it shows about
  80 % size, centred. Upstream behaviour, not the port's.
- **libretro ports** (2048 and others) call `/usr/bin/retroarch -L CORE`:
  the port's shim runs muxretro (`--no-content` when no file is given).
- **Pad mapping (v1.1.1 T3):** the gamecontrollerdb store
  (`share/info/gamecontrollerdb/retro|modern.txt`) holds a muOS-Keys line
  only after an Input Remap; without one, SDL's own evdev mapping puts
  `a` on BTN_SOUTH (the bottom button, labelled B): A and B swapped in
  ports, PortMaster, the official PICO-8, PPSSPP and Flycast on a fresh
  card (the bench had a remap line). As upstream SETUP_SDL_ENVIRONMENT,
  `sdl_map_line` falls back to the generated `board/sdl_map` (`a:b1` =
  BTN_EAST, the physical A).
- **Cursor:** SDL2's KMSDRM backend shows its default arrow on the VOP
  cursor plane (win2-0, 64x64 at 0,0; `/sys/kernel/debug/dri/0/summary`)
  in any SDL program that does not hide it (PortMaster's GUI, Godot frt,
  doukutsu-rs). Upstream preloads `libmucursor.so` (SDL_ShowCursor(0)),
  which misses SDL loaded through ctypes; SDL2 patch 0004 creates no
  default cursor unless `SDL_KMSDRM_DEFAULT_CURSOR=1`.
- **Level bar:** `muos-levelbar.so` (port/utils, `build-levelbar.sh`),
  preloaded by muos-frontend into ports, applications and the official
  PICO-8 and by the standalone emulators' launchers (DraStic: after its
  hook, which draws the screens at the present), shows muxretro's in-game
  bar for 1.5 s + 200 ms fade after
  `config/settings/general/{volume,brightness}` change (checked every
  100 ms at the frame swap). `muxretro --level-assets /run/muos/levelbar`
  (patch 0005; ~0.1 s, run in the background at each such launch) writes
  the active theme's bar with the in-game bar's own code (patch 0002:
  panel, 2 px border, recoloured glyph; RGBA per kind and glyph level,
  `levelbar.conf` with the theme size, panel, progress bar and colours).
  Drawn with a GLES2 program (textured/coloured quads, blending; every GL
  state it changes saved and restored, VAO 0 and sampler 0 on GLES3,
  resources per EGL context) at SDL_GL_SwapWindow/eglSwapBuffers, or SDL
  textures and blended fills at SDL_RenderPresent (logical size switched
  off meanwhile: it clips to the game's viewport); a plain panel without
  the files. Rounded as the menu's LVGL bar (v1.1.1 T3 round 3): panel
  BAR_RADIUS with its 2 px border, track and indicator
  BAR_PROGRESS_RADIUS (clamped to half the short side), anti-aliased
  coverage; the indicator is the full-width fill image in three slices
  (caps + stretched middle column; narrower than both caps, its left
  part, as LVGL masks it with the track's shape) in muxretro and
  muos-levelbar.so alike (`track.rgba`, `fill.rgba`, `radius` in
  levelbar.conf).
- **Quit fade (N64, v1.1.1 T3):** Mupen64Plus's own Fn+Start mapping
  (CoreEvents Joy Mapping Stop) took its picture off the screen (VOP win1
  scanout address 0) ~40 ms before muos-standalone-quit started the
  backlight fade, so the fade ran on black. The mapping is off;
  muos-standalone-quit fades, then sends SIGTERM (SDL quit → the same
  Stop with the autosave of core patch 0001). `t2-quit-fade.sh` samples
  the backlight and the scanout address through the quit. Godot frt and
  pysdl2 (ctypes) look SDL/EGL up with dlsym on a dlopen handle: the
  library exports dlsym (an aarch64 trampoline tail-jumps to libc's, so
  dlsym(RTLD_NEXT) keeps its caller) and returns its wrappers for the
  three swap functions; SDL's own EGL swap is skipped inside an SDL
  wrapper. One process can hold two libraries with the same names (an
  SDL3 on top of SDL2, issue #16): each library has its own wrapper and real
  function; with one shared slot SDL2 got SDL3's window and showed nothing. A
  program whose SDL2 is loaded RTLD_LOCAL by an addon linked to it (Node.js: the
  pmjs engine, issue #16) has no real function after the bar in the global scope:
  it is taken from the loaded library by name, or no frame would be shown. Drawn only when the program presents (Sopwith's title screen
  and PortMaster's menu redraw on input only). T2 hooks:
  `/run/muos/levelbar-grab` (next frame to `levelbar-grab.ppm`),
  `/run/muos/levelbar-debug` (swaps/s to `levelbar-debug.log`).
- **T2 (2026-11-26, m11a/m11b):** install from the network in 6 s
  (39.8 MB); SDL Sopwith and TurboTableTennis (Godot 3.5.2 frt, GLES 3.0 on
  Mali-G31, runtime squashfs) ran and quit back to the menu in 1–4 s.

### armhf userland (M20, 2026-11-29)

- The kernel has CONFIG_COMPAT: 32-bit ARM processes run. A second
  Buildroot (build-armhf.sh, glibc 2.41) gives /usr/lib32 (68 libraries,
  58 MB with the 30 MB arm32 libmali of the same Hardkernel r13p0 zip),
  /lib/ld-linux-armhf.so.3 (PortMaster's DEVICE_HAS_ARMHF test) and an
  armhf-only /etc/ld.so.cache (the aarch64 loader ignores its entries).
- T2: an armhf SDL2 program gets KMSDRM, "Mali-G31 / OpenGL ES 3.2
  v1.r13p0" (4.4; 5.10 uses the arm32 g24p0, "32-bit GLES on 5.10") and
  PipeWire audio once the armhf PipeWire client looks for
  its SPA plugins in /usr/lib32 (patch in port/patches/armhf).

## PICO-8 (M12)

- **Cores:** Picante8 (MustardOS, muOS's default) and FAKE-08 run carts
  (`.p8`, `.p8.png`) at 60.0 fps on schedutil (1296 MHz), core 3.3–3.9 ms
  a frame (T2 2026-11-26, FAKE-08's `ld45.p8` and its `cartparsetest.p8.png`).
- **Official PICO-8 0.2.7 (Raspberry Pi build, the user's):** `pico8_64`
  needs only `libSDL2-2.0.so.0`, libm, libc (libcurl built in, `use_wget 0`
  by default). On the bench: fullscreen 640x480, GLES2 renderer, PipeWire
  audio, `Controller 0: muOS-Keys`; ~33 % CPU in `ld45.p8`; SIGTERM quits
  it in ~1 s. Options as dArkOSen's pico8.sh: `-home` (MUOS/save/pico8,
  where muOS keeps favourites/bbs), `-root_path`, `-joystick 0`,
  `-windowed 0`, `-pixel_perfect 1`; `sdl_controllers.txt` in the home.
  Splore opens (splore_init); BBS downloads unverified at T2.
- **Buttons:** O is PICO-8's primary (confirm/jump) and X the secondary.
  Picante8 maps RetroPad A (the physical A) to O, the official PICO-8 maps
  SDL `a` to O (with the board mapping: the physical A); upstream FAKE-08
  maps B to O, patched to A (`port/patches/cores/fake08`).
- **BusyBox wget has no HTTPS:** GNU wget (Buildroot, OpenSSL) replaces it
  (M12), for PICO-8's `use_wget 1` and port scripts.
