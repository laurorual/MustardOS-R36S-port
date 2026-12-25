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

1. Download the latest `MustardOS-R36S-port-<version>.img.xz` from the
   [releases](https://github.com/laurorual/MustardOS-R36S-port/releases).
2. Write it to a microSD card (8 GB or more) with balenaEtcher, Rufus or
   Raspberry Pi Imager. This erases the card.
3. **Not an R35S/R36S with Panel 0?** Open the card's boot partition on
   the PC and run `select-model.bat` (Windows), `select-model.command`
   (macOS) or `sh select-model.sh` (Linux), then pick your model (not
   sure which? the [R36S DTB tools](https://r36s.dpdns.org/dtbTools.html)
   help identify it).
4. Put the card in slot 1 and power on. The first start asks how to
   format the card's storage: **exFAT** is the usual choice (games copy
   straight to its `ROMS` folders from any PC).

Full guide, storage choices and model selection:
[docs/install.md](docs/install.md).

**Updates** (games, saves, settings and the chosen model stay): with Wi-Fi, Applications →
Task Toolkit → Check for Online Update. Without Wi-Fi, copy the release's
`.p2.img.gz` and `.p2.img.sha256` to `MUOS/update` on the card, then
Applications → Task Toolkit → Install Firmware Update.

No games or BIOS files are included.

## What works

Tested on the port's own devices:

| | |
|---|---|
| Consoles | R35S/R36S **Panel 0** (default); R36S clone **R36S-V12 2023-08-18 Variant 1 Panel 3 A** (on the 4.4 kernel) |
| System | Linux 5.10 kernel with Vulkan (4.4 one menu option away); MustardOS menu, themes, languages, sleep, battery, charging, headphones, volume and brightness, colour temperature, centre LED settings, undervolt, online update |
| Games | About 30 libretro cores (NES to PlayStation, arcade, DOS, ScummVM) and standalone emulators for PSP, PlayStation, NDS, N64, Dreamcast and Saturn; PortMaster; Scrappy (artwork scraper); PICO-8 (Picante8, or your own official PICO-8) |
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
- USB Ethernet adapters (Connectivity → Wired Network) and Direct Link;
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
