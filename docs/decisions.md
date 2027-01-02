# Decisions

Answered decisions, numbered in the order they were asked. Open ones are
in [STATUS.md](STATUS.md) "Decisions for the user". A later decision
overrides an earlier one where they conflict (noted inline).

## 2026-11-14

1. Name: "muOS for R36S/R35S (unofficial port)". Superseded 2026-11-25
   (34): "MustardOS for R36S/R35S (unofficial port)", following
   muos.dev/press.
2. Mali: (a) ask Hardkernel for the r13p0 terms (sent 2026-11-14,
   follow-up later; no answer). Superseded for the public image by 35.
3. Boot payloads from rkbin (done, M4d).
4. GPL source on GitHub.
5. Public root password `root` (as upstream).
6. SFTP jail before the final public build (done, M4g).
7. Unported web services hidden.
8. Public p3 empty.

## 2026-11-17

9. shellcheck download allowed (done).
10. The R35S has no rumble motor: keep the option, detect the motor, show
    "Unavailable" without one (done).
11. No public-image test yet (superseded by the rc1 plan, M9).

## 2026-11-18 (recommendations accepted)

12. Upstream themes in the developer image now, in the public image after
    the MustardOS team answers (answered 2026-11-25: allowed, see 34).
13. CPU 1512 MHz as an opt-in, off by default (M7).
14. Bluetooth, PortMaster, standalone emulators after v1.0 (exceptions:
    19, 20, 23).
15. Spare card in slot 2 (it fails there; swap test closed it, M8).
16. `root=` by the slot-1 device with the clean U-Boot in M8 (done).

## 2026-11-19

17. p2 grown to 1 GiB in the M8 card layout, then ScummVM and the CJK
    fonts (done).
18. The user provides game dumps: after every T3 check `port/roms/` on the
    PC and use any ROM of a not yet tested system for its core's T2.
19. Standalone Mupen64Plus for N64 in M7 (exception to 14).
20. Dreamcast, PSP, NDS and Saturn (lowest priority) in v1.0; Atari 5200,
    Virtual Boy, Jaguar, Jaguar CD and CD-i out of v1.0.
21. Sega CD and PC Engine CD BIOS provided in `port/roms/bios`.
22. N64 defaults to "Mupen64Plus - Standalone - Rice" (done).

## 2026-11-20

23. The emulator with the most FPS for every system, closed source
    allowed (PSP v1.12.3, NDS DraStic, DC Flycast 2022 + v2.7 standalone).
24. DC/Saturn BIOS provided.
25. Layout session (done: m8b flashed, p3 restored).
26. Slot-2 swap test: the spare card may be erased (done).
27. DraStic and every other closed component stay in the developer and
    the public image. Its condition "published only after explicit
    licence answers" is replaced by 35 (2026-11-25).

## 2026-11-21 / 2026-11-22

28. Undervolt as an opt-in, stock voltages by default: a row in
    Configuração → Configurações perigosas below "Máximo do processador"
    (done, m9a). Manual CPU/GPU values in two rows below it, 25 mV steps,
    16 DTBs in the image (done, m9b).
29. The ScummVM standalone is the SCUMMVM default (done, m9a).
30. Keep the Flycast v2.7 standalone in the DC list.
31. OpenCC allowed (`build/tools/opencc-venv`): Traditional Chinese
    overlay (done).

## 2026-11-23

32. (a) GitHub repository plus the full source bundle as v1.0 release
    assets.

## 2026-11-25

33. Public repository: https://github.com/laurorual/MustardOS-R36S-port
    (updates: `/etc/muos-update.conf`, docs and scripts point there).
    Release assets include NAME.p2.img.gz and NAME.p2.img.sha256 (public
    builds make them) next to the card image and the source bundle.
34. MustardOS team answer (permission): the port and the bundled themes
    are allowed if the port follows https://muos.dev/press (the name
    "MustardOS", short form "muOS"; never "Mustard OS", "MUOS" or "Muos";
    logos unmodified; assets under CC BY-NC 4.0) and states very clearly
    that the MustardOS team does not support devices outside their list:
    all support is the port's (its GitHub). Project name: "MustardOS for
    R36S/R35S (unofficial port)".
35. The public image is **complete**: the user only writes the card.
    Closed components without an answer (Mali r13p0 userspace, DraStic,
    steward-fu's 640x480 DraStic layouts) are **bundled**, following
    community practice (dArkOS/ArkOS do the same), with credits and the
    known licence or terms in THIRD-PARTY.txt. A removal request from an
    author is honoured. Layouts by other authors (the other resolutions of
    drastic_layout) are not shipped.
36. Plan B, ready but not used: `prepare-image.sh` on the PC downloads a
    component from its official source, checks the SHA256 and injects it
    into the image before flashing. No download on first boot.
37. Priority from 2026-11-25: licences and publication come first in every
    session, v1.0 polish after them.
38. Bluetooth firmware (rtl8821c) is left out of the public image.
    (Superseded by 59 for v1.1.3: Bluetooth is a P1 feature, so the public
    image ships the unmodified, redistributable files; the agent's
    reading, 2026-11-30; confirmed by the user the same day: decision 68.)
39. Commit e-mail: the history is rewritten to the GitHub no-reply
    address `755915+laurorual@users.noreply.github.com` (2026-11-25,
    fast-export/fast-import, trees unchanged; local repo config uses it);
    the user force-pushes it.
40. AGENTS.md and CLAUDE.md are not in the public repository (removed by
    the user on GitHub); they stay local, ignored by Git.
41. rc builds are published as GitHub pre-releases after their T3,
    v1.0.0 as a normal release (auto-update reads `releases/latest`).
42. (rc1 T3, 2026-11-25) A fresh card starts in English at 50 % volume.
    The boot screen follows the press kit: MustardOS's own boot screen
    (badge as supplied) with the port's "R36S / R35S" and "unofficial
    port" text below.

43. (2026-11-25) Other R36S variants after v1.0: the dArkOSen DTBs of
    the same resolution (640x480) in a folder of the image, and a basic
    selector in the card's root (Windows, Linux, macOS) that puts the
    chosen DTB in place of the system's, like dArkOSen. README: untested
    by the port, feedback wanted.
44. (2026-11-25) Other Wi-Fi dongles after v1.0, with dArkOSen as the
    reference (no guessing: the port can't test them). README: untested,
    feedback wanted.
45. (2026-11-25) MustardOS updates: v1.0 stays on 2606.0 Andromeda, the
    latest official release (parity); the next official release is
    ported after v1.0 (upstream main is unreleased work, 81 frontend + 90
    internal commits on 2026-11-25).
46. (2026-11-25, rc2 T3 ok) test128 is wiped by the user and becomes an
    ext4 slot-2 test card; the public rc2 goes on the old original32
    card in slot 1 (no developer access while it runs). test128 returns
    to a developer image later by `flash-card.sh` + `card-p3.sh restore`.

## 2026-11-26

47. (2026-11-26) Hardkernel's forum answer (it gets the drivers from
    Rockchip and can't speak to redistribution) changes nothing: the
    publication strategy stays (Mali userspace shipped unmodified as
    community practice, LICENSING.md).
48. (2026-11-26) Versions: the next release is v1.1.1 (PortMaster from
    M11 and Pico-8 from M12, one build, one T3); the minor number goes
    up (v1.2.0) only for a big change. The user tests M11 and M12
    together.
49. (2026-11-27) Updates over Wi-Fi are manual from v1.1.1: Task Toolkit
    → "Check for Online Update" (below "Install Firmware Update") shows
    the newer version and asks before downloading (with progress) and
    before installing; nothing is downloaded in the background. Every
    new menu entry is translated into all MustardOS languages.
50. (2026-11-27) The next version's priority is MustardOS's First Boot
    (muos.dev/installation/first-steps: Date and Time, Language,
    Profiles, Input Tester, Shutdown, Install), with Install asking how
    to format the games card (exFAT recommended, FAT32, EXT4): a user on
    Windows could not copy games to the ext4 p3. M13; the MustardOS next
    release moves to M14.
51. (2026-11-27) The games storage stays one partition (p3) as on
    upstream's SD1, whatever the format (no separate ext4 partition for
    the port's state). Links the port needs on p3 (time zone, DraStic,
    PPSSPP, ScummVM) must work on exFAT/FAT32; the power-loss risk of
    exFAT is accepted and stated in the README.

52. (2026-11-27) M13: the selected model's DTB stays switched in S89
    (no U-Boot change for now). The M13 flash tests run on original32
    (wiped, the developer image in slot 1); test128 keeps m12f, so no p3
    backup/restore. The M13 release is v1.1.2 (not v1.2.0).
53. (2026-11-28) v1.1.2 T3 round 2 ok: publish v1.1.2. pirry's
    YabaSanshiro (Saturn) goes into v1.1.3, built from its source. Other
    standalone builds and emulators (also for systems the port lacks)
    are collected in docs/emulator-survey.md to decide later what to
    implement.

54. (2026-11-28) New priorities for the whole plan (roadmap.md): P1
    upstream parity with the current stable MustardOS (2606.0
    Andromeda; docs/upstream-gap.md), easiest items first; P2 the
    GPU/kernel base (5.10 vs mainline + Panfrost, the larger gain in
    performance or compatibility first); P3 standalone emulators
    upstream doesn't have (pirry's YabaSanshiro moves there). A new
    stable MustardOS release interrupts the plan: port it first, then
    resume. As many features as possible before each T3 round. Lifts
    decision 7 (the web services are P1 items now).
55. (2026-11-28) Large optional content (cores beyond the defaults, game
    data, soundfonts, big applications) goes to p3 (a pack store: the
    upstream Core Management screen online, Archive Manager offline),
    since p2 (1 GiB, ~116 MB free after M16 batch 2) can't grow through
    updates.
56. (2026-11-28) Core Management downloads upstream's own signed aarch64
    cores (MustardOS/extra releases, 197 cores; glibc 2.33 at most, the
    port has 2.41) into p3, unmodified: the user downloads them from
    MustardOS as PortMaster from its project; the port does not
    redistribute them. A courtesy note to the MustardOS team is
    recommended (decision 34).
57. (2026-11-29) The M14–M18 release is **v1.1.3**, not v1.2.0 (the
    candidate is rebuilt under that name).
58. (2026-11-29) v1.1.3 ships only the emulators upstream 2606.0 has plus
    the ones the port already added; no new ones. Any of them with a newer
    version gets updated (performance pins of the heavy systems stay).
59. (2026-11-29) The user's Wi-Fi dongle (0bda:c820, RTL8821CU) is also
    Bluetooth: Bluetooth becomes a P1 item on that dongle (no second
    device, the USB-C port stays as it is).
60. (2026-11-29) The upstream quit shortcuts of mReader (Select) and Pyxel
    (R2+Select+B) stay next to Fn+Start.
61. (2026-11-29) v1.1.3 adds the armhf (32-bit) userland PortMaster's
    armhf-only ports need.
62. (2026-11-29) Every upstream function the final comparison
    (upstream-gap.md) lists as missing gets implemented in v1.1.3.
63. (2026-11-29) Bundled cores newer than upstream's build must never
    show "update" in Core Management.
64. (2026-11-29) Emulators pinned for performance keep their version; the
    others are updated when the update does not cost performance.
65. (2026-11-29) The never-tested functions get tested as far as
    possible (T2, the rest in a T3 round).
66. (2026-11-29) Settings for hardware the R35S/R36S lacks stay in the
    menu, shown unavailable like the Wi-Fi rows without the dongle.
    Direct Link is implemented and shown even before a second console is
    available for its test.
67. (2026-11-29) p2 may grow if a larger p2 helps the build (a partition
    change: done with the user present, recovery image matching).
68. (2026-11-30) The public image keeps the unmodified Realtek Bluetooth
    firmware (rtl_bt; LICENSING "permitted"), replacing decision 38's
    "no" for it: Bluetooth would not work for users otherwise.
69. (2026-11-30) The rg351v clone models (the user's second R36S is
    one) are the next milestone after v1.1.3, before P2 resumes, with that
    clone as the T3 unit.
70. (2026-11-30) The clone's test card is original32 with a developer
    image (SSH: T2 on the clone with the Wi-Fi dongle moved to it); the
    clone's stock card stays untouched (read-only copy only).
71. (2026-12-01) The standalone N64 buttons stay as upstream muOS maps
    them (N64 A = the bottom button B, N64 B = Y, C-Right = A; also
    dArkOSen's and mupen64plus-next's layout).
72. (2026-12-01) The README describes only the latest build (tested and
    experimental, simple); the Portuguese texts of the README and of each
    release live in their own documents (`docs/README.pt-BR.md`,
    `docs/releases/<version>.pt-BR.md`), linked.
73. (2026-12-01) Before publishing v1.2.0: a last look at the clone's
    centre LED, with arkos4clone (MIT) as a reference besides dArkOSen.
74. (2026-12-02) Threaded core run beyond GBA/PSX: adaptive (option B):
    an allowlist of software cores without libco starts on one thread and
    muxretro moves the core to its run thread when a colour shader is live
    or vsyncs are missed (dArkOSen threads every core's video instead).
75. (2026-12-02) The hotfix after v1.2.0 (Scrappy, libgomp, the threaded
    run) is v1.2.0.1, not v1.2.1: a fourth number for a hotfix.
76. (2026-12-02) Replaces 75 for this release: published as **v1.2.1**.
    The online updater of v1.2.0 and earlier reads three numbers (v1.2.0.1
    = v1.2.0, "up to date"); `muos-update` from v1.2.1 orders a fourth
    number, so later hotfixes can use it.
77. (2026-12-16) P2 goes to the dArkOSen 5.10 BSP kernel (DavOS-5.10)
    with Vulkan: djparentx's coming DavOS release brings features the port
    will take, and part of them needs 5.10 and Vulkan. M19 continues as the
    5.10 integration (trial, measurements, delivery beside 4.4); the
    ROCKNIX/Panfrost measurement is no longer a precondition.
78. (2026-12-16) Bench: only the R35S (Panel 0) from now on; the clone unit
    is no longer available. Clone models get DTB-level checks only.
79. (2026-12-16) Delivery of 5.10: once its T3 is all OK, DavOS-5.10
    becomes the default kernel of the port and 4.4 an option (not an
    opt-in 5.10 beside 4.4). M19 item 5 and M21 follow this.

80. (2026-12-17) After 5.10 (M19/M21): evaluate Panfrost, or any other GPU
    driver with potential for more GPU performance, against the current
    Mali blob (g29p1) by measurement; switch only if the tests show an
    advantage (M24 in the roadmap).

81. (2026-12-17) Kernel 4.4 stays as a switchable option (Switch Kernel
    task) but its support is discontinued: no new work or GPU-driver tests
    on 4.4; all optimisation targets 5.10 (M24 tests run on 5.10 only).
    2026-12-18: confirmed; 4.4 will be dropped in favour of 5.10, so no
    4.4 comparisons either (M21's sleep draw is measured on 5.10 only).

82. (2026-12-17) P3: keep the standalone emulators the port already has;
    no new survey items for now. DavOS (formerly dArkOSen) will soon
    release emulators written for the R36S: porting those to the port comes
    first once they are out; other emulators are considered after that.

83. (2026-12-17) Menu governor on 5.10: option B, the menu alone runs
    interactive (frontend patch 0018 + `muos-frontend` menu_governor);
    content without a governor of its own keeps the device default
    (schedutil). 4.4 keeps the device default in the menu.

84. (2026-12-17) libmali stays (Panfrost round 1 brought no advantage).
    Mesa 25.x is left to the agent's judgement: not tested now (no gain
    expected that closes the −18 % GLES gap or beats libmali's Vulkan on
    the G31, and its LLVM/libclc build costs several GB); revisit if DavOS
    or another RK3326 system shows better numbers with it.

85. (2026-12-17, round 19 T3) PSP: no save state on Fn+Start and no
    auto-load at start (m19c's ~6 s dark quit was too slow next to the
    other emulators); states are manual (L3/R3, PPSSPP's pause menu).
    Fn+Start quits in ~1 s from m19d.

86. (2026-12-17) p2 space: the agent's choice. m19d packs the image's
    libretro cores and standalone emulators into gzip squashfs files
    (`core.sqfs`, `emulator.sqfs`) mounted at boot on both kernels.

87. (2026-12-19, issue #1) Consoles without a Menu/Fn button get options
    in Settings that stand in for Fn: holding Select first (preferred
    over L3, which games use), possibly other combinations. In the next
    release. Same day: phone USB tethering gets tested (issue #2).
88. (2026-12-19, issue #4 / PR #5 by BrunoNRS) Wi-Fi power save stays on
    by default but is off by default for the RTL8821CU that comes up as
    0bda:c811 (it drops off USB with it on); Connectivity → Network
    Settings gets a Power Saving row to change it. The c811 joins the
    warm-reboot reset. The port's commits credit him (Co-authored-by).
    Same day: Wired Network is dimmed and closed while no wired interface
    is plugged in, Bluetooth likewise while its stack is not ready, and
    Bluetooth moves right below Wi-Fi Network.

89. (2026-12-21, issue #3) Fixes for a single reporter's test go out as a
    test package, not a release: a zip with a `MUOS/init/*.sh` that
    bind-mounts the fixed files (User Init Scripts, Advanced), attached to
    the issue after T2; deleting the script reverts it. For #3 it follows
    the reporter's Power Saving result.

90. (2026-12-22) Faster boot goes into the roadmap ("Other tracks",
    measurement first, then userspace, kernel, U-Boot items), not
    prioritized now. PaperPlaneOS is recorded as a mainline reference
    (Kernel base); it doesn't support Panel 0 or the clones.

91. (2026-12-22) DavPSP becomes the PSP default (ext-davpsp; decision 23's
    rule: the fastest emulator). Both PPSSPP builds stay as options; S91
    moves only the PSP folder's own assignment if it is still the old
    default (per-game choices stay). Its trial-root T2 and the user's T3
    come first.

92. (2026-12-22) Weekly check of djparentx's GitHub (and the dArkOSen-updates
    index) for new emulators to port; AGENTS.md "djparentx Watch", last
    check in STATUS. Ended by 101.

93. (2026-12-23) v1.3.2 waits until it is more substantial. Order of work
    for it: YabaSanshiro-pirry (Saturn), DavStation (PS1), then the
    Mupen64Plus A/B with dArkOSen's build flags.

94. (2026-12-23, round 26) djparentx is not asked to publish the sources of
    the private emulators (DavCast v1.0.0); the weekly watch goes on.
    Flycast 2022 stays the Dreamcast default for now. Dreamcast face
    buttons follow the real pad's positions in every emulator (A bottom,
    B right, X left, Y top).

95. (2026-12-23) Order for the rest of v1.3.2: DSperate against DraStic,
    arqN64 against Mupen64Plus, arqGBA against gpsp/mGBA, each measured on
    the same games; only what is better, or useful as an option, goes in.
    Then the release. arqPSX waits for the version after. The arq* cores
    are pinned to a release and enter as options first.

96. (2026-12-23) The space lost by updates on exFAT cards is critical: fix
    it in a release right away (v1.3.2.1 on top of v1.3.2, so that v1.3.2
    users get it too), clean up what past updates left by itself, and give
    users of older versions a script that frees the space before updating.

97. (2026-12-23) Pocket Native (3DS games recompiled for the R36S) goes on
    the roadmap: compatibility of its Ports folder with our port (P3).

98. (2026-12-24) PokeDaisy goes on the roadmap as an optional core for
    Pokémon games (P3), never a default. Withdrawn by 99.

99. (2026-12-24) PokeDaisy is off the roadmap: the user tried the PortMaster
    version and its speed is not good enough on this console. DavCast,
    DavStation and DavPSP are ported from djparentx's official repositories,
    now public.

100. (2026-12-24) The fastest emulator is the default (23): DavCast 1.0.0 for
    Dreamcast (replaces 94's "Flycast 2022 stays for now"), DavPSP for PSP
    (already since 91), and DavStation for PlayStation, unless it showed no
    gain over pcsx_rearmed in speed or features. It does (Tekken 3 96 % vs
    81 % of real speed; no missed vsyncs in CTR's race). The old cores stay
    selectable and the memory cards are copied over.

101. (2026-12-24) DavOS's emulators are out, so the weekly djparentx check
    (92) ends. arqPSX is dropped: no further PS1 emulator, to save p2 space.

102. (2026-12-25) The next step is to measure jokubasver's RK3326 builds of
    PPSSPP and Flycast (lcdyk0517/3326_cores_builds) against DavPSP and
    DavCast, before Pocket Native. Not now: the R35S is off. Plan: roadmap
    P3.

103. (2026-12-26, the agent, on the user's order to choose the default by the
    numbers and decide alone about the other) jokubasver's PPSSPP 2.0.2 is
    the PSP default and his Flycast v2.7 the Dreamcast default: faster than
    DavPSP and DavCast in every scene measured (emulator-survey). DavPSP and
    DavCast stay selectable: they are independent engines, so a game that
    fails in one may work in the other, and they use the same saves and
    states. The two older builds they replace (PPSSPP 1.20.4, dArkOS's
    Flycast v2.7) leave the image.

104. (2026-12-26) BrunoNRS's battery calibration app (issue #9) is not
    included, neither in the image nor in Task Toolkit -> Extras: its author
    keeps distributing it as a `.muxapp` (Archive Manager).

105. (2026-12-26) The installer app (roadmap "Installer app for PC and
    Android") is built: Tauri 2 with a Rust engine, in its own repository
    `MustardOS-R36S-installer` (GPL-2.0-or-later). One `.img.xz` installs and
    updates; an update writes p2 only, after saving sector 1 to the end of p2
    on the PC or phone (the way back), and never a p2 older than the
    installed one. Windows is experimental (no Windows PC here); macOS later.
    On Linux it is distributed as an AppImage first (user, same day).

106. (2026-12-26, the user, round 33) Flycast 2022 (Dreamcast) and PPSSPP
    1.12.3 "2021" (PSP) leave the image. Games and folders assigned to them
    move to Flycast v2.7 and PPSSPP 2.0.2 (migration `removed-cores-106`);
    the save states of 1.12.3 are still copied over.

107. (2026-12-26, the user's idea) 3DS games go in `ROMS/3DS`, and Pocket
    Native's own files stay out of sight in p3 `MUOS/port/3ds`; `ROMS/Ports`
    is for PortMaster's ports. The port doesn't ship Pocket Native: the first
    3DS game opened downloads the pinned release (0.7.5) or takes its zip from
    `MUOS/update`. A folder the user keeps in `ROMS/Ports` still works and is
    never changed; its saves are copied the first time a game is prepared.

108. (2026-12-26) The installer app is the main way to install, and the way to
    update a console without Wi-Fi; with Wi-Fi, Check for Online Update stays
    first. The READMEs, FAQ, install guides and release notes name the app
    first; flashing with other tools and `MUOS/update` stay as "without the
    app".

109. (2026-12-26, the user) Mupen64Plus-pirry 1.5.1 is the N64 default on the
    5.10 kernel, and it runs in Pickles (muxretro learned Vulkan cores) instead
    of a RetroArch of our own. On 4.4 the same games open in the standalone
    Mupen64Plus (Rice), which stays selectable. In-game saves made with Rice
    are copied the first time a game opens; the folder's old default moves
    (migration `n64-pirry-109`), per-game choices stay. The user states that
    pirry allows their emulators to be distributed in third-party systems; what
    that doesn't settle (the GPL's source duty) is in LICENSING.
110. (2026-12-26, the user) Mupen64Plus-pirry ships in the public image from
    v1.3.4.1 on (decision 111), whether or not its source is out by then. The user asks pirry
    for the source with an issue on the Mupen64Plus-pirry-release repository
    (posted by the user, not by the agent).
111. (2026-12-27, the user) The next release is v1.3.4.1, not v1.3.5: a small
    update for the new N64 emulator.
112. (2026-12-27, the user) The N64 buttons stay as in decision 71 (N64 A = the
    bottom button B, N64 B = Y), asked again after round 35; in Pickles the
    console's A does nothing. The left stick is the D-pad by default in the
    systems without a stick (asked for the GBA).
113. (2026-12-27, the user) The installer app's log keeps the last five
    operations, not only the last one, the last 24 hours or all of them: the
    error and the attempts around it, in a file short enough to read. Published
    as v0.1.2 without another T3 round.
114. (2026-12-28, the user) The fixes for the user issues ship as a hotfix as
    soon as both reporters confirm them (v1.3.4.2), and the kernel's memory
    compaction is tested first so that it goes into the same version.
115. (2026-12-29, the user) The order of work: first a hotfix with the fixes for
    all the recent user issues but #17; then a test for #17 (a newer DDR blob);
    then 2612 Supernova, once the reporter of #19 confirms the battery screen.
    New issues opened while Supernova is being ported wait until it is released.
116. (2026-12-29, the user) The Supernova port starts with a plan made in Plan
    mode at high effort, because it is a large job: no porting work before the
    user approved that plan. The agent enters Plan mode; the effort is set by
    the user, so remind them first.
117. (2026-12-29, the user) v1.3.4.3 waited until the charge while switched off
    (#19) was understood and the fix confirmed on the R35S; then the fix goes
    into it and the images are built again.
118. (2026-12-29, the user) The plan of the Supernova port (M25) is approved,
    without waiting for the #19 reporter. It ships straight as a stable
    release, no public beta.
119. (2026-12-29, the user) Core Management goes, as upstream removed it; cores
    already downloaded keep working.
120. (2026-12-29, the user) Syncthing, which upstream removed, stays as an extra
    (Task Toolkit -> Extras), with the existing users' settings kept.
121. (2026-12-29, the user) The Supernova port is v2.0.0.
122. (2026-12-30, the user) v2.0.0 waits for MustardOS 2612 Release 2: the port is
    rebased on it before publishing. There is no hurry to publish.
123. (2026-12-30, the user, round 43) One Flycast in Pickles: the slower one, the
    libretro Flycast, leaves the image. Flycast VL stays; games assigned to the other
    move to it (migration `removed-cores-123`). The default stays Flycast v2.7.
124. (2027-01-01, the user) The next version gets the J2ME core in the image (Java stays a
    download in Extras), the fonts Java needs, and Mupen64Plus-pirry 1.5.2 after a
    comparison with 1.5.1 on the console.
125. (2027-01-02, the user) Zipped disc games (DavStation, YabaSanshiro): the unpacked copy of
    every game stays on the card, and the first time the menu asks whether to delete the zipped
    file to save space (default since round 48) or keep it. An archive that was kept and is
    deleted later: one question for all such games when a list opens (keep, the default, or
    delete; one by one on request); a renamed or moved archive keeps its copy.

Standing rules (AGENTS.md): heavy systems = maximum performance first;
recovery promotion after a clean T3 without asking.
