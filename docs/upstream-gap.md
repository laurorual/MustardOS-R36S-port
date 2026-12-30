# Upstream gap

What the current stable MustardOS has and the port lacks, against the
pin (**2612 Supernova** with its patch `d6fe7afd8`: frontend `95a0250522`,
internal `d6fe7afd8c`, `upstream-revisions.txt`; v2.0.0, M25). The full 2606 inventory of 2026-11-28, closed by
M14–M20 (v1.1.3), is in
[archive/upstream-gap-2026-11.md](archive/upstream-gap-2026-11.md).

## Open

- **Never tested on the port** (compiled in, no T2/T3): Pickles Netplay,
  RetroAchievements, cheats, run-ahead, macros/turbo, text manuals;
  launch splashes, passcode, kiosk, Proxy
  Settings and a static IP on Wi-Fi; Device Link with a second console; USB
  Function (MTP/ADB) with a PC on the 5.10 kernel (its programs start and stop
  there; stable on 4.4).
- **Not taken:** `fixdisk.sh` (the port's S89 checks the card);
  Connect on Wake off (the port's sleep unbinds the Wi-Fi dongle and
  always reconnects; changing it needs the sleep path reworked); Hebrew
  and Maltese (upstream lists them without a translation).
- **Pinned on purpose** (older than upstream's builds): the PPSSPP core,
  yabasanshiro, puae2021, Flycast 2.7. All are options since v1.3.3: the
  defaults for DC, PSP, PS1 and Saturn are not upstream's (roadmap P3).

## Shown as "Unavailable" (no hardware)

HDMI, RGB lighting, rumble motor, lid, eMMC, D-pad swap (stick-less
boards only), Advanced → LED (an on/off LED during content; these LEDs
only change colour: the port drives them for the low battery). Checked
against dArkOSen on 2026-12-01: colour temperature and the centre LED
were wrongly in this list and now work.

## Replaced by the port

init (`S99muos.sh` → the port's `init.d`), suspend (`muos-suspend`), the
charge screen's start (`muos-charge` runs upstream's `muxcharge` when the
charger started the console; awake, the charging fake sleep), the boot guard
(crash-loop brake and boot-slot fallback), firmware updates (the port's
update tasks), the standalone launchers (`ext-*` → `muos-<emulator>`),
bootlogo management (not wanted).

## Taken from upstream's main after the pin

Seven fixes under the port's patches (`port/patches/supernova/upstream/`): the
music volume in Customisation, box art flicker, the network scan bar, the crash
alert, fonts of the language themes, translatable application names, contrast.

## Upstream after the pin

Arrives with the next stable release (roadmap interrupt rule). State of
2026-12-30: main has 11 (frontend) and 10 (internal) commits after the patch
`d6fe7afd8`, no newer 2612 patch:

- frontend `439c6fd5be`: C and Z buttons in Pickles, stick inversion, new devices;
- internal: Wi-Fi speed (`7d30669b`) and ADB (`7500ace0`) fixes: not needed, the
  port has its own network worker and USB Function;
- muos.dev roadmap: Bluetooth PIN pairing, Game Boy link on one screen.
