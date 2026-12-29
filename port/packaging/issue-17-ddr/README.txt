Test for issue #17: more of your board's memory, for MustardOS R36S/R35S.

USE A SPARE SD CARD, not the one you play with. This test changes the
program that starts the console. If your board doesn't like it, the console
won't start from this card: just write the card again.

1. Install MustardOS (v1.3.4.2 or later) on the spare card, choose your model,
   start the console once and wait for the menu.
2. Copy the MUOS folder from this zip to the card and join it with the one there.
3. On the console: Configuration, highlight General (don't open it), press X,
   choose I Understand and set User Init Scripts to Enabled.
4. Restart. The console restarts once more by itself.
5. In the menu, wait 3 minutes without starting a game. Look at the memory in Information, Device Details.
6. Send the file MUOS/log/issue17-ddr.log from the card.

If the screen stays black for more than 2 minutes: turn it off, put your
normal card back, and tell us.

idb-2.12.img: Rockchip's own files, unmodified (LICENSE.rockchip.txt).
