Test for GitHub issue #7 - MustardOS R36S port v1.3.1 only, kernel 5.10
=======================================================================

Wi-Fi for the RTL8723DU Wi-Fi + Bluetooth USB dongle.

INSTALL
 1. Shut the console down, put the SD card in a computer.
 2. Copy both items from this zip's MUOS/init folder to MUOS/init on the
    card:  issue7-wifi.sh  and the folder  issue7-wifi
 3. On the console: Configuration > select General (don't open it) >
    press X (Advanced) > choose "I Understand" > User Init Scripts >
    Enabled > press B to save and leave.
 4. Restart the console with the dongle plugged in, wait a minute, then
    open Connectivity.

REMOVE
 1. Set User Init Scripts back to Disabled (same screen), then shut down.
 2. Delete issue7-wifi.sh and the folder issue7-wifi from MUOS/init.
 The console is exactly as before: the test works in memory only, and never
 writes to the system. Remove it when you install the next version.

CONTENTS
 issue7-wifi.sh                 the script (MIT)
 issue7-wifi/8723du.ko          Realtek's RTL8723DU driver (GPL-2.0, see
                                GPL-2.0.txt) with 8723du.patch
 issue7-wifi/modules.alias.bin  v1.3.1's driver index plus this chip
 issue7-wifi/S89muos-data       adds the Wi-Fi connection events, without
                                passwords or names, to network-last.log (MIT)
Source: https://github.com/laurorual/MustardOS-R36S-port
        https://github.com/lwfinger/rtl8723du
        (commit ae03b0861351f72808405ddda80e8aab105bcfce), built by
        port/scripts/build-kernel-510.sh in the first repository
