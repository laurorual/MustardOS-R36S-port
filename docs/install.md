# Install guide

MustardOS for R36S/R35S is an **unofficial port**: the MustardOS team
does not support it. Questions and bug reports go to
https://github.com/laurorual/MustardOS-R36S-port/issues only.

Português (Brasil): [install.pt-BR.md](install.pt-BR.md).

## What you need

- An R36S or R35S, original or clone (choose your model as below). Tested
  so far on an R35S with the Panel 0 screen and on the clone "R36S-V12
  2023-08-18 Variant 1 Panel 3 A"; on other models the screen may stay
  black or garbled: nothing breaks, just put your old card back.
- A microSD card of 8 GB or more (a good brand; the card in slot 1 holds
  the system and your saves).
- One of these, with a microSD card reader:
  - a PC with Linux, or Windows 10 or 11 (the Windows app is
    experimental);
  - an Android phone (8 or newer) and a **USB** card reader. The phone's
    own card slot doesn't work;
  - a Mac: [without the app](#without-the-app).
- Optional: a USB Wi-Fi adapter (for SFTP, time sync, updates and, if it
  has it, Bluetooth); tested so far with the Realtek RTL8821CU (Wi-Fi and
  Bluetooth), RTL8822BU and RTL8812AU chips; the others are in the
  [list of adapters](supported-devices.md#wi-fi-and-bluetooth-adapters).
  A second microSD (FAT32 or exFAT) for ROMs in slot 2.

Keep your original card: installing erases the card you use.

## Install with the app

The [MustardOS R36S Installer](https://github.com/laurorual/MustardOS-R36S-Installer) downloads the newest version, writes
the card and reads it back to check it.

1. Download the app and open it:
   - **Linux:** [x86_64.AppImage](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-x86_64.AppImage).
     Allow it to run first (file properties → Executable). It asks for
     your password when it writes.
   - **Windows (experimental):** [windows-setup.exe](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-windows-setup.exe).
     If "Windows protected your PC" appears: More info → Run anyway.
   - **Android:** [android.apk](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-android.apk).
     Allow installing from this source.
2. Put the card in the reader and press **Install**. **Everything on the
   card will be erased.**
3. Choose your console ([not sure?](#another-model-or-a-clone)) and wait
   for "All done!".

No internet on that PC or phone? "Use a file I already downloaded" takes
the `.img.xz` file of any
[release](https://github.com/laurorual/MustardOS-R36S-port/releases).

## Another model or a clone

The usual choice is "Original R35S or R36S (Panel 0)". For any other
console, press **Another model or a clone** in the app and pick yours
(clones end in "(clone)"). If you don't know your model, the
[R36S DTB tools](https://r36s.dpdns.org/dtbTools.html) help identify it.

**The screen stays black, or the card moves to another console?** Put the
card back in the reader, press **Change the console model** and choose
another one. Games, saves and settings stay.

At the first start with another model the console restarts once by
itself to apply it; on a clone that takes about a minute and the
screen may stay black until the restart: don't press any button.
Keep headphones unplugged at that start: the system learns how the
headphone jack of your console reads.

## Without the app

For a Mac, or if you prefer another tool. If you installed with the app,
skip to [First start](#first-start).

1. From the [releases page](https://github.com/laurorual/MustardOS-R36S-port/releases)
   download `MustardOS-R36S-port-<version>.img.xz` and
   `MustardOS-R36S-port-<version>.img.xz.sha256`. Optional check on
   Linux/macOS: `sha256sum -c MustardOS-R36S-port-<version>.img.xz.sha256`.
2. Write the `.img.xz` file to the card with balenaEtcher, Rufus or
   Raspberry Pi Imager ("Use custom"). They decompress it themselves.
   On Linux without them:
   `xz -dc MustardOS-R36S-port-<version>.img.xz | sudo dd of=/dev/sdX bs=4M conv=fsync status=progress`
   (sdX = the card; check with `lsblk`).
3. Windows may offer to "format" the card afterwards: say **no** (its
   partitions are Linux partitions).
4. **Not an R35S/R36S with Panel 0?** Before the first start, open the
   card's small boot partition (MUOSDIAG) on the PC and run
   `select-model.bat` (Windows), `select-model.command` (macOS) or, on
   Linux, `sh select-model.sh` in a terminal there; type the number of
   your model. Run it again to change the model later.

## First start

1. Put the card in **slot 1** (the one the handheld boots from; on most
   units the slot marked TF1/INT) and power on. The boot logo shows
   "MustardOS R36S / R35S, unofficial port", then MustardOS's first-boot
   setup opens.
2. Set **Date and Time** and **Language**; **Profiles** and **Input
   Tester** (checks every button) are optional. **Shutdown** turns the
   handheld off without installing: the setup opens again at the next
   start.
3. **Install** asks how to format the card's storage (games, saves,
   settings):
   - **exFAT** (recommended): Windows, macOS and Linux read and write it,
     so games can be copied straight to the card's `ROMS` folders.
   - **FAT32**: every computer reads it, but no file can be larger than
     4 GB.
   - **EXT4**: copes best with a sudden power loss, but Windows cannot
     read it without extra software.

   The handheld restarts, the storage grows to the whole card and is
   formatted (a few seconds), and the MustardOS menu appears with the
   date, language and profile you chose.

   > **exFAT and FAT32 and power loss:** the settings, saves and the
   > firmware update area live on that same storage. These filesystems
   > have no journal: if the battery dies or the console is switched off
   > while it writes (saving a game, changing a setting, installing an
   > update), files can be damaged, and at worst the card needs to be
   > flashed again. Shut down from the menu, keep the battery charged, and
   > back up your saves.
4. Wi-Fi (adapter plugged in): Configuration → Connectivity → Wi-Fi
   Network.

## Add games and BIOS files

No games or BIOS files are included; use only dumps of games you own.

- **On a PC (exFAT or FAT32):** power the handheld off, put the card in
  the PC's reader and copy games into `ROMS/<system>` and BIOS files
  into `MUOS/bios` on its storage drive (the large one; leave the small
  boot drive alone). Eject the card before taking it out.
- **Over Wi-Fi (SFTP):** Configuration → Connectivity → Web Services →
  Secure File Transfer → on. Connect with FileZilla or WinSCP: SFTP,
  the handheld's IP address, port **2022**, user **muos**, password
  **muos**. Put games in `ROMS/<system>` and BIOS files in `MUOS/bios`.
- **On a second card (slot 2):** a FAT32/exFAT card with a `ROMS` folder
  (`ROMS/<system>`); its games appear in Explore Content with the ones
  on the main card. It can go in or out with the console on.
- **By USB cable (MTP, experimental):** in Configuration, leave the
  cursor on General and press X (Advanced), choose I Understand, press R1
  until the Storage section and set USB Function to MTP, with the Wi-Fi adapter out of the USB-C port; the
  card's storage shows up on the PC. **Unplug the charger from the DC
  port first:** the USB-C port always puts out 5 V, and the PC does too.
  Set USB Function back to Disabled to use the Wi-Fi adapter again.

Systems that need BIOS files: Sega CD (`bios_CD_U.bin`…), PC Engine CD (`syscard3.pce`), Dreamcast
(`dc/dc_boot.bin`, `dc/dc_flash.bin`), Saturn (`saturn_bios.bin`).
PlayStation works without one; a few games may need a real BIOS
(`scph5501.bin` or similar), which is used first when it is there.

## Updates

Only the system partition changes; games, saves and settings stay, and
so does the console model (and the undervolt choice). Nothing is
downloaded without asking.

- **With Wi-Fi:** Applications → Task Toolkit → "Check for Online Update"
  shows a newer release and asks before downloading it and before
  installing it. It shows its progress, restarts the device twice and
  takes about 10 minutes: keep it on, on the charger or with at least
  30 % battery. If the new system does not reach the menu, the next start
  returns to the previous one by itself.
- **Without Wi-Fi:** shut the console down from the menu, put its card in
  your PC or phone, open the [installer app](https://github.com/laurorual/MustardOS-R36S-Installer) and press **Update**.
  It needs no free space on the card. The app first saves the previous
  version on the PC or phone; to have it back, put the card in the same
  PC or phone again and press **Go back**.
- **Without Wi-Fi and without the app:** copy
  `MustardOS-R36S-port-<version>.p2.img.gz` and its `.p2.img.sha256` from
  the release into `MUOS/update` on the card (on a PC with an exFAT/FAT32
  card, or over SFTP), then Applications → Task Toolkit → "Install
  Firmware Update". It goes on as an update with Wi-Fi does.
- **Install from scratch** erases everything on the card: copy
  `MUOS/save` and `MUOS/pickles` off it first.

## Themes without Wi-Fi

Copy the theme (`.muxthm`) to the `ARCHIVE` folder on the card, next to
`ROMS` and `MUOS` (create it if it is not there: v1.3.4.1 and older do
not make it). Open it in Applications → Archive Manager, then choose it in
Configuration → Customisation → Theme Picker.

## PortMaster and PICO-8

- **PortMaster:** Applications → PortMaster downloads PC game ports made
  for Linux handhelds. Its first start installs PortMaster from its
  official release (Wi-Fi, about 25 MB; offline: copy `muos.portmaster.zip`
  from [PortMaster's releases](https://github.com/PortsMaster/PortMaster-GUI/releases)
  to `MUOS/update` first; create the folder if it is not there).
  Installed ports appear in the **Ports**
  system; Fn+Start quits a port. PortMaster, its runtimes and its ports
  come from the PortMaster project and their authors.
- **PICO-8:** carts (`.p8`, `.p8.png`) in `ROMS/PICO-8` play with the
  free Picante8 core (FAKE-08 is the other choice). If you own the
  official PICO-8, copy its Raspberry Pi download (`pico-8_*_raspi.zip`)
  to `MUOS/bios/pico8` and restart: choose the core "PICO-8 -
  Standalone" for the folder or a cart, and Applications gets
  **Splore**. The official PICO-8 is not included.

## Good to know

- Heavy systems (PSP, Dreamcast, Saturn, N64) run best on battery: the
  charger heats the SoC and the CPU slows down.
- Configuration → Danger Settings → Undervolt can lower the heat further;
  if games crash with it on, switch it off in the same place.
- Known issues: [known-issues.md](known-issues.md).
- Root password (SSH, off by default): `root`. Change it if you enable
  SSH.
