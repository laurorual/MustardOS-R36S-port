# Upstream gap

What the current stable MustardOS has and the port lacks, against the
pin (frontend `5e8635b`, internal `550cc58` = **2606.0 Andromeda**,
`upstream-revisions.txt`). The full inventory of 2026-11-28, closed by
M14–M20 (v1.1.3), is in
[archive/upstream-gap-2026-11.md](archive/upstream-gap-2026-11.md).

## Open

- **Never tested on the port** (compiled in, no T2/T3): Pickles Netplay,
  RetroAchievements, cheats, run-ahead, macros/turbo, text manuals;
  screensavers, launch splashes, passcode, kiosk, Community News; Proxy
  Settings and a static IP on Wi-Fi; Direct Link with a second console; USB
  Function (MTP/ADB) on the 5.10 kernel (stable on 4.4). (Theme downloader: the user downloaded and
  applied themes, 2026-12-18.)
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

## Upstream after the pin

Arrives with the next stable release (roadmap interrupt rule):

- **2612 Supernova** (released 2026-12-27, internal `3b415fa0b` + the patch `d6fe7afd8`; this list is from before the release): performance levels
  instead of governors (`mucpu`), animated launch splashes, Blank and
  user-video screensavers, Pickles/Wasabi hotkeys without MENU,
  WebP/QOI/TGA overlays, ADB and MTP USB functions, dashboard upload
  progress, RetroArch save import, Direct Link renamed Device Link,
  Community News removed; the frontend ported to SDL3 with an SDL2
  fallback (2026-12-17), which the port will have to absorb.
- main (2026-11-25): the Chutney reader, the muaudio daemon, JSON theme
  layouts and main-menu styles, lower idle/sleep power.
- muos.dev roadmap: dashboard translations, Bluetooth PIN pairing, Game
  Boy link on one screen.
