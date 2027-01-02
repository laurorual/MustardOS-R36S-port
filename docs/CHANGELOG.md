# Changelog

MustardOS for R36S/R35S (unofficial port). Not supported by the MustardOS
team: https://github.com/laurorual/MustardOS-R36S-port/issues

## v2.0.1

- **J2ME games are back:** the FreeJ2ME core is part of the system now (it can no longer be
  downloaded since v2.0.0). Put the `.jar` files in `ROMS/J2ME`; the first game offers to
  install Java (about 36 MB, needs Wi-Fi).
- J2ME games no longer stop at "Loading content…".
- J2ME sound no longer stops after a dozen sound effects, and games that use tone sequences
  have sound.
- A J2ME file with more than one game shows its menu instead of a black screen. A game that
  cannot start says so, and one you leave through its own menu goes back to the list.
- **Nintendo 64: Mupen64Plus-pirry 1.5.2**, by pirrypirrypirry. From its author's notes:
  games with heavy drops gain the most, Mario Tennis (USA) is smooth, no white flicker in Ocarina
  of Time, and no thin lines in the logos of 1080° Snowboarding.
- **The left stick moves in the menus** again, next to the D-pad. To change it: Configuration → X
  (Advanced) → Input → Menu Navigation (issue #22).
- **PlayStation games in `.zip` and `.7z` files start in DavStation** (Saturn ones in
  YabaSanshiro too; issue #25). The first start unpacks the game to the card, which needs room
  for it and takes up to a minute and a half (`.zip` is faster than `.7z`); from then on it opens
  at once. That first time the console asks whether to delete the zipped file, to save space, or
  keep it.
- If you kept a zipped file and delete it later, the console asks what to do with the unpacked
  game (or games: all at once, or one by one). A file you only rename or move to another folder
  of the same system needs no answer.
- When the card is full, the unpacked game you have not played for the longest time makes room;
  its zipped file stays.
- PlayStation games no longer stay black when `MUOS/bios` has another system's BIOS but none for
  the PlayStation.
- **SFTP works again.** In v2.0.0 the login was accepted and the connection closed at once.
- **New model to choose, for testing:** R36S-V12 2023-08-18 Variant 2, Y3506 2601 panel, for
  clones on which Variant 2 Panel 1 A shows no picture (issue #24).

## v2.0.0

**MustardOS 2612 Supernova** (Release 2), the new stable MustardOS, on this port. Games,
saves, save states, settings, play time and downloaded cores stay.

New from MustardOS:

- **24 main menu styles** and a layout editor for the main menu, Explore,
  Collection and History (Configuration → Customisation), custom colours, and
  an animated background in the MustardOS theme.
- **Chutney, a reader** for books, comics and text files (PDF, EPUB, CBZ, TXT):
  put them in `ROMS/BOOKS`.
- **More screensavers and launch splashes**, your own videos among them.
- **Performance levels** instead of CPU governors: one choice per system,
  folder or game sets the processor, graphics and memory together.
- **The Web Dashboard manages the card**: upload, download, rename and delete
  files, see the screen and press buttons from a browser. It asks for the code
  shown on the console.
- **The Web Services screens say where to go**: each service (SSH, SFTP, Web
  Dashboard, Virtual Terminal) shows its address, port and login.
- **Device Link** (Direct Link until now), **settings profiles**, **hooks**
  (your own scripts at the start of the system or of a game) and new
  **diagnostic reports** in the Task Toolkit.
- **Import RetroArch Saves to Pickles** in the Task Toolkit.
- **Quick button presses no longer get lost**: those made while the menu or a game is
  busy, or just after a screen opens, now count (Release 2).
- **A warning when the card is almost full**, before a game starts; how much
  free space triggers it is your choice.
- **Press to Hold** in Pickles' button mapping (one press keeps the button
  held), **Ignore Repeat Presses** for worn buttons, and inverted sticks.
- Theme Download shows which themes you have, and can update them once
  MustardOS's list carries their versions.
- A clearer screen when a game or emulator closes by itself.
- **Gamate games** (Bit Corporation, `ROMS/GAMATE`), without a BIOS file.
- **Flycast VL** is the Dreamcast core for Pickles, about twice as fast here as the
  libretro Flycast, which it replaces: games set to that one move to it by themselves.
  The standalone Flycast is faster still and stays the default.
- Texts of the new screens in Brazilian Portuguese, the Web Dashboard included.

Better on this console:

- **Wi-Fi networks with accents or emoji in their names** are shown right and
  can be joined.
- **`http://muos.local` opens the Web Dashboard** from phones and computers on
  the same Wi-Fi while a web service is on; it never answered most of them.
- **RetroArch has Pickles' shortcuts:** a tap of Fn opens and closes its menu (Fn+X
  still does), Fn+B pauses, and Fn+Start leaves the game at the first press. The
  volume and brightness bars show over its menu too.
- **DraStic: a tap of Fn opens its menu.** Fn with a volume button still changes
  the brightness.
- **GBA (gpSP) always runs at full speed**: about one start in six silently ran
  the slow way.
- A PlayStation game that stays black at its start (DavStation, seen once) is
  ended and started again by itself.
- Screenshots of PlayStation games have the right colours.
- Newer emulators: arqGBA 2.7 (GBA) and **YabaSanshiro-pirry 1.6.5** (Saturn):
  picture settings (gamma, contrast, sharpness) and 50 Hz for European games in
  its menu, Rayman's Start button, no more freezes in Shining Force III and
  Fighting Vipers, and steady sound in NiGHTS.
- **RPG Maker 2000 and 2003 games** (EasyRPG, issue #16): put the game in a
  `.zip` in `ROMS/EASYRPG`. They have save states, so they go on where you left
  off; a battle or a shop starts again from its beginning.
- **Doom goes on where you left off**: it always started at its title.
- **Doom and Wolfenstein 3D open on exFAT and FAT32 cards** (issue #16). With
  several Doom games in one folder, each one opens by itself; they were mixed
  together.
- **PortMaster games on the pmjs engine show their picture** (In Stars and Time,
  issue #16): the volume and brightness bar kept it off the screen.
- **Only the red LED on the charger** (issue #19), on consoles whose centre LED
  can be off: always on the battery screen of a console that is off, and with
  the console on if you want it (Configuration → Power → Centre LED on the
  Charger).
- **The battery % no longer drops by itself while the console is off** (issue
  #19): the battery counter can fall while nothing uses the battery; the voltage
  now has a say.
- **The menu rests completely** when nothing moves: 0 % of the processor
  instead of 8 %.
- Installed Extras (mReader, OpenBOR and others) open right after the
  installation, without a restart.
- RetroArch keeps its saves in `MUOS/save`, where a reinstall can't delete
  them; the ones it kept elsewhere are moved there.
- MustardOS's own update files (`.muxupd`), made for other consoles, are
  refused instead of half installed.

Changed:

- **Core Management is gone**, as in MustardOS. Cores you downloaded with it
  keep working.
- **Community News is gone**, as in MustardOS.
- **Syncthing** is no longer a web service of MustardOS: it stays in this port,
  under Task Toolkit → Extras, with your settings.
- The themes that come with the system are the new versions. Your changes to
  the old ones are kept in `MUOS/port/theme-old`; your own themes stay.
- Scripts in `MUOS/init` are copied to `MUOS/hook/startup`, where MustardOS
  runs them now.
- A copy of the settings of before the update is in
  `MUOS/port/backup-2606.tar.gz`.

## v1.3.4.3

Hotfix: the problems you reported since v1.3.4.2.

- **Super Smash Bros. Melee (PortMaster) shows its picture** (issue #16): the
  volume and brightness bar kept it off the screen. Other ports built the same
  way, on SDL3, are fixed too.
- **Save files no longer show up as games** (issue #11): the menu hides saves,
  save states, patches and logs that sit next to the games, as MustardOS does.
  The list is `MUOS/info/skip.ini` on the card, and you can edit it.
- **A battery screen when the charger starts the console** (issue #11): some
  R36S boards turn on when you plug in the charger while they are off. They now
  show the battery instead of starting the whole system. The screen goes dark
  after a few seconds; press Start to go on to the menu, or unplug the charger
  to turn the console off.
- **The battery percentage follows a charge while the console is off** (issue
  #19): a charge of less than about 10 % was not counted, so the console came
  back with the old number although the battery had charged.
- **Information shows the battery capacity you chose** in Configuration →
  Power → Battery Capacity (issue #15); it kept showing the model's standard
  value. After changing it, restart the console to see it there.
- **Closing a port with Fn+Start lets it finish properly:** the game gets time
  to save, and the port's own cleanup after the game runs too.
- **Scrappy works over a phone's USB tethering** (issue #18): it said that there
  was no network connection.

## v1.3.4.2

Hotfix: the problems you reported since v1.3.4.1.

- **R36S clones:** the volume buttons work (issue #13), and so do both sticks
  on the "R36S-V12 Variant 2 Panel 1" models, including boards marked R36S-V20
  2025-12-05 2604 (issue #11).
- **A game that closed by itself after a long time:** the system could end a
  heavy game or port even with memory left, because the free memory was in
  small pieces. The 5.10 kernel now puts it together again when it is needed.
- **Information shows the Wi-Fi signal** instead of "Unknown" (issue #15).
- **The `ARCHIVE` and `MUOS/update` folders are created on the card** (issue
  #12), so themes, archives and updates can be copied to it right away. Artwork
  downloads (Scrappy) without Wi-Fi also read their package from `ARCHIVE`.

## v1.3.4.1

- **Nintendo 64: much faster heavy games.** Mupen64Plus-pirry 1.5.1, tuned
  for this console by pirrypirrypirry, is the new default and runs in Pickles:
  GoldenEye 007's first level goes from about 60 % to about 90 % of full speed,
  with twice the pictures per second. Its picture is closer to the real
  console too.
- **N64 games now have the Pickles menu** (Fn): save states with pictures,
  settings per game, cheats.
- **Your in-game saves come along** the first time you open each game. Save
  states don't: they belong to the emulator that made them.
- **The left stick works as the D-pad** in the Pickles systems without a stick
  of their own (Game Boy, GBA, NES, SNES, Mega Drive, PC Engine and others). To
  switch it off: Fn → Settings → Input → Port 1 → Stick to D-Pad.
- **Prefer the previous one?** X on the game → Content Options → Content Core
  → Mupen64Plus - Standalone - Rice. Games with an emulator you chose yourself
  keep it, and the 4.4 kernel keeps using Rice.

## v1.3.4

Faster PSP and Dreamcast, and the menu comes up about 6 seconds sooner.

- **A new installer app for PC and Android** (a separate download): the
  [MustardOS R36S Installer](https://github.com/laurorual/MustardOS-R36S-Installer)
  installs the system, updates a card without Wi-Fi and without free space
  on it, and changes the console model.
- **PSP: PPSSPP 2.0.2 with jokubasver's RK3326 work** is the new default: a
  heavy fight in God of War: Chains of Olympus that ran at 67-84 % of full
  speed now runs at 100 %. Your saves and save states are kept.
- **Dreamcast: Flycast v2.7 with jokubasver's RK3326 work** is the new
  default: Sonic Adventure 2, Power Stone 2 and Crazy Taxi run 8 to 14
  points faster and show more pictures per second. Saves and save states
  are kept.
- **Prefer the previous ones?** DavPSP and DavCast stay selectable: X on the
  game → Content Options → Content Core. Games with an emulator you chose
  yourself keep it.
- **Faster start:** the menu appears about 6 seconds sooner after power-on.
- **3DS games** through Pocket Native (https://github.com/whovian64/pocket-native):
  put your games in `ROMS/3DS` and open them like any other (Explore →
  Nintendo 3DS). The first one downloads Pocket Native (about 35 MB) and
  prepares the game in under a minute. Tested with Super Mario 3D Land, at
  full speed. Already had it in `ROMS/Ports`? That folder keeps working, and
  its saves are copied over. See the [FAQ](../FAQ.md).
- **Two old options are gone:** Flycast 2022 (Dreamcast) and PPSSPP 2021 (PSP).
  Games set to them now open in the default emulator.
- **Ports in a folder of their own** inside `ROMS/Ports` now open without
  choosing a core.
- **After closing a port with Fn+Start**, the GPU and the memory stayed at
  their highest clock until the next game and used more battery. Fixed.

## v1.3.3

djparentx's emulators for the RK3326 in their official 1.0.0 versions, built
from source, are now the defaults.

- **Dreamcast: DavCast 1.0.0** is the new default and much faster: Crazy
  Taxi runs at about 96 % of full speed, before at 74–82 %.
- **PlayStation: DavStation 1.0.0** is the new default: heavy games such as
  Tekken 3 and Crash Team Racing run at (or very near) full speed. It works
  without a BIOS file too (OpenBIOS); a real one is still used first.
- **Your saves carry over:** the memory card of the previous emulator is
  copied the first time you open a game. Save states don't carry over: before
  updating, save inside the game.
- **Prefer the previous ones?** Flycast 2022 and pcsx_rearmed stay
  selectable: X on the game → Content Options → Content Core. Games with an
  emulator you chose yourself keep it.
- **PSP:** DavPSP 1.0.0 stays the default.
- **Volume and brightness bar:** it now shows in DavStation on the 4.4 kernel
  too, and right after a sleep in every game (before, only after some
  seconds).
- **Changing the volume or brightness** no longer slows PlayStation and
  Dreamcast games down while the bar shows.
- **No sound in the menu:** in rare cases the sound service stopped after the
  start and the menu stayed silent until the next game. It now comes back by
  itself after a few seconds.
- **DavStation's messages** (top left, when a game starts) are half the size;
  they could cover half of the screen. To change it: Fn → Settings →
  Interface → OSD Scale.
- **Turning off or restarting with a USB Wi-Fi adapter** (Realtek RTL8821CU,
  RTL8822BU, RTL8812AU, RTL8821AU, RTL8723DU) could crash the kernel at the
  very end, so that the console restarted instead of turning off. Fixed.
- **Not supported**, now in the [list](supported-devices.md): the R36S-V20
  2025-05-18 and any console with the RK3326-S (PX30S) chip.
- **After trying the 4.4 kernel**, DavCast and DavStation go back to the
  faster Vulkan graphics on 5.10 by themselves (before, they stayed on
  OpenGL).

## v1.3.2.1

Hotfix: updates no longer lose space on the card.

- **exFAT and FAT32 cards:** every update so far left 1 GB of the card
  taken without any file to delete. This version doesn't, and it gives the
  lost space back by itself at the first start after the update. Games,
  saves and settings are not touched. EXT4 cards never had the problem.
- **No room to update?** `free-update-space.sh` (on the release page)
  gives the lost space back on the older versions; see the FAQ.
- **Updating needs less free space:** 1.8 GB instead of 2.8 GB (from this
  version on: updating *to* it still asks for 2.8 GB).

## v1.3.2

New standalone emulators, all built from source. To try an option: X on the
game → Content Options → Content Core.

- **PSP: DavPSP** (djparentx's PPSSPP for the RK3326) is the new default,
  clearly faster than before in heavy games. Saves made inside the games
  carry over; save states don't. The previous PPSSPP versions stay
  selectable.
- **Saturn: YabaSanshiro - Pirry** is the new default: faster, and it goes
  on where you left off. The previous one stays selectable.
- **New options:** DavStation (PlayStation), DavCast (Dreamcast), DSperate
  (Nintendo DS, smoother than DraStic in some games and slower in others;
  the games' own saves are shared with DraStic) and arqGBA (Game Boy
  Advance).
- **Nintendo DS, DraStic:** the left stick also works as the d-pad.
- **Dreamcast, Flycast - Standalone:** L2/R2 work, the face buttons are
  where they are on a Dreamcast pad (A at the bottom), and leaving with
  Fn+Start no longer cuts the automatic save state.
- **Sleep** stops every standalone emulator again (some kept running until
  the console was asleep).

## v1.3.1.1

Hotfix: Wi-Fi, Bluetooth and menu fixes.

- **R36S-V30 built-in Wi-Fi** (RTL8188EUS) on the 5.10 kernel: it now
  connects to routers with WPA2/WPA3 and is much faster (Realtek's own
  driver). Tested by the user who reported it (issue #3).
- **Configuration → General:** the rows below Fn Button Substitute opened
  the next row's screen (issue #6).
- **Wi-Fi and Bluetooth after sleep in a game:** they now come back during
  the game, about 10 to 15 seconds after waking (before: only when the game
  ended), so RetroAchievements can go online again.
- **Bluetooth headphones after sleep:** the console calls them back, and
  they no longer return without sound.
- **RTL8723DU** Wi-Fi + Bluetooth adapters: Wi-Fi driver added for the
  5.10 kernel (issue #7; not confirmed yet).
- **Updates** say how much space to free when the card is too full, before
  downloading or installing.
- 4.4 kernel on the R36S-V30: the USB port was reset every ~40 seconds.
- `MUOS/log/network-last.log` records the Wi-Fi connection steps, without
  passwords or network names.

## v1.3.1

Menu access without an Fn button, wired network settings and phone USB
tethering, and Wi-Fi fixes from user reports.

- **Fn Button Substitute** (Configuration → General) for consoles without an
  Fn/Menu button (such as the R36H): Hold Select (Select held about half
  a second on its own acts as Fn; a quick tap and Select combinations
  stay Select), L3 or R3. Works in the menu and in games (issue #1).
- **Phone USB tethering:** an Android phone on the USB-C port with USB
  tethering on now gets an address and the menu uses it while Wi-Fi is
  not connected: status icon, theme downloads, Device Details. Also when
  the phone is already plugged in at power-on (issue #2). The phone
  charges from the console's battery meanwhile.
- **Connectivity → Wired Network:** the address of a USB Ethernet
  adapter or a phone's tethering, and its settings: DHCP or a static
  address (the fields start from the current one).
- **Wi-Fi Power Saving** (Connectivity → Network Settings): on by default;
  off by default for RTL8821CU adapters that show up as 0bda:c811, which
  dropped off USB after a minute with it on (issue #4, found and fixed
  by BrunoNRS). Such an adapter is also reset after a warm restart.
- **R36S-V30 built-in Wi-Fi** on the 5.10 kernel: its driver only speaks
  the older wireless interface, which the network service now accepts
  (issue #3).
- **Wi-Fi recovery:** a connection whose sending side hangs (seen on a
  long upload) is now detected by asking the router, and the adapter is
  reset within about a minute instead of staying stuck.
- More USB Wi-Fi on the 5.10 kernel: RTL8821AU and RTL8723BU drivers,
  Atheros AR9271/AR7010 firmware (untested).
- Connectivity lists Bluetooth right below Wi-Fi Network; Wired Network
  and Bluetooth are dimmed while there is nothing to set up.
- Bluetooth on a Wi-Fi + Bluetooth adapter (such as the RTL8821CU) is
  available without a saved Wi-Fi network or with Wi-Fi off (it showed
  up only after a network was saved).
- The first start of a new card keeps the clock (it went back to
  1 January 2026).

## v1.3.0

A new kernel with Vulkan, faster PSP, and fixes for Wi-Fi chips and
32-bit ports.

- **New kernel: Linux 5.10** (dArkOSen's DavOS-5.10) is now the default,
  with the newer Mali GPU driver (GLES and Vulkan 1.3). The old 4.4
  kernel stays on the card: Applications → Task Toolkit → Switch Kernel
  moves between them, and an update keeps the kernel you chose. If the
  new kernel ever fails to start, the device starts the previous one on
  its own. An update from v1.2.1 or older moves to 5.10 the same way.
- **Faster PSP:** on 5.10 PPSSPP runs on Vulkan (God of War's title
  screen at full speed instead of about 80 %; heavy fights still limited
  by the CPU). The volume and brightness bar shows over Vulkan too.
- **PSP quit:** Fn+Start closes PPSSPP in about a second; save states
  stay manual (Fn opens PPSSPP's menu; L3 loads, R3 saves).
- **32-bit ports** (GameMaker ports from PortMaster, such as
  Hoopervania) run on both kernels.
- **Battery:** on 5.10 the device powers off cleanly at the end of the
  battery, with the "battery empty" screen, instead of a sudden cut;
  the battery percentage stays right while charging and after sleep.
  The menu uses a calmer CPU governor (lower idle draw on 5.10).
- **More free space on the system partition** (about 336 MB): the cores
  and standalone emulators are stored compressed. A first start of a
  game can take a moment longer.
- **Wi-Fi:** RTL8188FTV dongles (LB-Link BL-WN151 and others) showed no
  IP and "no internet" in the menu although the connection worked: the
  port used the chip's second (Wi-Fi Direct) interface. RTL8188EU and
  RTL8188FTV chips now load on the 5.10 kernel. The R36S-V30's built-in
  Wi-Fi (RTL8188EUS) is turned on (experimental, untested by the port).
  The TP-Link Archer T4U (RTL8812AU) was tested.
- **Fixed:** Cave Story no longer comes back after you delete it; the
  navigation sounds are MustardOS's own again; SSH can be tried on any
  card (root password `root`).

Fixes after v1.2.0, Scrappy and smoother games with a shader.

- **Scrappy** (artwork scraper) in Applications: its first start opens
  Task Toolkit → Extras → Install Scrappy, which downloads the newest
  Scrappy release (about 45 s over Wi-Fi); it is not part of the image.
  Its Skyscraper now runs (the missing libgomp.so.1 is in the system).
- **Smoother GBA and other systems with a shader:** with a colour shader,
  or when a game misses frames, the emulator core now runs beside the
  screen drawing instead of before it (on 15 cores: gpSP, mGBA, Snes9x,
  Genesis Plus GX, PicoDrive, SwanStation, FBNeo and others). A gpSP game
  with Dot Matrix - Advanced, colour correction and frame blending went
  from 58.3 to 60 fps, without the audio crackle.
- **PortMaster:** Options → Choose Language no longer closes PortMaster,
  and PortMaster no longer starts without sound (also the "no sound until
  a restart" some users saw after an app: the system's audio now stays at
  one rate).
- Installing Scrappy, PortMaster or RetroArch from Applications returns
  to Applications (it ended on the Task Toolkit list).
- With a shader the GPU now always stays at full speed (it sometimes
  dropped back to its lowest speed).
- Check for Online Update also understands hotfix versions (v1.2.1.1)
  for later releases.
- **Box art fills the screen by default:** Configuration → Customisation
  → Content Box Art is now Fullscreen + Behind, centred (Scrappy's
  artwork is made for the whole screen). A card that already changed
  these settings keeps its own choice.

## v1.2.0

- **R36S clones:** the 13 clone models of dArkOSen (the "rg351v" board:
  G80C-MB, G80CA-MB and the R36S-V12 "Variant" ones) can be chosen in
  the model selector (names ending in "(clone)"). Tested on one clone,
  "R36S-V12 2023-08-18 Variant 1 Panel 3 A": buttons, both sticks,
  volume keys, speaker, headphone switch, battery and centre LED work. Each
  clone model also brings the boot loader's screen settings for its
  panel. At the first start a clone restarts once by itself (about a
  minute, the screen may stay black: don't press any button).
- Other R36S models chosen in the selector (since v1.1) now get the
  controller and the sound: the system refused to start them on any
  screen but Panel 0.
- A model chosen on a PC for a freshly written card is applied at the
  first start (it waited for a second start).
- **Undervolt on every model:** Configuration → Danger Settings →
  Undervolt and its two voltage rows now work on the clones and the
  other R36S models too (they said "Unavailable" off the R35S panel).
- On the clones and the other models the games now pace to that
  screen's own refresh rate (e.g. 59.97 Hz on the tested clone; the
  R35S value, 60.00 Hz, was used everywhere), and Information → System
  Details shows that model's battery size.
- **Headphone jack on any model:** the clones and the other models learn
  which way their jack switch reads at their first start (consoles of
  one model are wired either way); Task Toolkit → Diagnostics → Recheck
  Headphone Jack learns it again (headphones unplugged).
- **Centre LED (all models, clones included):** blue normally and red
  while the low battery warning shows, as MustardOS does. Configuration →
  Power → Centre LED, Centre LED at Low Battery and Centre LED in Sleep
  choose its colour (blue, red, both, off; blinking red at low battery)
  or turn it off in sleep. The original R36S/R35S LED has one wire, so
  there the screen offers blue or red only. The charge LED is hardware
  and always lights on the charger. Fixed on the clones: the system kept
  forcing the blue LED on (a charger driver bug).
- **Colour temperature** (all models): Configuration → General Settings
  → Colour Temperature warms or cools the screen (−10 cool … +10
  warm), fixed or on the sunrise/sunset schedule, in the menu and in
  games, kept through sleep. It said "Unavailable" before: the screen's
  colour table had been missed. The default is 0 (colours unchanged).
- **Bluetooth firmware** for more Realtek adapters (untested): the
  RTL8723BU/DU, RTL8821AU and RTL8822BU Wi-Fi + Bluetooth adapters and
  RTL8761A Bluetooth dongles.
- **PSP fix (all earlier versions):** the PSP emulator (PPSSPP 2021, the
  PSP default) left a copy of the game's memory on the system partition
  at every start; after a few games the partition was full and PSP games
  crashed or no longer started. It now keeps that memory in RAM, and the
  update clears the old copies. God of War's opening video no longer
  closes the game (the emulator's video playback used up all memory).
- **Slot 2 on the clones:** a card put in while the console is on is
  seen (the clones' card-detect pin had no pull-up, so an empty slot
  read as "card present" and an inserted card was never noticed).
- Information → Device Details names the console's model (e.g.
  "R36S-V12 2023-08-18 Panel 0") instead of the same R35S name on every
  model.
- THIRD-PARTY.txt lists the cores' current commits (v1.1.3 still listed
  the previous ones).

## v1.1.3 (2026-11-30)

What MustardOS 2606.0 has and the port lacked (upstream parity):

- **Bluetooth** through the RTL8821CU Wi-Fi adapter's Bluetooth:
  Configuration → Connectivity → Bluetooth finds, pairs and reconnects
  headsets, speakers and controllers; game sound goes to the headset and
  the volume keys set its volume; pairings survive a restart. Without
  the adapter the row shows "Unavailable", as Wi-Fi does.
- **32-bit PortMaster ports** run (a 32-bit system library set is now
  included), e.g. Hoopervania, MEGA MAN Sunrise, Verminian Trap, FAITH
  Demon Siege.
- **USB Function** (Advanced Settings): MTP shows the card's storage on
  a PC, ADB gives `adb shell`, through the USB-C port with the Wi-Fi
  adapter out. Set it back to Disabled to use the Wi-Fi adapter again.
- Advanced Settings rows that did nothing now work: System ZRam and
  Swap, Thermal Zones, Maximum GPU Performance, Startup Brightness,
  RetroArch Cache, RetroArch Network Wait; Danger Settings apply their
  kernel and storage values; Startup → Last Content / Resume Content
  opens the last game at power-on.
- Settings for hardware the R35S lacks (HDMI, RGB lights, colour
  temperature, rumble, lid) are listed as "Unavailable", as on upstream
  devices without it. Direct Link is listed (needs a second console).
- Tasks: Toggle Ethernet, Bluetooth Report. IRQ spreading, idle
  inhibit, SD card check and stick calibration as on upstream.
- RetroArch v1.22.2; 13 cores updated where it cost no speed; Core
  Management no longer offers older builds of the cores the image
  already has newer; language pack of 2026-11-27.
- Battery Capacity row: the cursor reaches it where it is drawn.
- Battery: after charging overnight while off, the console starts at
  100 % instead of ~96 %.
- PortMaster ports: A/B no longer swapped; the volume/brightness bar
  also shows in 32-bit ports (GameMaker games).
- Volume keys respond faster on the speaker; Bluetooth headset volume
  no longer sticks halfway.
- Danger Settings: Graphics Maximum right below Processor Maximum.

Earlier parity work in the same release:

- **Hotkeys:** safe restart (L2+R2+Start), safe shutdown (L2+R2+Select),
  force quit (R2+Select+B), overlay toggle (L2+R2+Y); in-game
  screenshots (X+L2+R2) with a shutter effect.
- **Task Toolkit:** Restore PortMaster, Restore PPSSPP / DraStic /
  YabaSanshiro / Flycast / Mupen64Plus / RetroArch configuration; Mount
  and Eject USB External Storage; Extras (vTree Gold, 2048 Plus, Java,
  mReader, XRoar, Crisp Game Lib, OpenBOR, Pyxel, MIDI soundfonts,
  RetroArch data).
- **Pickles:** background music, shaders, colour filters, overlays;
  Supporters and Credits.
- **Applications:** Mustard Terminal, RetroArch (also as a
  runtime for cores), PPSSPP and ScummVM, the Wasabi media player, the
  book reader.
- **Network:** Web Dashboard (file manager, Remote View, saves,
  catalogue), Local DNS (`<name>.local`), web terminal, Syncthing, USB
  Ethernet adapters.
- **USB:** USB storage at `/mnt/usb` (exFAT, FAT32, ext4), USB-C audio
  switch. Storage screen: migrate, sync and purge between the cards.
- **Cores:** 30 more cores in the image (Doom, Wolfenstein 3D, Cave Story,
  Quake, RPG Maker, J2ME, Amiga, C64, Atari, Amstrad, PC-88/98,
  SuperGrafx, PC-FX, Neo Geo CD, Virtual Boy, TIC-80, Arduboy, mGBA,
  Genesis Plus GX, Snes9x, SwanStation, ...); Core Management downloads
  MustardOS's own builds of the others. Doom: the sticks move and turn.
- **Battery capacity:** units ship with different batteries.
  Configuration → Power → Battery Capacity: Auto learns this unit's
  capacity from a full charge started below 25 % (until then 2500 mAh),
  or choose 2000–5000 mAh; the battery % and the low-battery warning
  follow it.
- Colour shaders keep the graphics chip at full speed while a game runs
  (no audio crackle in NES with crt-dreams + a filter).

## v1.1.2 (2026-11-28)

- **First boot:** a newly flashed card starts in MustardOS's own
  first-boot setup (Date and Time, Language, Profiles, Input Tester,
  Shutdown, Install), as on muOS.
- **Install asks how to format the card's storage:** exFAT (recommended),
  FAT32 or EXT4. With exFAT or FAT32 the card opens on Windows and macOS:
  copy games straight into `ROMS/<system>`. The storage grows to the
  whole card. exFAT and FAT32 have no journal: shut down from the menu
  and keep the battery charged (README).
- A card updated from v1.1.1 keeps its EXT4 storage, its games and its
  settings (an update does not run the first boot). To switch it to
  exFAT, copy `ROMS`, `MUOS/save` and `MUOS/pickles` off the card, flash
  v1.1.2 and copy them back.
- A model chosen on a PC (`select-model` or `model.txt`) switches a few
  seconds after power-on, before the menu starts (it used to wait for
  the menu, about a minute of black screen on another panel).
- **More PortMaster ports run:** the libraries many ports expect from
  the system are now included (zstd, Vorbis, OpenAL, ModPlug, libsndfile,
  SDL2_gfx, SDL2_net, fontconfig, mpg123, Opus, libevdev, Speex and the
  PulseAudio client, played through PipeWire): 53 of 150 ready-to-run
  ports checked needed at least one. Nonny starts again.
- GameMaker ports (gmloadernext, e.g. Dueling Dragons) and other SDL2
  OpenGL ES games without vsync no longer freeze on a black screen
  after the first frame.
- Install's "Preparing the games storage" screen stays up long enough to
  be read before the restart.

## v1.1.1 (2026-11-27)

- **PortMaster:** Applications → PortMaster installs PortMaster on its
  first start (Wi-Fi, or `muos.portmaster.zip` in `MUOS/update`) and
  runs it as on muOS; ports appear in the Ports system and quit with
  Fn+Start. Godot, Mono, Java and other runtimes work; libretro ports run
  in the system's libretro frontend. 32-bit-only ports are not supported.
- Applications from `MUOS/application` (and PortMaster's app ports) start
  from the Applications menu.
- Python 3 in the system (for PortMaster).
- **PICO-8:** carts in `ROMS/PICO-8` play with the Picante8 core (FAKE-08
  as the other choice). The official PICO-8 (your own Raspberry Pi
  download in `MUOS/bios/pico8`) adds the standalone and pixel-perfect
  choices and the Splore app.
- GNU wget with HTTPS (Splore downloads, port scripts).
- Ports, applications, the official PICO-8 and the standalone emulators
  (N64, PSP, Dreamcast, Saturn, NDS, ScummVM) show the same volume and
  brightness bar as the libretro games, in the theme's style, with the
  menu's rounded corners (in games too).
- **Updates over Wi-Fi are manual:** Task Toolkit → "Check for Online
  Update" (below "Install Firmware Update") looks for a newer release,
  shows its version and asks before downloading (with progress), then
  asks to install now or later. Nothing is downloaded in the background
  any more.
- **Fixed:** the automatic updater installed the latest GitHub release
  even when it was older than the card's (v1.1.1 went back to v1.1.0),
  and its background download and unpack slowed PortMaster and the menu.
- Icons for "Install Firmware Update", "Check for Online Update" and the
  Splore app, in the MustardOS theme's style.
- **Fixed:** Fn+Start out of an N64 game fades out again (the screen went
  black at once).
- **Fixed:** A and B were swapped in ports, PortMaster, the official
  PICO-8, PPSSPP and Flycast on a card without an Input Remap; A is now
  confirm and B back everywhere, and A is PICO-8's O button in every
  PICO-8 core (FAKE-08 too).
- **Fixed:** a mouse arrow in the top-left corner of PortMaster and of
  ports.

## v1.1.0 (2026-11-26)

- **More R36S models (experimental):** 22 models with the 640x480 screen
  from dArkOSen's device trees (list in the README). Choose yours on a PC
  with `select-model.bat`, `.command` or (Linux, in a terminal)
  `sh select-model.sh` in the card's boot partition, or a hand-written
  `model.txt`; the console restarts once to apply it. Untested by the port:
  please report whether yours works.
- **More Wi-Fi dongles (experimental):** every USB Wi-Fi chip the kernel
  has a driver for (Realtek RTL8188EU/FTV, RTL8192CU, RTL8723BU,
  RTL8812AU, RTL8822BU and others, MediaTek MT7601U, Ralink RT5370 and
  others), with their firmware. The RTL8821CU stays the tested one.

## v1.0.0 (2026-11-26)

- **Updates:** an update over Wi-Fi or from the Task Toolkit now also
  brings the new kernel and boot screen: tried once at the next start and
  kept only if the menu comes up (otherwise the old kernel stays).
- **Update screens:** unpacking and installing show a progress bar; the
  install runs on its own screen right after the restart ("do not power
  off") instead of hidden behind the menu, and restarts by itself. About
  twice as fast (no extra copy of the old system, one pass to unpack).
  Needs the charger or at least 30 % battery.
- **Task Toolkit:** task and folder names, the update texts and help
  texts in every MustardOS language; diagnostics help points to the
  port's GitHub, not the MustardOS team.
- **Device Details:** Build shows the release (v1.0.0).

## v1.0.0-rc2 (2026-11-26, pre-release)

- **Battery:** charging now ends at 100 % ("Full"); before, the gauge
  stopped at 95–98 % (kernel: the BSP's finish check compared the charge
  level in the wrong units and never ran).
- **First start:** a new card starts in English at 50 % volume, with
  debug mode off.
- **Boot screen:** MustardOS's own boot screen from its press kit, with
  "R36S / R35S" and "unofficial port" below it.

## v1.0.0-rc1 (unreleased)

First public release candidate. Based on MustardOS 2606.0 ANDROMEDA
(frontend `5e8635b`, internal `550cc58`).

- **Firmware:** a complete card image for the R35S/R36S Panel 0: Linux
  4.4 (rk351 BSP) built from source, own U-Boot with boot records and an
  automatic fallback, read-only system partition, data partition that
  grows to the card, quiet boot with a logo.
- **Menu:** the MustardOS frontend built from source with the port's
  device patches; every screen works or is hidden; six themes, profiles,
  Task Toolkit, search, activity, screenshots, date and time with NTP.
- **Languages:** every MustardOS language; Português (Brasil) complete;
  Japanese and Chinese menu labels completed by the port.
- **Hardware:** display at 60 Hz, all controls, speaker and headphones,
  volume/brightness with an in-game bar, battery gauge and low-battery
  shutdown, sleep/resume, USB Wi-Fi (RTL8821CU) with SSH/SFTP.
- **Systems:** about 30 libretro cores and standalone Mupen64Plus (N64),
  PPSSPP (PSP), DraStic (NDS, with the two-screen layout and auto save),
  Flycast (Dreamcast), YabaSanshiro (Saturn) and ScummVM, with per-system
  CPU governors and save states.
- **Power:** CPU up to 1512 MHz as an opt-in; Undervolt (CPU/GPU, 25 mV
  steps) as an opt-in in Danger Settings.
- **Updates:** "Install Firmware Update" in the Task Toolkit and
  automatic updates from GitHub releases over Wi-Fi.
- **Licences:** THIRD-PARTY.txt in the image, the complete source bundle
  with every release, MustardOS naming per muos.dev/press.
