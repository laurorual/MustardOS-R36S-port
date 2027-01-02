# FAQ

For MustardOS for R36S/R35S (unofficial port). Português (Brasil):
[FAQ.pt-BR.md](docs/FAQ.pt-BR.md).

Menu names below are the English ones; the full list of known problems
is in [docs/known-issues.md](docs/known-issues.md).

## Install and models

**What is the easiest way to install?**
With the [MustardOS R36S Installer](https://github.com/laurorual/MustardOS-R36S-Installer), our app for PC and Android: put
the card in the reader, press **Install**, choose your console and wait.
It downloads the newest version by itself. Downloads and steps:
[install guide](docs/install.md#install-with-the-app).

**Can I do it from my phone?**
Yes, with Android 8 or newer and a **USB card reader**, straight in
the phone or through a USB hub. The phone's own card slot doesn't work.
There is no app for iPhone.

**The screen stays black (or looks wrong) after installing.**
The console model on the card may be the wrong one. Put the card back in
the reader, press **Change the console model** in the app and try another
one; nothing has to be installed again. Not sure which model you have? The
[R36S DTB tools](https://r36s.dpdns.org/dtbTools.html) help identify it.
Without the app, see [Without the app](docs/install.md#without-the-app),
step 4.

**Can I open the card on Windows to copy games?**
Yes, if you chose **exFAT** (or FAT32) at the first start. EXT4 cards
need extra software on Windows. Games go in `ROMS/<system>`, BIOS files
in `MUOS/bios` ([Add games and BIOS files](docs/install.md#add-games-and-bios-files)).

**How do I update without losing my games and saves?**
They stay in every kind of update.

- **With Wi-Fi on the console:** Applications → Task Toolkit → Check for
  Online Update. Keep the console on the charger or above 30 % battery.
- **Without Wi-Fi:** shut the console down, put its card in your PC or
  phone, open the [installer app](https://github.com/laurorual/MustardOS-R36S-Installer) and press **Update**.

**Can I go back to the previous version?**
Yes, if you updated with the app: put the card in the same PC or phone
again and press **Go back**. Only the last version is kept there.

After going back from v2.0.0 to v1.3.4.3, games, saves and most settings
are as you left them. To have the settings exactly as they were before the
update, put the card in the PC, unpack `MUOS/port/backup-2606.tar.gz` into
`MUOS/port` (replace what is there) and copy your changed themes from
`MUOS/port/theme-old` to `MUOS/theme`.

**The update says there is not enough space, or "Download failed" with
Wi-Fi working.**
If the message says `need 2.8 GB free on the card` or `Not enough free
space`, the card is too full, not offline. Versions up to v1.3.2 need about
2.8 GB free on the card (2.3 GB for Install Firmware Update), later ones
1.8 GB (1.3 GB).

The quickest way out is the [installer app](https://github.com/laurorual/MustardOS-R36S-Installer): it needs no free
space on the card. Put the card in your PC or phone and press **Update**.

To stay with Wi-Fi, first get back the space earlier updates lost (next
question). Still not enough? Delete or move some games (big PSX, Dreamcast
or PSP files free space fastest), then run Check for Online Update again.
Your games, saves and settings are not touched by a failed attempt.

**How do I get back the card space that updates took?**
On exFAT and FAT32 cards, every update up to v1.3.2 left 1 GB of the card
taken, with no file to delete (EXT4 cards don't have the problem).

- **With room to update:** just update. v1.3.2.1 and later give the lost
  space back by themselves at the first normal start.
- **Without room to update:** update with the
  [installer app](https://github.com/laurorual/MustardOS-R36S-Installer), which needs no free space on the card. The
  lost space comes back at the first normal start.
- **Without room and without the app (v1.2.0 to v1.3.2):** use the script
  [free-update-space.sh](https://github.com/laurorual/MustardOS-R36S-port/releases/download/v1.3.2.1/free-update-space.sh):
  1. Copy it to the `MUOS/init` folder on the card.
  2. On the console, turn on **User Init Scripts**, which is in the
     Advanced settings:
     - In the main menu, open **Configuration**.
     - Leave the cursor on **General**, but don't open it: press **X**
       (Advanced).
     - In the warning, choose **I Understand** (the cursor starts on
       Cancel) and press **A**.
     - Press **R1** until you reach the **System** section.
     - Go down to **User Init Scripts** and press right to change it to
       **Enabled**.
     - Press **B** and choose **Save**.
  3. Restart and wait at the menu. The screen goes black for up to a
     minute and the console restarts by itself: don't switch it off
     meanwhile.
  4. Update. You can turn User Init Scripts off again, in the same place.

The script runs once and doesn't touch games, saves or settings. What it
did is in `MUOS/log/free-update-space.log` on the card.

## Buttons

**My console has no Fn/Menu button (R36H and others).**
Configuration → General → **Fn Button Substitute**: choose Hold Select
(Select held about half a second on its own acts as Fn; a quick tap and
Select combinations stay Select), L3 or R3. It works in the menu and in
games (Fn+Start, the in-game menu and so on).

**The volume keys or another button do nothing on my model.**
Try the 4.4 kernel: Applications → Task Toolkit → **Switch Kernel**
(run it again to come back to 5.10). Then please open an issue with your
model's name and what each kernel does.

## Wi-Fi

**Which Wi-Fi adapters work?**
Tested: Realtek **RTL8821CU**, **RTL8822BU** and **RTL8812AU** USB
adapters. Other chips in the [README](README.md#what-works) are
experimental. Most R36S have no internal Wi-Fi.

**Wi-Fi connects, then drops after a while (or keeps reconnecting).**
Turn off the adapter's power saving: Connectivity → Network Settings →
**Power Saving** → Disabled, then save. Some RTL8821CU adapters fall off
the USB port with it on (it is already off by default for the ones that
show up as `0bda:c811`). If that helps, please tell us your adapter's
name in an issue.

**Wi-Fi finds no networks.**
Plug the adapter straight into the USB-C port (no hub: the port gives
little power), wait a minute after power-on and scan again. After a
restart (not a power-off) an RTL8821CU sometimes fails to start: unplug
it and plug it back. If it still finds nothing, open an issue and attach
`MUOS/log/network-last.log` from the card (see below).

**How do I copy games over Wi-Fi? Which address do I use?**
Everything is in Configuration → Connectivity → Web Services, with the console
connected to Wi-Fi. Turn a service on: the list shows its address, and the
service's own screen also shows the `.local` address, the port, the username and
the password. The PC or phone must be on the same network.
- **Web Dashboard** (the easiest): type the address in a browser, something like
  `http://192.168.1.50` or `http://muos.local`. To upload or delete files it asks
  for the code under Connectivity → Web Dashboard Code.
- **Secure File Transfer**: in an SFTP app (FileZilla, WinSCP...), server
  `192.168.1.50`, port **2022**, username **muos**, password **muos**.
- **Secure Shell (SSH)**: `ssh root@192.168.1.50`, password **root**.

If `muos.local` doesn't open (some older Android phones), use the numbers.

**Can I use my phone's internet instead of Wi-Fi?**
Yes, with an Android phone: plug it into the USB-C port and turn on
**USB tethering** on the phone. Connectivity → Wired Network shows the
address. The phone charges from the console meanwhile, so the battery
runs down faster.

## Bluetooth

**There is no Bluetooth option, or it is dimmed.**
Bluetooth comes from a Wi-Fi + Bluetooth USB adapter (tested: the
RTL8821CU). It is dimmed until such an adapter is plugged in and ready;
it doesn't need a saved Wi-Fi network.

**My Bluetooth controller connects but doesn't control the game.**
In a game it is Player 2. Choose it for Player 1 in the game's pause
menu: Settings → Input → Port 1 → Controller.

## Sound

**No sound from the speaker on a clone or another model.**
Unplug the headphones and run Applications → Task Toolkit → Diagnostics
→ **Recheck Headphone Jack**.

## Games

**How do I set up a card for slot 2?**
Slot 2 is for games only; the system, BIOS files, saves and themes stay
on the card in slot 1. Format the second card with one partition in
**exFAT** (the usual choice), FAT32 or ext4; NTFS is not supported. Put
the games in a `ROMS` folder with one folder per system, named as on the
slot-1 card (`GBA`, `MD`, `PSX`...):

```
ROMS/
  GBA/
    game.gba
  MD/
    game.md
  PSX/
    game.chd
```

The console creates `ROMS`, `ARCHIVE` and `ports` on the card the first
time it reads it, and a card already laid out this way (from another
muOS device, for example) works as it is. Power off the console before
you take the card out.

**My PlayStation games are in `.zip` or `.7z` files. Is that fine?**
Yes (since v2.0.1, for Saturn games too). The first time you open one,
the console unpacks it to the card, which takes up to a minute and a half, and
asks whether to delete the zipped file, to save space, or keep it. From
then on the game opens at once. If you keep the zipped file and delete it
another day, the console asks what to do with the unpacked game. Small and
with no waiting at all: convert the disc to `.chd` on a PC.

**PSP, Dreamcast or Saturn games are slow.**
These are limited by the chip's heat. Play them on battery (charging
while playing heats the chip and slows it down); some heavy games stay
slow. Details in [known-issues](docs/known-issues.md#systems).

**Can it run Nintendo 3DS games?**
Some of them, through [Pocket Native](https://github.com/whovian64/pocket-native)
(a separate project, not an emulator). Put games you dumped yourself (`.3ds`,
`.cci` or `.cia`) in `ROMS/3DS` and open one from Explore → Nintendo 3DS. The first
time, the console downloads Pocket Native (about 35 MB, needs Wi-Fi) and
prepares the game, in about a minute; after that the game opens directly. In
its first minutes it also prepares graphics, so it can stutter. Tested with
Super Mario 3D Land, at full speed. Tap Fn for its menu (there, B confirms);
Fn+Start quits.

- No Wi-Fi? Copy `pocket-native-handheld-…-aarch64.zip` from its
  [releases](https://github.com/whovian64/pocket-native/releases) to
  `MUOS/update`. A newer version is installed the same way.
- Encrypted game? It may need your console's `aes_keys.txt` in `MUOS/bios/3ds`.

**How do I add Doom and RPG Maker games?**
- **Doom:** copy the `.wad` (`doom.wad`, `doom2.wad`, or a mod beside the game it
  needs) to `ROMS/DOOM`. For a mod with several files, make a folder whose name
  ends in `.doom` (`My Mod.doom`) with the game's `.wad` and all of the mod's
  files: the menu shows the folder as one game.
- **RPG Maker 2000 and 2003:** put the game's folder in a `.zip` and copy it to
  `ROMS/EASYRPG`. Save inside the game: its saves go to a folder beside the
  `.zip`. Newer RPG Makers (XP, VX, MV, MZ) don't work this way; some of their
  games are on PortMaster.

**Where did Core Management go?**
MustardOS removed it in 2612 Supernova (v2.0.0 of this port). Cores you
downloaded with it keep working. The cores and emulators for every system
come with the firmware; choose one with **X** (Options) on a game or folder →
**Content Core**. More programs are in Applications → Task Toolkit → Extras.

**How do I make a slow game faster?**
Since v2.0.0, press **X** (Options) on the game (or its folder) and open
**Performance**: one level sets the processor, graphics and memory together.
The defaults are already chosen for each system.

## Reporting a problem

**Where do I ask for help?**
Only in this repository's
[issues](https://github.com/laurorual/MustardOS-R36S-port/issues),
never to the MustardOS team (Discord, forum or GitHub): this port is not
theirs.

**What should an issue include?**
Your console's model (the one you chose when installing), the port's
version, the kernel (5.10 or 4.4), what you did and what happened. Logs
help a lot: Applications → Task Toolkit → Diagnostics → Run Diagnostics
saves a ZIP on the card to attach. Or shut down from the menu, put the
card in a PC and attach the file from `MUOS/log` that fits
(`network-last.log` for Wi-Fi and the network, `system/port.log` for
PortMaster ports).

**Can I sell consoles or cards with this firmware?**
No. Some of its emulators are licensed for non-commercial use only.
