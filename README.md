# MustardOS for R36S/R35S (unofficial port)

<img width="1419" height="1064" alt="image" src="https://github.com/user-attachments/assets/fe3859d4-bfe0-4de9-bff4-a12003516e8c" />


[MustardOS](https://muos.dev) (muOS) for the RK3326 R36S and R35S
handhelds: a complete card image that boots straight to the MustardOS
menu.

> **Unofficial port. Not made, approved or supported by the MustardOS
> team.** Ask for help only in this repository's
> [issues](https://github.com/laurorual/MustardOS-R36S-port/issues),
> never on the MustardOS Discord, forum or GitHub.

Português (Brasil): [README.pt-BR.md](docs/README.pt-BR.md).

## Install

Use the [**MustardOS R36S Installer**](https://github.com/laurorual/MustardOS-R36S-Installer), our app for PC and Android. It
downloads the newest version, writes the card and checks it.

<img src="https://raw.githubusercontent.com/laurorual/MustardOS-R36S-Installer/main/docs/app.png" width="360" alt="The installer app, ready to update a card">

| Your device | Download |
|---|---|
| Linux PC | [x86_64.AppImage](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-x86_64.AppImage) |
| Windows 10 or 11 PC (experimental) | [windows-setup.exe](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-windows-setup.exe) |
| Android phone (8 or newer) with a **USB card reader** | [android.apk](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-android.apk) |

1. Keep the console's original card. Put another microSD (8 GB or more)
   in the reader and open the app. **Everything on that card will be
   erased.**
2. Press **Install** and choose your console. Not sure? Start with
   "Original R35S or R36S (Panel 0)".
3. Put the card in slot 1 and power on. The first start asks how to
   format the card's storage: **exFAT** is the usual choice (games copy
   straight to its `ROMS` folders from any PC).

**The screen stays black?** Put the card back in the reader, press
**Change the console model** and try another one. Nothing has to be
installed again.

On a Mac, or if you prefer balenaEtcher, Rufus or Raspberry Pi Imager:
[install without the app](docs/install.md#without-the-app). Full guide:
[docs/install.md](docs/install.md).

## Update

Games, saves, settings and the chosen model stay.

- **With Wi-Fi on the console:** Applications → Task Toolkit → Check for
  Online Update.
- **Without Wi-Fi:** put the card in your PC or phone, open the
  [installer app](https://github.com/laurorual/MustardOS-R36S-Installer) and press **Update**.

No games or BIOS files are included.

## What works

Tested on the port's own devices:

| | |
|---|---|
| Consoles | R35S/R36S **Panel 0** (default); R36S clone **R36S-V12 2023-08-18 Variant 1 Panel 3 A** (on the 4.4 kernel) |
| System | MustardOS **2612 Supernova** on a Linux 5.10 kernel with Vulkan (4.4 one menu option away); menu styles, themes, languages, sleep, battery, charging, headphones, volume and brightness, colour temperature, centre LED settings, undervolt, online update |
| Games | About 30 libretro cores (NES to PlayStation, N64, arcade, DOS, ScummVM) and standalone emulators for PSP, PlayStation, NDS, Dreamcast and Saturn; PortMaster; Scrappy (artwork scraper); PICO-8 (Picante8, or your own official PICO-8) |
| Storage | Card in slot 1 (system and games); a second card in slot 2 for games |
| Wi-Fi | USB adapters with **Realtek RTL8821CU**, **RTL8822BU** or **RTL8812AU** (most R36S have no internal Wi-Fi) |
| Wired | An Android phone's USB tethering on the USB-C port (Connectivity → Wired Network: DHCP or static) |
| Bluetooth | Through the RTL8821CU adapter: headsets, speakers, controllers |

Experimental (not tested, feedback welcome):

- **Other models** in the model selector: 22 more R36S boards and 12 more
  clones ("(clone)" in their names). The clones on the 5.10 kernel.
- **Built-in Wi-Fi** of the R36S-V30 (RTL8188EUS): works for a user.
- **Other USB Wi-Fi chips:** Realtek RTL8188EU/FTV, RTL8192CU, RTL8723BU,
  RTL8723DU, RTL8821AU, RTL8192SU (4.4 kernel only), RTL8723AU, RTL8187; MediaTek MT7601U;
  Ralink RT5370 and RT73 families; Atheros AR9271 (5.10 kernel only). Bluetooth of other Realtek adapters.
- USB Ethernet adapters (Connectivity → Wired Network) and Device Link;
  USB Function (MTP, ADB) on the 5.10 kernel (stable on 4.4).

> **USB-C (OTG) port caution:** this port always puts out 5 V (the
> hardware gives software no switch for it). With USB Function (MTP, ADB)
> connected to a PC, unplug the charger from the DC port first, and never
> connect the USB-C port to another console's USB-C port.

Not supported: R36S-V20 2025-05-18 and any console with the RK3326-S
(PX30S) chip, Y3506 ("soysauce") boards, R50S, 720p and 1024x768 screens.

Every model and adapter with its status (tested, reported by users,
untested): [docs/supported-devices.md](docs/supported-devices.md).

Questions (Wi-Fi drops, no Fn button, Bluetooth…): [FAQ.md](FAQ.md).
Known issues: [docs/known-issues.md](docs/known-issues.md). Tried
another model or adapter? Open an
[issue](https://github.com/laurorual/MustardOS-R36S-port/issues) with
the model or the adapter's chip and whether it worked.

## Licences

The port's code is MIT ([LICENSE](LICENSE)); every other component and
its licence: [docs/LICENSING.md](docs/LICENSING.md). The MustardOS name
and themes are CC BY-NC 4.0, included with the MustardOS team's
permission. Some cores are for non-commercial use only: **this firmware
must not be sold.** Each release carries its complete source. See
[NOTICE](NOTICE).

## Building

Rootless containers (Buildroot and pinned toolchains):
[docs/procedures.md](docs/procedures.md).

## Thanks

The **MustardOS team** made the OS that this port is built on: antikk, bitter_bizarro, corey, xonglebongle and [everyone who contributes to it](https://muos.dev). The menu, the look, the tools and the idea are theirs. If you like it, support them at [muos.dev](https://muos.dev).

This port also stands on the work of:

| | |
|---|---|
| Kernel and hardware | [christianhaitian](https://github.com/christianhaitian/dArkOS) (dArkOS, 4.4 kernel and U-Boot), [djparentx](https://github.com/djparentx/dArkOSen-R36S) (dArkOSen, DavOS 5.10 kernel), [lcdyk0517](https://github.com/lcdyk0517/arkos4clone) (arkos4clone), [ROCKNIX](https://github.com/ROCKNIX/distribution), and the authors of the USB Wi-Fi drivers: [morrownr](https://github.com/morrownr), [kelebek333](https://github.com/kelebek333), [lwfinger](https://github.com/lwfinger) |
| PSP | [PPSSPP](https://github.com/hrydgard/ppsspp) (Henrik Rydgård), DavPSP ([djparentx](https://github.com/djparentx)), build by [jokubasver](https://github.com/jokubasver) |
| PlayStation | [DuckStation](https://github.com/stenzek/duckstation) (stenzek), DavStation ([djparentx](https://github.com/djparentx)), PCSX ReARMed ([notaz](https://github.com/notaz)) |
| Nintendo 64 | [Mupen64Plus](https://github.com/mupen64plus), [GLideN64](https://github.com/gonetz/GLideN64) (gonetz), [Mupen64Plus-pirry](https://github.com/pirrypirrypirry/Mupen64Plus-pirry-release) (pirrypirrypirry, on beebono's work) |
| Nintendo DS | DraStic (Exophase), [advanced_drastic](https://github.com/trngaje/advanced_drastic) (trngaje), [DSperate](https://github.com/beebono/DSperate) (beebono), [melonDS](https://github.com/melonDS-emu/melonDS); DraStic layout art: [steward-fu](https://github.com/steward-fu/nds), 河馬, 皓, CrazySiz, 雯瑾文曦, Dana, FlyHoney, 背包胖熊, 小凱, Schmurtz, Totofaki, XK, tGecko, Aemiii91 |
| Dreamcast | [Flycast](https://github.com/flyinghead/flycast) (flyinghead), DavCast ([djparentx](https://github.com/djparentx)), build by jokubasver |
| Saturn | Yaba Sanshiro ([devMiyax](https://github.com/devmiyax)), [YabaSanshiro-pirry](https://github.com/pirrypirrypirry/yabasanshiro-pirry) (pirrypirrypirry) |
| Nintendo 3DS | [Pocket Native](https://github.com/whovian64/pocket-native) (whovian64) |
| Other systems | [RetroArch / libretro](https://github.com/libretro/RetroArch), [ScummVM](https://github.com/scummvm/scummvm), [FinalBurn Neo](https://github.com/finalburnneo/FBNeo), MAME, [mGBA](https://github.com/mgba-emu/mgba), gpSP, [arqGBA](https://github.com/Arqulation/arqGBA), [Snes9x](https://github.com/snes9xgit/snes9x), [Genesis Plus GX](https://github.com/ekeeke/Genesis-Plus-GX), [PicoDrive](https://github.com/notaz/picodrive), [Gearsystem](https://github.com/drhelius/Gearsystem) (drhelius), [DOSBox Pure](https://github.com/schellingb/dosbox-pure), [fake-08](https://github.com/jtothebell/fake-08), and the authors of every other core |
| Ports and tools | [PortMaster](https://github.com/PortsMaster/PortMaster-GUI), [Scrappy](https://github.com/saitamasahil/scrappy), [Syncthing](https://github.com/syncthing/syncthing), [ttyd](https://github.com/tsl0922/ttyd), [Buildroot](https://buildroot.org) |

The complete list, with versions and licences: [docs/LICENSING.md](docs/LICENSING.md). Thank
you as well to everyone who tests other models and reports back. Someone
missing? Tell us in an [issue](https://github.com/laurorual/MustardOS-R36S-port/issues).

None of these projects makes, approves or supports this port.
