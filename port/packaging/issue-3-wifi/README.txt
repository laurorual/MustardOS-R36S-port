Test fix for GitHub issue #3 - MustardOS R36S port v1.3.1 only
==============================================================

For consoles with built-in RTL8188EU Wi-Fi (R36S-V30) that find the
network but can't connect to a WPA2/WPA3 router, or are slow on it.
Test 2: replaces the first test package (copy over it).

INSTALL
 1. Shut the console down, put the SD card in a computer.
 2. Copy both items from this zip's MUOS/init folder to MUOS/init on the
    card:  issue3-wifi.sh  and the folder  issue3-wifi
 3. On the console: Configuration > select General (don't open it) >
    press X (Advanced) > choose "I Understand" > User Init Scripts >
    Enabled > press B to save and leave.
 4. Restart the console and connect to the network.

REMOVE
 1. Set User Init Scripts back to Disabled (same screen), then shut down.
 2. Delete issue3-wifi.sh and the folder issue3-wifi from MUOS/init.
 The console is exactly as before: the fix works in memory only, and never
 writes to the system. Remove it when you install the next version (if you
 forget, it does nothing there).

CONTENTS
 issue3-wifi.sh              the script (MIT)
 issue3-wifi/wpa_supplicant  wpa_supplicant 2.12 (BSD, see COPYING.txt)
                             with wpa_supplicant.patch
 issue3-wifi/S89muos-data    adds the Wi-Fi connection events, without
                             passwords or names, to network-last.log (MIT)
 issue3-wifi/8188eu.ko       Realtek's RTL8188EU driver (GPL-2.0, see
                             GPL-2.0.txt) with 8188eu.patch
Source: https://github.com/laurorual/MustardOS-R36S-port
        https://w1.fi/releases/wpa_supplicant-2.12.tar.gz
        https://github.com/aircrack-ng/rtl8188eus
        (commit af3bf004458f76b7aec33e9ba552cd382ed1f5c3), built by
        port/scripts/build-kernel-510.sh in the first repository
