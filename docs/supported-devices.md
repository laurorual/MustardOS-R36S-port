# Supported devices

Português (Brasil): [supported-devices.pt-BR.md](supported-devices.pt-BR.md).

What to expect on each console and adapter: what we tested, what users reported, and what should work but nobody has tried yet. Choose your model as the [install guide](install.md#another-model-or-a-clone) shows.

| Status | Meaning |
|---|---|
| ✅ Tested | tested by us on our own devices |
| 🟢 Works | a user reported it working (see the issue) |
| 🟡 Partial | works, with a catch (see the note) |
| ⚪ Untested | should work (the system has its DTB or driver), nobody reported yet |
| ❌ Not supported | does not run this system |

## Consoles and models

### R36S and related boards

| Model (as in the selector) | Status | Notes |
|---|---|---|
| **R36S-V12 2023-08-18 Panel 0** | ✅ Tested | The default (no selection needed). Our R35S, both kernels. |
| HL-R36H-V20 2024-05-18 | 🟢 Works | An R36H runs it (V20 or V21 not reported). No Menu button: use Configuration → General → Fn Button Substitute (confirmed on v1.3.1, with phone USB tethering and the online update). (issue [#1](https://github.com/laurorual/MustardOS-R36S-port/issues/1), [#2](https://github.com/laurorual/MustardOS-R36S-port/issues/2), [#6](https://github.com/laurorual/MustardOS-R36S-port/issues/6)) |
| HL-R36H-V21 2024-11-18 | 🟢 Works | An R36H runs it (V20 or V21 not reported). No Menu button: use Configuration → General → Fn Button Substitute (confirmed on v1.3.1, with phone USB tethering and the online update). (issue [#1](https://github.com/laurorual/MustardOS-R36S-port/issues/1), [#2](https://github.com/laurorual/MustardOS-R36S-port/issues/2), [#6](https://github.com/laurorual/MustardOS-R36S-port/issues/6)) |
| R36S-V12 2023-08-18 Panel 4 | 🟢 Works | v1.3.0, 4.4 and 5.10 kernels, with an RTL8821CU adapter. (issue [#4](https://github.com/laurorual/MustardOS-R36S-port/issues/4)) |
| R36S-V30 2025-18-11 2603 | 🟡 Partial | Screen and controls work (also on boards marked 2552). Built-in Wi-Fi: found since v1.3.1, connects to a phone hotspot, not yet to the reporter's router. (issue [#3](https://github.com/laurorual/MustardOS-R36S-port/issues/3)) |
| HL-R46H-V22 2026-03-12 | ⚪ Untested |  |
| R36S-V12 2023-08-18 Panel 4 (vfp 16, test) | ⚪ Untested | A test timing of Panel 4; pick it only if Panel 4 shows a glitch. |
| R36S-V21 2024-12-18 2503 | ⚪ Untested |  |
| R36S-V21 2024-12-18 2529 | ⚪ Untested |  |
| R36S-V21 2024-12-18 2537 | ⚪ Untested |  |
| R36S-V21 2024-12-18 2544 | ⚪ Untested |  |
| R36S-V21 2024-12-18 2547 | ⚪ Untested |  |
| R36S-V21 2024-12-18 2550 | ⚪ Untested |  |
| R36S-V21 2024-12-18 2551 | ⚪ Untested |  |
| R36S-V21 2024-12-18 2552 | ⚪ Untested |  |
| R36S-V21 2024-12-18 2604 | ⚪ Untested |  |
| R36S-V22 2024-12-18 | ⚪ Untested |  |
| R36S-V22 2024-12-18 2534 | ⚪ Untested |  |
| R36S-V22 2024-12-18 2535 | ⚪ Untested |  |
| R36S-V22 2024-12-18 2545 | ⚪ Untested |  |
| R36S-V22 2024-12-18 2548 | ⚪ Untested |  |
| R36S-Y02 2024-12-18 | ⚪ Untested |  |
| R36XX-V21 2024-12-18 | ⚪ Untested |  |
| RK3326-D3 | ⚪ Untested |  |

### Clones

Clone names end in "(clone)" in the model selector. With the 5.10 kernel (the default), the volume buttons of the clones, and the sticks of some models, work from v1.3.4.2 on.

| Model (as in the selector) | Status | Notes |
|---|---|---|
| R36S-V12 2023-08-18 Variant 1 Panel 3 A (clone) | ✅ Tested | Our clone unit, 4.4 kernel (the unit is gone: later versions are not tested on it). |
| R36S-V12 2023-08-18 Variant 1 Panel 8 A (clone) | 🟢 Works | v1.3.4.1: buttons, sticks, sound and sleep. The volume buttons need v1.3.4.2. (issue [#12](https://github.com/laurorual/MustardOS-R36S-port/issues/12), [#13](https://github.com/laurorual/MustardOS-R36S-port/issues/13)) |
| R36S-V12 2023-08-18 Variant 2 Panel 1 A (clone) | 🟢 Works | v1.3.4.1, on a board marked R36S-V20 2025-12-05 2604. The sticks and the volume buttons need v1.3.4.2. (issue [#11](https://github.com/laurorual/MustardOS-R36S-port/issues/11)) |
| G80C-MB V1.1-20250319 Panel 8 (clone) | ⚪ Untested |  |
| G80C-MB V1.1-20250319 Panel 9 (clone) | ⚪ Untested |  |
| G80CA-MB V1.2-20250422 Panel 8 (clone) | ⚪ Untested |  |
| G80CA-MB V1.2-20250422 Panel 9 (clone) | ⚪ Untested |  |
| G80CA-MB V1.2-20250423 Panel 8 (clone) | ⚪ Untested |  |
| G80CA-MB V1.2-20250423 Panel 9 (clone) | ⚪ Untested |  |
| G80CA-MB V1.3-20251212 Panel 8 (clone) | ⚪ Untested |  |
| R36S-V12 2023-08-18 Variant 2 Panel 1 (clone) | ⚪ Untested |  |
| R36S-V12 2023-08-18 Variant 2, Y3506 2601 panel (test) (clone) | ⚪ Untested | New in v2.0.1, not tried on a real console yet: for clones on which Variant 2 Panel 1 A shows no picture and whose original DTB has the panel of the Y3506 2601. (issue [#24](https://github.com/laurorual/MustardOS-R36S-port/issues/24)) |
| R36S-V12 2023-08-18 Variant 3 Panel 3 (clone) | ⚪ Untested |  |
| R36S-V12 2023-08-18 Variant 3 Panel A (clone) | ⚪ Untested |  |

### Not supported

- R36S-V20 2025-05-18 (clone; the original card's DTB is `rf3536k3ka.dtb`). The HL-R36H-V20 and the R36S-V20 2025-12-05 are other boards and work (the second as Variant 2 Panel 1 A, even though its DTB has the same file name).
- Any console with the RK3326-S chip (also marked PX30S), such as the GKD Pixel 2 and the later GameMT E6: this system's bootloader does not start on it.
- Y3506 ("soysauce") boards
- R50S
- 720p and 1024x768 screens

## Wi-Fi and Bluetooth adapters

Most R36S have no built-in Wi-Fi: use a USB adapter on the USB-C port. The chip matters, not the brand; the USB ID (`lsusb` on a PC) tells the chip.

| Chip | USB ID | Product | Radios | Kernels | Status | Notes |
|---|---|---|---|---|---|---|
| RTL8821CU | `0bda:c820` | generic "802.11ac NIC" | Wi-Fi + Bluetooth | 4.4, 5.10 | ✅ Tested | Our bench adapter. Bluetooth: headsets, speakers, controllers. |
| RTL8821CU | `0bda:c811` | generic | Wi-Fi + Bluetooth | 4.4, 5.10 | 🟢 Works | Dropped off USB with power save on; off by default since v1.3.1. (issue [#4](https://github.com/laurorual/MustardOS-R36S-port/issues/4)) |
| RTL8822BU | `2357:0115` | TP-Link "802.11ac NIC" | Wi-Fi | 4.4, 5.10 | ✅ Tested | 5 GHz works. |
| RTL8812AU | `2357:0101` | TP-Link Archer T4U AC1200 | Wi-Fi | 5.10 | ✅ Tested |  |
| RTL8188FTV | `0bda:f179` | LB-Link BL-WN151 | Wi-Fi | 4.4 | 🟢 Works | On an R36H, v1.3.0. (issue [#2](https://github.com/laurorual/MustardOS-R36S-port/issues/2)) |
| RTL8188EUS | `0bda:8179` | built into the R36S-V30 | Wi-Fi | 5.10 | 🟢 Works | Since v1.3.1.1 (WPA2/WPA3 routers, full speed). (issue [#3](https://github.com/laurorual/MustardOS-R36S-port/issues/3)) |
| RTL8723DU | `0bda:d723` | generic "WiFi+Bluetooth 4.2" | Wi-Fi + Bluetooth | 5.10 | 🟢 Works | On an R36H, since v1.3.1.1: Wi-Fi and Bluetooth together. Drops off USB when the console's battery is low (about 30 %): keep the charger plugged in. (issue [#7](https://github.com/laurorual/MustardOS-R36S-port/issues/7)) |
| Other Realtek: RTL8188EU/FTV, RTL8192CU, RTL8723BU, RTL8821AU, RTL8723AU, RTL8187; RTL8192SU (4.4 only) |  |  | Wi-Fi |  | ⚪ Untested | Bluetooth of Realtek adapters other than the RTL8821CU: untested. |
| MediaTek MT7601U; Ralink RT5370 and RT73 families; Atheros AR9271 (5.10 only) |  |  | Wi-Fi |  | ⚪ Untested |  |

## Other connections

| Connection | Status | Notes |
|---|---|---|
| Second card (slot 2) for games | ✅ Tested |  |
| Android phone's USB tethering (USB-C port) | ✅ Tested | Connectivity → Wired Network: DHCP or static. |
| USB Ethernet adapters | ⚪ Untested |  |
| USB Function (MTP, ADB) with a PC | ✅ Tested | Stable on the 4.4 kernel; not yet tested on 5.10. Unplug the charger from the DC port first. |
| Direct Link (two USB Ethernet adapters) | ⚪ Untested | Never connect two consoles' USB-C ports directly. |

## Tried another model or adapter?

Open an [issue](https://github.com/laurorual/MustardOS-R36S-port/issues) with the model (or the adapter's chip and USB ID), the port version and the kernel, and what worked. Your report moves it up this list.
