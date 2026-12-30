# Known issues

For MustardOS for R36S/R35S (unofficial port). Report new problems at
https://github.com/laurorual/MustardOS-R36S-port/issues, not to the
MustardOS team.

## Hardware support

- Tested by us: the R35S/R36S **Panel 0**, one clone (R36S-V12 2023-08-18
  Variant 1 Panel 3 A, on the 4.4 kernel only) and the Realtek
  **RTL8821CU**, **RTL8822BU** and **RTL8812AU** Wi-Fi adapters, and an
  Android phone's USB tethering. Users report more models and adapters
  working; every model and adapter with its status is in
  [supported-devices.md](supported-devices.md). The rest are experimental.
- **The 5.10 kernel (the default since v1.3.0)** was tested by us on the
  R35S only; users run it on the R36S Panel 4 and the R36S-V30. On a
  clone or another model, if something stops working (the clones' volume
  buttons, and some models' sticks, need v1.3.4.2 or later), run
  Applications → Task Toolkit → Switch Kernel to go back to 4.4, and
  please open an issue. On another model the boot logo before the menu may look
  wrong, and the battery figures come from dArkOSen's device tree for
  that model.
- **Headphone jack on the clones and other models:** the
  jack switch is wired either way round on consoles that share a model,
  so the system learns it at the model's first start, when nothing is
  plugged in. If headphones were plugged in then, the speaker stays
  silent: unplug them and run Applications → Task Toolkit → Diagnostics
  → Recheck Headphone Jack.
- **Less than 1 GB of memory on some clones:** boards sold as 1 GB can
  have 768 MB, and MustardOS then shows about 700 MB (issue #17). The
  firmware some of them come with shows about 975 MB all the same.
- **Battery screen when the charger starts the console** (v1.3.4.3): the
  system runs behind it, so it uses a little more than a console that is
  off. After a shutdown with the charger in, the console is really off:
  no battery appears, only the red charge LED.
- **Battery % after charging while off:** it can show 100 % a little before
  the battery is really full (the chip counts somewhat too much).
- Bluetooth of other Realtek adapters (untested): the
  RTL8723BU/DU, RTL8821AU, RTL8822BU and RTL8761A firmware is included;
  the common RTL8761B ("Bluetooth 5.0") dongles are not supported by
  this kernel.
- Bluetooth comes from the RTL8821CU adapter, so it is
  there only while that adapter is plugged in. Tested with a headset and
  an 8BitDo controller. In a game a Bluetooth controller is Player 2:
  choose it for Player 1 in the pause menu (Settings → Input → Port 1 →
  Controller). Turning Wi-Fi back on reconnects it after a few seconds
  (the adapter restarts). The headset's own volume is the top of the
  console's volume range.
- After a warm reboot the RTL8821CU occasionally fails to start (about 1
  in 7): unplug and plug it again.
- **R36S-V30 built-in Wi-Fi** (RTL8188EUS): in v1.3.1 it can't connect to
  routers with WPA2/WPA3 and is slow; fixed in v1.3.1.1.
- At power-on the first Wi-Fi scan sometimes hangs; the system resets the
  adapter after 20 s, so Wi-Fi can take up to ~40 s to connect.
- No HDMI output, no rumble (the R35S has no motor). The original
  R36S/R35S centre LED has one wire: it can't turn off or show both
  colours, so its settings offer blue or red only. The red charge LED is
  hardware: it lights on the charger whatever the LED settings say.
- The single USB-C (OTG) port gives little power: a USB hub or a keyboard
  with lights may not work, and can leave the port dead until a power-off
  (a restart is not enough). One device at a time: Wi-Fi adapter, USB
  drive, USB-C headphones, a USB Ethernet adapter or a phone (USB
  tethering). A tethered phone charges from the console's battery (about
  0.5–0.9 A): the battery runs down much faster. With USB Function
  (MTP or ADB) on, the port works as a device for a PC: the Wi-Fi
  adapter does not work there until USB Function is Disabled again. The
  port's 5 V output stays on in that mode too (its ID pin is wired to
  ground; no software switch): with a PC connected, unplug the charger
  from the DC port first, and never connect it to another console's
  USB-C port. USB headphones with
  a USB-A plug on an adapter did not work on the bench (USB-C ones did).

## Systems

- **Heavy systems are limited by heat, not settings:** PSP and
  Dreamcast (most games run at or near full speed, the heaviest scenes
  slow down), Saturn (Sonic R races at 36–60 fps once the console
  is hot). Play them on battery; charging while playing heats the
  SoC and slows the CPU.
- **PlayStation:** the default is DavStation, with its own menu (Fn). muOS's
  shaders and overlays work with the pcsx_rearmed core only (Content
  Core); the heaviest games (Crash Team Racing, Tekken 3) slow down there.
- **PlayStation without a BIOS file:** a few games may not run on the
  built-in OpenBIOS; `scph5501.bin` in `MUOS/bios` fixes that.
- Standalone N64 (Mupen64Plus): screenshots are saved without a visual
  confirmation.
- Nintendo DS: DraStic shows a brief glitch in Mario Kart DS's course
  intro; DSperate (Content Core) does not.
- Many new systems were checked only with test content; please report
  games that misbehave.

## PortMaster

- 32-bit (armhf) ports run; only a few were tried
  (Hoopervania, a GameMaker port): please report the ones that fail.
- The volume/brightness bar shows when the port draws its next frame: in
  a still screen that waits for a key (a title screen, PortMaster's menu)
  it appears with the next button press. Ports that bring their own SDL
  library or draw without SDL/EGL show no bar (the keys still work).
- A port that hangs on its own exit is closed with Fn+Start (its
  process group is ended after 3 s); unsaved progress is lost then.
- If the console is switched off while PortMaster updates its port list,
  it can lose the list ("Unable to find a source"): delete the folder
  `MUOS/PortMaster` on the card and open Applications → PortMaster again
  (installed ports stay).
- Ports are not tested one by one: please report the ones that misbehave
  (name, what happens, and `MUOS/log/system/port.log` from the card).

## PICO-8

- The official PICO-8 is not included: bring your own Raspberry Pi
  download. Splore (BBS) needs it; with the free cores, play carts you
  copied to `ROMS/PICO-8`.
- Without the official PICO-8, choosing the "PICO-8 - Standalone" cores
  only returns to the menu.

## Card storage

- exFAT and FAT32 have no journal: a power cut while the system writes
  (a save, a setting, an update) can damage files on the card. Shut down
  from the menu and keep the battery charged; choose EXT4 at Install if
  you copy games over Wi-Fi anyway.
- FAT32 can't hold a file larger than 4 GB (some PSP and Dreamcast
  games): use exFAT for those.
- Install formats the storage only on a fresh card: a card that already
  has games or saves keeps its format (choose EXT4 there, or flash again).
- A card updated from v1.1.1 or older stays EXT4 (Windows can't open it
  without extra software).

## System

- **The MustardOS theme's main menu has a moving background** (v2.0.0). It uses
  about a third of one processor core while the main menu is open: to save
  battery, set Configuration → Customisation → Video Wallpaper to Static.
- **Some texts of the new tasks are in English** (their questions and
  results), whatever the menu's language.
- **RetroArch asks for Fn+Start twice** to close a game: the first press only
  shows its own notice.
- **Sound:** rarely, sound stops in the menu until the next game starts
  (the system repairs it before each game). 200 % volume (overdrive)
  distorts, as in MustardOS.
- After waking from sleep inside a game, Wi-Fi and Bluetooth come back
  about 10 to 15 seconds later.
- While a game is copied over Wi-Fi (SFTP), the menu can stall for
  seconds at a time: the card writes at about 3 MB/s and the menu waits
  for it whenever it reads or saves something. It is back to normal when
  the copy ends. Copy big games on a PC, or don't play during a copy.
  A very large transfer over Wi-Fi (several GB) can also pause for a few
  minutes and then go on by itself; under investigation.
- Menus not yet tested on this port: Device Link (cable only: two
  USB-Ethernet adapters; never connect two R36S USB-C ports directly),
  Proxy Settings, a static IP address on Wi-Fi (Wired Network's was
  tested).
- **Web Dashboard:** `http://muos.local` needs a computer or phone that
  resolves `.local` names (mDNS: Linux, macOS, Windows 10 and later, iPhone,
  Android 12 and later). Otherwise open the address with numbers that the
  Web Services screen shows next to the service.
- Updating through Wi-Fi or the Task Toolkit replaces the system
  partition and the kernel; a new boot loader (rare) needs a full reflash.
- **An update on the console needs free space on the card** (one with the
  [installer app](https://github.com/laurorual/MustardOS-R36S-Installer) needs none): about 1.8 GB for Check
  for Online Update, 1.3 GB for Install Firmware Update. Versions up to
  v1.3.2 ask for 2.8 GB and 2.3 GB, and on exFAT and FAT32 cards each
  update lost 1 GB of the card (v1.3.2.1 gives it back at its first
  start). Up to v1.3.1 a full card shows
  "Download failed: … need 2.8 GB free on the card", which looks like a
  network problem: delete or move some games and try again. Later
  versions say how much to free.
- **On v1.1.0 only:** its automatic updater runs in the background with
  Wi-Fi on. Don't start Install Firmware Update while it is downloading
  (the first minutes after a start with Wi-Fi, when a new release is out):
  both unpack into the same file and the update falls back to the old
  system at the restart. Turn Wi-Fi off first, or let the automatic
  update finish. From v1.1.1 on, updates over Wi-Fi only start from
  Task Toolkit → Check for Online Update.
