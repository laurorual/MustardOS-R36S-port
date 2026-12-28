Test fix for GitHub issues #11 and #13 - MustardOS R36S port v1.3.4.1 only
==========================================================================

For clone consoles (models ending in "(clone)") on the 5.10 kernel: volume
buttons that show the bar without changing the volume, sticks that do not
work or move the wrong way.

Test 3: replaces the earlier test packages. Copy the script over the old one;
the old folder issue13-clone-input can be deleted.

INSTALL
 1. Shut the console down, put the SD card in a computer.
 2. Copy both items from this zip's MUOS/init folder to MUOS/init on the
    card (create the init folder if it is not there):
    issue13-clone-input.sh  and the folder  issue13-clone-input-3
 3. On the console: Configuration > select General (don't open it) >
    press X (Advanced) > choose "I Understand" > User Init Scripts >
    Enabled > press B to save and leave.
 4. Restart the console from the menu.

REMOVE
 1. Set User Init Scripts back to Disabled (same screen), then shut down.
 2. Delete issue13-clone-input.sh and the folder issue13-clone-input-3 from
    MUOS/init.
 The console is exactly as before: the fix works in memory only, and never
 writes to the system. If you forget to remove it, it does nothing on the
 next version.

CONTENTS
 issue13-clone-input.sh             the script (MIT)
 issue13-clone-input-3/monitor.py   writes the stick and volume button
                                    values to MUOS/log/clone-input.log (MIT)
 issue13-clone-input-3/muinput      MustardOS's input program (GPL-3.0, see
                                    GPL-3.0.txt) with the port's patches and
                                    muinput.patch
Source: https://github.com/laurorual/MustardOS-R36S-port
        https://github.com/MustardOS/frontend (commit @FRONTEND@)
