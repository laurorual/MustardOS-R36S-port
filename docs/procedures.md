# Procedures

How to flash, build and update the firmware, and how the running system is
put together. Current state and the recovery image are in
[STATUS.md](STATUS.md); results of each milestone in
[milestones.md](milestones.md).

## Device access and card layout

- **Access:** `port/scripts/device.sh` locates the device by fingerprint:
  `find`, `id`, `run CMD`, `sh`, `sftp`, `scp` (device paths as
  `dev:/path`), `push`, `pull`, `reboot` / `poweroff` (both through init),
  `capture DIR`.
  - Identify the device by its host key, not its IP (DHCP, changes between
    boots): `SHA256:fDW+/iNaWgqPwqBtO/ESuKPSQHvYN1PSo2RHfilOxK0`.
  - Identify a boot by `/proc/sys/kernel/random/boot_id`.
- **test128 layout** (disk ID `4d554432`, 249872384 sectors):
  - Bootloader at sectors 64 / 16384 / 24576; boot records at sectors
    32 (main), 33 (previous), 34 (trial).
  - p1: FAT `MUOSDIAG`, 16 MiB+100 MiB, ro at `/boot`.
  - p2: ext4 root, 128 MiB+1 GiB (since m8b), ro at runtime.
  - p3: ext4 `MUOSDATA`, 1152 MiB to the end,
    rw at `/userdata`. 1 GiB in images; `flash-card.sh --grow` or the
    first boot (`muos-grow-p3`, since M3d) extends it.
  - **Public cards since M13 (decisions 50, 51):** the first boot's
    Install sizes and formats p3 instead: `muos-install-storage request
    FS` notes the choice, the next start's S89 runs `apply` before
    anything else uses p3 (state kept in RAM, p3 grown to the end, MBR
    type 83/07/0c, ext4 `MUOSDATA` only grown, exFAT `MustardOS`, FAT32
    `MUSTARDOS`; a fresh card only; a failed format falls back to ext4 and
    the first boot). Everything stays on p3 whatever the format; the shim
    (trial root), S89 and S90 mount it by type. Links on p3 go through
    `muos-link-or-bind` (a bind on exFAT/FAT32); the time zone is text on
    p3 with the link in `/run/muos/localtime` (frontend 0004). Developer
    images keep `boot/factory_reset` 0 (no first boot, p3 grown as
    before; `MUOS_FIRST_BOOT=1` for one that starts there). T1:
    `t1-install-storage.sh`; T2: `t2-first-boot.sh`.
- **original32:** no longer stock dArkOSen: it holds the public image for
  field updates (STATUS "Device and bench"). Never overwrite it.

## Flash with the host card reader (primary, since 2026-11-11)

`RECOVERY.img.zst` stands for the recovery image named in STATUS.md
(`dist/firmware/<name>.img.zst`); if it ever fails to boot, flash the
previous kept image the same way.

1. Power the device off and put its card in the USB reader on the host.
2. `lsblk -dno NAME,TRAN,SIZE,MODEL` (the reader shows `usb`, about 119 GiB
   for test128).
3. `port/scripts/flash-card.sh host /dev/sdX RECOVERY.img.zst --grow`
   - It accepts only a whole USB/removable/MMC disk (it refuses the
     internal `sda` and `nvme0n1`, partitions, an empty reader and a
     too-small card), shows model and size, asks `y`, then asks for sudo.
   - It unmounts the card, writes, re-reads with caches dropped, checks
     the SHA256 (`verified raw_sha256=…`), then grows p3 (`p3 grown and
     clean`).
4. Put the card in slot 1 (slot 2 empty), power on.

**Keep p3 across a reflash (M8, layout change):** a flash rewrites p3
(ROMs, saves, states, BIOS, Wi-Fi profile). With the card in the reader:
`port/scripts/card-p3.sh backup /dev/sdX` (p3 read-only → private
`build/m8/p3-backup/p3.tar`, MUOS/trial left out), the flash above with
`--grow`, then `port/scripts/card-p3.sh restore /dev/sdX` (file-count
check). Both use sudo. Delete the tar once the restored card is
T3-checked. (M8: 6539 entries, 5.5 GiB, ~15 min for all three steps.)

**Flash via dArkOSen (fallback, no reader; needs a card with stock
dArkOSen, which original32 no longer is):**
1. Power off. Put the dArkOSen card in slot 1 and the target card in slot 2.
   Boot, join Wi-Fi, and enable Remote services (Options).
2. On the host:
   `port/scripts/flash-card.sh darkosen <dArkOSen-IP> RECOVERY.img.zst --grow`
   - Enter the `ark` SSH password once and the sudo password once.
   - Same checks as above; the target is always slot 2 (`/dev/mmcblk1`).
3. Power off. Move the card to slot 1, leave slot 2 empty, power on.

## Build the firmware

About 50 min from scratch, minutes incrementally; rootfs in
`build/m3a/output`, the 4.4 kernel and U-Boot in `build/m3b`, the 5.10 kernel
in `build/m19/out` (`build-kernel-510.sh`, below).

0. Boot chain: `port/scripts/build-boot.sh all` (kernel incremental in
   `build/m3b/kernel-output`, U-Boot in `build/m3b/uboot-boot`; outputs
   and `SHA256SUMS` in `build/m3b/boot`). `kernel-ref` / `uboot-ref`
   rebuild the M2 card's `Image`/DTB/`uboot.img` and must match byte for
   byte (done once in M3b). `kernel` fails if `Module.symvers` changes
   (the modules are pinned inputs). Host tests: `port/scripts/t0-boot.sh`
   (U-Boot logic against mocks, record codec).
   Modules outside the pinned set (M20): `build-boot.sh extra-modules`
   builds the `# module:` lines of `m20-kernel-modules.fragment` (new
   ones like `usb_f_fs.ko`, or pinned ones a kernel patch changes, like
   `btrtl.ko`) into `build/m20/kmods`; the Image may differ only by its
   embedded config, so the pinned Image stays. Pin each module with
   `firmware-inputs.py pin-file`.
   The N64 core (decision 109) is the author's binary:
   `port/scripts/fetch-mupen64plus-pirry.sh` downloads the pinned release,
   checks it and pins it with its values and shader lists; `muos-n64-pirry`
   puts those in `MUOS/bios` and converts the Rice saves when a game opens.
   armhf userland (M20): `port/scripts/build-armhf.sh prepare | source |
   build | stage` (a second Buildroot, `build/m20/armhf`, ~8 GB); `stage`
   writes `build/m20/armhf/tree` (`/usr/lib32`, the arm32 libmali,
   `/etc/ld.so.cache`), pinned with `firmware-inputs.py pin-tree`.
   The idbloader (DDR + miniloader) and the trust image (BL31 + BL32) come
   from the M2 base image; all four payloads are rkbin files.
   `port/scripts/rkbin-trust.sh [IMAGE]` rebuilds the trust image from
   rkbin's BL31/BL32 and checks it equals sector 24576 (M4d: identical).
   Lint (T0): `build/tools/shellcheck -S warning` (static 0.10.0, M4e) on
   `port/scripts/*.sh` and the shipped shell scripts: warning-clean.
1. `port/scripts/build-image.sh prepare`, then `source` (network, only
   fetches what the cache lacks), then `build` (offline, detached;
   follow with `build-image.sh status` or
   `tail -f build/m3a/logs/build.log | grep --line-buffered '^>>>'`).
   - `build` checks that SDL2 registers its pipewire driver (the target's
     `/usr/libexec/muos-sdl-audio-probe --require pipewire` under qemu);
     on a clean tree it isn't (pipewire depends on sdl2), so it runs
     `sdl2-dirclean` + `all` and checks again (+~2 min).
   - `firmware-post-fakeroot.sh` (round 19) packs `/opt/muos/share/core`
     and `/opt/muos/share/emulator` into `core.sqfs` / `emulator.sqfs`
     (gzip) on Buildroot's filesystem copy only: the target keeps the
     files, so incremental builds and pins are unaffected. On the device
     the image's files are under `/run/muos/core-image` and
     `/run/muos/emulator-image` (the packs); `check-public-image.sh` reads
     them with `unsquashfs`.
2. `port/scripts/build-image.sh image <name>` → `dist/firmware/<name>.img.zst`
   plus `build/m3a/<name>.p2.img` (raw p2 for the trial root). It refuses
   an image whose SDL2 lacks the pipewire driver (qemu check, then
   `check-rootfs-contract.sh` on the p2 image). The boot chain comes from
   `build/m3b/boot`: U-Boot at 16384, the kernels on p1 under content
   names, records main = 5.10, previous = 4.4 (M19).
   - `image <name> --public` (M4a): the public variant, no developer
     identity (no Wi-Fi config, host key, authorized key; empty p3). Both
     variants set the root password (`MUOS_PUBLIC_ROOT_PASSWORD`, default
     `root`; developer images since m19c) for the menu's password SSH. It runs
     `check-public-image.sh` against the base p2's secrets and refuses to
     finish if anything leaks. Never boot it on the bench device unless
     the user can reflash: it has no SSH until enabled in the menu.
3. `port/scripts/retention.py add <name> "<reason>" <files>`

## Release

1. Licences: [LICENSING.md](LICENSING.md), `pending-licenses.json` and
   `port/scripts/third-party.sh` (rewrites THIRD-PARTY.txt; commit it)
   agree; `make-source-bundle.sh check` passes (`build-image.sh
   legal-info` first if `build/m3a/output/legal-info` is gone);
   `supported-devices.py check` passes (models.txt and the reports in
   `supported-devices.json` match `docs/supported-devices*.md`).
2. `build-image.sh image MustardOS-R36S-port-<version> --public`: also
   writes `<name>.img.xz` (+ `.sha256`, what users flash) and the update
   assets `<name>.p2.img.gz` + `<name>.p2.img.sha256`;
   `check-public-image.sh` runs inside (identity, licence states:
   the pinned Bluetooth firmware (since v1.1.3), unmodified libmali, DraStic with only the
   640x480 layout, THIRD-PARTY notice, update repository).
3. T2 the same p2 as a trial root on the bench (developer access stays),
   then T3 of the public card on a blank card with the user present.
4. `make-source-bundle.sh bundle build/release/<version>` (~2.5 GB),
   then `make-source-bundle.sh pack build/release/<version>
   MustardOS-R36S-port-<version>` (two stored zips under GitHub's 2 GiB
   asset limit, each with `SHA256SUMS`; delete the folder after). Attach:
   the `.img.xz` + `.sha256`, the p2 update assets, the source zips +
   `.sha256`; notes from `docs/release-notes.md` (English; the Portuguese
   text goes to `docs/releases/<version>.pt-BR.md`, committed before the
   tag). The agent can't push: it writes `build/release/publish-<version>.sh`
   (tag at the zips' commit) and the user runs it after their T3.
5. The installer app (`../MustardOS-R36S-installer`) offers a release as soon
   as it is this repository's "latest". It needs exactly one asset ending in
   `.img.xz` with the version in its name, and the partition layout of the
   cards in use. A release that changes the layout needs a new app first.

## Plan B: inject a component on the PC (decision 36, not used)

If an author asks to remove a closed component, the release can ship
without it and users add it before flashing, from its original source:

    xz -d MustardOS-R36S-port-<version>.img.xz
    port/scripts/prepare-image.sh check  MustardOS-R36S-port-<version>.img
    port/scripts/prepare-image.sh inject MustardOS-R36S-port-<version>.img [mali|drastic]

`inject` downloads into `~/.cache/mustardos-r36s-planb` (`PLANB_CACHE`),
checks every file against `port/packaging/planb-components.txt` (143
SHA256s; regenerate with `prepare-image.sh manifest`) and writes p2 with
debugfs (rootless; Linux, or WSL on Windows). dn.odroid.com answers
scripts with a browser check (HTTP 403): the script then asks the user to
download the Mali archive in a browser into the cache. DraStic comes from
trngaje/advanced_drastic and trngaje/drastic_layout at the pinned commits
(GitHub tarballs). `prepare-image.sh strip IMAGE [COMP]` removes the
components (tests, or to build such a release). T1 2026-11-25: m9c image,
strip → inject → all present, e2fsck clean.

**`/opt/muos` (M25):** `port/scripts/fetch-supernova.sh fetch` puts the MustardOS
2612 sources in `build/m25/upstream` at the `muos-2612/*` pins of
`upstream-revisions.txt` (partial, sparse clones; refs/ stays at 2606), with the
language packs of `port/packaging/muos-language.txt` and the systems' definitions
(`core-manifests.py`). `build-frontend.sh build` builds the frontend with
`port/patches/supernova`; edit in `build/m25/src-sdl2`, then
`build-frontend.sh mkpatch NAME FILE...`. `stage-supernova.sh` puts the tree
together (upstream's scripts, share data and defaults, then the port's `rootfs/`,
which wins); `build-image.sh` and the trial roots take it from there. Paths to
leave out: `muos-internal-share-exclude.txt`. A setting whose default differs from
upstream's is a file under `rootfs/opt/muos/config`; the device's values are all
under `rootfs/opt/muos/device/config`. To move to a newer upstream: new pins,
`fetch`, then the patches that no longer apply. Languages: `language-pack.py`
merges the packs with `port/packaging/language/<Language>.json` (the
port's translations: section → English text → translation). New
language files that a Buildroot package leaves behind go into
`firmware-inputs.json` "remove".

Prebuilt inputs are pinned in `port/packaging/firmware-inputs.json` and
stored in `build/m3a/inputs/<sha256>` (`build-image.sh inputs`). To
re-derive them from a device: inventory p2 (`find` + sha256, see
archive/milestones-m1-m7.md M3a), then `firmware-inputs.py generate`; it reports every
difference against the build. A device capture
(`device.sh capture` + `make-recovery-image.sh`) still works for
snapshots.

## Update p2 in place via the trial root

(no reflash):
1. `port/scripts/t2-supernova-root.sh image NAME` copies
   `build/m3a/NAME.p2.img` to the card, checks it, and `… boot` starts it
   (about 3 min). By hand: copy the raw p2 to p3 `MUOS/trial/rootfs.img` (`device.sh push` a
   gzip, `gunzip` on the device) and check its sha256. Never while the
   device runs the trial root: that file is the mounted `/` (2026-11-30:
   overwritten in place, the running root failed; a reboot went back to
   main). `muos-root-trial status` first.
2. `mount -o remount,rw / && touch /etc/muos-root-trial && mount -o remount,ro /`,
   then `device.sh reboot`. `muos-root-trial status` must say
   `trial-root yes`. Run the T2 suite there.
3. Re-arm (the marker is one-shot), reboot, then
   `/usr/libexec/muos-root-trial write-p2 /userdata/MUOS/trial/rootfs.img <sha256>`:
   it saves the old p2 to `MUOS/trial/p2-previous.img`, writes and reads
   back. Reboot into the new p2.
4. To go back: the same with `p2-previous.img` and its `.sha256`.
- Unattended: re-arming must happen on the main root (on the trial root
  `/` is the read-only loop image). A p3 user-init guard
  (`MUOS/init/zz-trial-guard.sh`, `user_init=1`) reboots a trial root or
  trial kernel that has no Wi-Fi after 6 min (both fall back).
- Robustness T2 for Wi-Fi: `port/scripts/t2-wifi-robust.sh` (menu SSH
  vs UI kill, simulated unplug/replug); sleep: `t2-sleep-cycle.sh`;
  wake timing: `t2-wake-wifi.sh [CYCLES] [SETTLE_MS]` (timeline from
  wake to address; a deaf dongle is power-cycled by another sleep);
  the menu's Wi-Fi toggle backend: `t2-wifi-radio.sh` (M4c); repeated
  off/on: `t2-wifi-toggle-loop.sh [--inject-c2h] [N]` (M6).
  Liveness while connected (M7, `muos-usb-watchdog`):
  `t2-wifi-liveness.sh c2h|silent|rxmoving`. The clones' input on the
  R35S (a stand-in keypad): `t2-clone-input.sh`; fragmented memory:
  `t2-fragmem.c` (cross-compile, `t2-fragmem 80 900`). Small file ops on p3 under
  a network copy, per dirty ratio pair: `t2-io-stall.sh` (M21).
  Connectivity rows without an adapter (button injection, software
  unplug): `t2-wifi-network-row.sh` (M4d).
  Menu SFTP (M4g, jailed as upstream: port 2022, user `muos`, password
  `muos`, storage folders only): `t2-sftp-jail.sh [MiB]`; the developer
  SFTP (`device.sh sftp`, port 2222, root, whole filesystem) is
  `t2-sftp.sh` and exists only on developer images.
  Button injection (`muos-press`) in list screens: the launcher is a 2×4
  grid (Configuration = down, right from Explore) and keeps its focus
  across screens; `comm` of `muxfrontend` names the current module. Don't
  drive Configuration → General blind: on 2026-11-16 it saved
  `settings/general/startup = resume` through its save dialog (reverted).
  Never move the launcher focus without checking it first (A on Explore
  must open `muxplore`): on 2026-11-17 a wrong guess launched CTR and a
  sleep test overwrote its resume state.
- Rumble: `muos-rumble pulse MS [PCT]`, `muos-rumble-setup probe` (M4e;
  verdict in p3 `MUOS/port/rumble`, log `MUOS/log/system/rumble.log`).
- USB replug diagnosis (dev only): `t2-usb-watch.sh start` before the
  user replugs (SSH is gone meanwhile), `report` afterwards (HPRT0 bit 0
  = connected; one line a second in `/run`, copied to p3).
- USB watchdog: `/opt/muos/log/usb-watchdog.log`; test a missed plug
  with `MUOS_USB_WATCH_DEV=/nonexistent MUOS_USB_WATCH_ONCE=1
  /usr/libexec/muos-usb-watchdog` (detached: SSH drops; never kill a
  watchdog mid-rebind from a test).
- Activity tests: mount a tmpfs over `/run/muos/storage/info/track` so
  test sessions stay out of the user's history.
- Screens (M5): `t2-ui.sh open MODULE` restarts muxfrontend straight
  into a module (`/run/muos/action`), `go NAME KEYS…` presses and takes a
  screenshot (`script/mux/screenshot.sh FILE`, frontend patch 0007:
  the menu only, not muxretro), `home`; `t2-screen-sweep.sh` opens every
  context-free screen and makes a contact sheet.
- Slot 2 (M5): `script/device/storage.sh sdcard mount|eject|status`
  (udev `91-muos-sdcard.rules`, S90 at boot, log `/run/muos/sdcard.log`);
  `t2-sdcard.sh` with loop devices (`MUOS_SD2_TEST_DISK`). Disk writers
  find the slot-1 card with `/usr/libexec/muos-boot-disk`; the host-side
  T2 scripts that `dd` to `/dev/mmcblk0` (t2-boot-slot.sh, device.sh
  capture) assume slot 2 is empty on the bench.
- Backups/archives (M5): native task mode for T2 is `MUOS_TASK_UI=1
  /opt/muos/script/mux/backup.sh 0` with `/tmp/muxbackup_manifest.txt`
  (`INDIVIDUAL SD1` + `SD1 screenshot`), then `extract.sh FILE archive`.
- Input Remap: `/opt/muos/script/mux/sdl_remap.sh` writes p3
  `MUOS/port/gamecontrollerdb/{retro,modern}.txt`; a broken remap is
  undone by deleting its GUID line there.
- Wi-Fi after the fact: p3 `MUOS/log/network-last.log` (worker with
  uptime stamps, hotplug, dongle kernel lines; written at each clean stop).

- PortMaster (M11): `muos-portmaster status|install|run`; the install
  task screen is `muos-portmaster-install.sh` (task autorun). Ports from
  the CLI: `cd /mnt/mmc/MUOS/PortMaster && HOME=/root
  PYSDL2_DLL_PATH=/usr/lib python3 ./harbourmaster --quiet install
  NAME.zip`. A port through the menu's content handoff:
  `t2-standalone.sh port-NAME external Ports "SCRIPT.sh" PROCESS`; the
  whole set: `port/scripts/t2-portmaster.sh [--reinstall]`. Never put a
  port's binary name in the same SSH command as the Fn+Start press
  (gptokeyb kills matching command lines). Logs: `MUOS/log/system/port.log`,
  `app.log`, `MUOS/PortMaster/log.txt`.
- Online update (v1.1.1, manual): Task Toolkit "Check for Online Update"
  = `muos-update check` (newer version only: `muos-update version NAME`
  orders release names) → prompt → `fetch` (progress from the `.part`
  size) → prompt → `stage` + restart (the `update-task.sh` helper, shared
  with "Install Firmware Update"). `stage` and `fetch` hold
  `/run/muos/update.lock`. T2: `t2-online-update.sh unit` (headless: the
  task's records are on stdout in native mode, answers on stdin);
  `t2-online-update.sh serve GZ` offers a p2 as v9.9.9 for a run from
  the menu, through `/run/muos/update-test` (gone at the next start).

## Update U-Boot in place (M8)

No fallback: a U-Boot that does not boot costs a host-reader rewrite of
sectors 16384–24575 (p3 is untouched). Only with the user's consent (or
present), after T0 (`t0-boot.sh`) and `build-boot.sh uboot-ref` still
byte-identical.
1. Back up the current one: `dd if=$(muos-boot-disk) bs=512 skip=16384
   count=8192 of=/userdata/MUOS/trial/uboot-previous.img`, pull it to
   `build/`.
2. Push `build/m3b/boot/uboot.img` (4 MiB) to `/run`, check its SHA256
   against the build; `dd ... seek=16384 conv=fsync`, drop caches, read
   back and `cmp`.
3. Reboot; check `/proc/cmdline`; `t2-boot-slot.sh` (4 cases).
- The boot logo is p1 `bootlogo.bmp` (`make-boot-logo.py --bmp
  bootlogo.fb.gz OUT`; remount `/boot` rw to replace it).

## Update the kernel or DTB via a trial kernel

**Releases (M9, `muos-boot-sync`):** every image also carries its p1 boot
files in p2 (`/usr/share/muos-r35s/boot`: `Image-<sha12>`, the stock and
undervolt DTBs, `dtb-variants.txt`, `bootlogo.bmp`, `boot-files.sha256`).
After a p2 update (`muos-update resume`, right after write-p2) or at a
frontend start (45 s), `muos-boot-sync arm` installs a changed boot logo
directly and arms a changed kernel/DTB as a `kernel-update` trial (the
user's DTB key, stock or `uv-C-G`, is kept); the next start tries it, the
frontend promotes it after 20 s of menu and removes p1 kernels/DTBs that
no record or `dtb-variants.txt` names. Two tries that don't reach the menu
→ `MUOS/update/boot-failed`, the old `dtb-variants.txt` restored. Nothing
reboots on its own. `muos-boot-sync status` shows the state; log lines
`boot-sync:` in `MUOS/update/update.log`. `MUOS_BOOT_SRC=DIR` points it at
a test payload (T2).

By hand (development):

(no bootloader write):
1. `device.sh push` the `Image` and DTB to `/run` (tmpfs: gone after a
   reboot), then `/usr/libexec/muos-boot-slot install-trial /run/Image
   /run/<dtb> "<label>"`: copies them to p1 as `Image-<sha12>` /
   `panel0-<sha12>.dtb` and arms the trial record.
2. `device.sh reboot`; `/proc/cmdline` must say `muos_slot=trial`. U-Boot
   consumed the record before booting it: a hang → power cycle → main; a
   panic reboots by itself (`panic=10` on trial boots only). Run T2.
3. `muos-boot-slot promote` (previous = old main, main = trial), reboot.
   `muos-boot-slot status` shows the records; `t2-boot-slot.sh` checks
   the fallbacks (3 reboots).
- Never overwrite or delete a p1 file that main or previous points to.
- The label is short (about 20 characters; longer ones: "bad argument").
- The 5.10 kernel (M19, the default): `build-kernel-510.sh fetch|build` (pin
  and `port/patches/kernel-5.10` in the script; outputs `build/m19/out`:
  Image, config, modules tarball), trial as above with the main DTB. Its
  userland is in p2 (`stage-k510.sh`); to try another build of it without
  an image, put it on p3: modules in
  `MUOS/kernel/lib/modules/<release>`, libmali g29p1 as
  `MUOS/kernel/lib/libmali.so`, `MUOS/kernel/vulkan` (loader,
  vulkaninfo, `mali.json`, SDL2 with Vulkan, `ppsspp-vk.env`) from
  `build-vulkan-trial.sh` / `build-sdl2-vk-trial.sh`, and
  `MUOS/kernel/ppsspp-vk` (`build-ppsspp-sa.sh build vk`). User init
  (user_init 1) binds them: `00-trial-kmods.sh` (`port/scripts/
  trial-kmods.sh`); a PSP Vulkan run: `t2-psp-fps.sh` with
  `T2_PSP_EMU`, `T2_PSP_BACKEND='3 (VULKAN)'`, `T2_PSP_ENV`,
  `T2_FLIPS=1`.
- Undervolt DTBs (M8f): `port/scripts/make-dtb-uv.sh MAIN.dtb OUT.dtb CPU_MV
  GPU_MV` from the main DTB (pull `/boot/<fdt>`), then a DTB-only trial
  with the main `Image`. Stability T2: PSP God of War for 5 min (GPU
  faults show as "GPU fault 0x4002" in dmesg) and the DC thermal run.
- Undervolt opt-in (M9, decision 28): the image ships the stock DTB and
  16 undervolted ones (CPU 25…100 × GPU 0…75 mV, `uv-C-G=` in p1
  `dtb-variants.txt`; values in `danger/uv_cpu`, `uv_gpu`).
  Configuration → Danger Settings → Undervolt (or `muos-undervolt`:
  write 0/1 to `/opt/muos/config/danger/undervolt`, `muos-undervolt arm`,
  reboot) arms the other DTB as a trial (label `undervolt-on|off`);
  `muos-frontend` promotes it after 20 s of menu (`muos-undervolt
  promote`) and `sync` sets the row from the booted DTB. A card from an
  older image needs `dtb-variants.txt` on p1 (both DTBs already there).
  M22: on a model DTB (`m-<id>`) `arm` makes the undervolted copy on the
  device (`muos-dtb-uv`, the make-dtb-uv.sh rule; the image build checks
  both give the same bytes) and records it in p1 `dtb-uv-models.txt`
  (`panel0-<sha12>.dtb=BASE CPU GPU`); muos-model and muos-boot-sync read
  it (a kernel update re-makes the copy from the shipped model DTB).
- Models (M10, decision 43): `models.txt` pins dArkOSen DTBs;
  `make-dtb-model.sh OUT` adds the port's deltas (mmc aliases, no GPU
  600 MHz OPP; `dts-delta.py` proves nothing else changed); the image
  ships them as `m-<id>=panel0-<sha12>.dtb` in `dtb-variants.txt`, with
  p1 `models.txt` and the PC selectors (`select-model.bat/.sh/.command`,
  source `port/device/rk-r35s-p0/p1/`; boot-sync copies them after an
  update). A selector writes p1 `model.txt` (id or `default`);
  `muos-model check` at frontend start arms it as a `model` trial and
  reboots, `promote` after 20 s of menu; a stale `MUOS/update/model-armed`
  → `model.txt.failed`. `t2-model.sh TEST.DTB` (a model DTB with the
  port battery node: never boot a model's battery table on the bench)
  runs it both ways and restores the undervolt. `dtb-survey.sh` classifies
  dArkOSen's models (input names, key codes, board type). T1 against a
  kernel (M21): `t1-dtb-510.py BASE.dtb Image MODDIR OUT/*.dtb` (BASE:
  the device's `/sys/firmware/fdt`; skip the `.uboot.dtb` files) lists
  unbound compatibles, bad supplies and rk_keys without adc-keys beyond
  the base.
- Clone models (M22): `ID@uboot SHA256 PATH` lines in `models.txt` pin
  each clone model's U-Boot control DTB; the image ships every one on p1
  as `uboot-<sha12>.dtb` (the R35S one too) and p1 `models.txt` names it
  in a third column. The selectors copy it over
  `rk3326-muos-r35s-panel0-uboot.dtb` (the file U-Boot loads) before
  writing `model.txt`; `muos-model check` repairs a mismatch. A clone
  U-Boot DTB never boots the bench (it drives other pins).
  A clone's first start runs the Panel 0 DTB (LDO1 kept on for it) until
  S89 arms the model and restarts (~1 min to the menu). Clone test card:
  original32 (decision 70) with a developer image, in the clone with the
  Wi-Fi dongle; it answers on the same host key as test128, so keep one
  of them offline. A DTB experiment on the clone: `muos-boot-slot
  install-trial` with a label other than `model` (no promote; S95 needs
  the DTB in p1 `dtb-variants.txt`).
- Wi-Fi dongles (M10): `t2-wifi-detect.sh` (the worker's detection
  against fake USB IDs; read-only); firmware from
  `fetch-wifi-firmware.sh` (pinned linux-firmware, staged by
  `build-image.sh`).
- ScummVM patches: `port/patches/scummvm/*.patch` (`build-scummvm.sh`
  applies them to the standalone's archive and once to the tree).

## Risky init changes

to inittab, rc or the shim: arm a trial boot.
1. Copy the known-good inittab to `/etc/inittab.fallback`.
2. Install the change, `touch /etc/muos-boot-trial`, reboot.
3. Confirm by deleting `/etc/muos-boot-trial.used`.

If SSH never comes back, a long-press power cycle boots
`inittab.fallback` instead of needing a reflash.

## Boot and runtime (reference)

U-Boot (`muos_boot`: armed trial once, then main, then previous; each
file size- and SHA256-checked, see hardware-findings.md) boots
`init=/sbin/muos-ext4-diag` with `muos_slot=<slot>`; the shim runs BusyBox
init, which runs `/usr/libexec/muos-rc start`:

| Step | Service | What it does |
|---|---|---|
| 0 | S05 | `muos-kernel-stack`: mounts `core.sqfs` and `emulator.sqfs`, and the running kernel's own stack: `mali32.sqfs` on 5.10, `kernel44.sqfs` on 4.4 |
| 1 | stock `seedrng`, syslog, sysctl, `udev`, D-Bus | standard Buildroot services; the TRNG has the RNG ready at 2.6 s |
| 2 | S41muos-network | Wi-Fi and SSH in the background (waits for p3's profiles); up at about 20 s |
| 2b | S76, S77 | Bluetooth (its store waits for p3), USB gadget |
| 3 | S85 | root ro ("root: stays rw (busy)" if p2 is open for write) |
| 4 | S89 | p3 checked by type (`e2fsck -p`, M13: `fsck.exfat -p`, `fsck.fat -a`; ≤ 100 s; log p3 `MUOS/log/fsck-p3.log`), p3 rw at `/userdata`, p1 ro at `/boot`; M13: a first-boot Install request formats p3 here (`muos-install-storage apply`) |
| 4b | (frontend) | M13: with `boot/factory_reset` 1 the menu opens MustardOS's first boot (muxinstall); its Install notes the format (`muos-install-task.sh`) and restarts |
| 5 | S90 | muOS storage binds |
| 6 | S91 | persistent muOS config, core assignments and per-output volume on p3 (`MUOS/port`); tmpfs views for other muOS paths; logs on p3 `MUOS/log/system` (three previous boots in `system.prev*`) |
| 7 | S95 | muinput; audio starts beside the next services (`S95muos-core audio-boot`, retried up to 3× within 25 s, log `/run/muos/core/audio-boot.log`, end marked by `core/audio-done`); audio failure is non-fatal; the menu's program and libraries and the GPU driver are read into the page cache |
| 8 | S96 | input mapping |
| 9 | S97 | battery (`mubattery`, `muos-lowbattery`), headphones (`muos-headphone`) |
| 10 | S98 | user init scripts (p3 `MUOS/init`, only with `user_init=1`) |
| 11 | S99 | UI frontend loop (+ `muos-hotkey`), after `core/audio-done` (46 s at most) |

The menu is on screen about 17 s after power-on: loader to kernel ~6.0 s
(m21j, 2026-12-22), then the first paint 10.9-11.5 s after the kernel's start
(m21w, 2026-12-26, warm reboots; v1.3.3: 17.6 s). `/run/muos-rc.log` times
are uptime, which starts with the kernel, and it notes "ui: ready for the
menu at", "audio at" and "ui: first paint at".

- **Content:** Explore → `ROMS/<system>` → a libretro core in muxretro
  (saves and states on p3 `MUOS/pickles`) or a standalone emulator
  (`ext-*` → its launcher in `/usr/libexec`).
- **Shutdown/reboot** (launcher or `device.sh`) runs `muos-rc stop`: UI →
  input → core → runtime → storage → p3 in about 2 s. Log in
  `/run/muos-rc.log`; the last shutdown's copy is p3 `MUOS/log/rc-last.log`.
- **Power key** (upstream muOS): short and long press both sleep
  (`muos-suspend`: muxretro auto-save + pause, backlight off, mute,
  Wi-Fi/SSH down, `mem`; the 8821cu is unloaded and DWC2 unbound around
  `mem`). Shutdown timer: clean poweroff after 10 min asleep. With the
  charger in: fake sleep (screen off). Presses are ignored 6 s after
  waking.
- **Battery:** the RK817 gauge's `capacity` drives the status bar; a
  warning at 25%, clean poweroff at ≤1% while discharging (M4d; only if
  the current-corrected voltage V + I·200 mΩ is below 3550 mV), with a
  "Battery empty" splash on the framebuffer (`muos-splash`) for 3 s. The
  kernel powers off by itself below 3300 mV; on 5.10 `muos-lowbattery` acts
  first (hardware-findings "5.10 cut-off"). One line per boot and per
  clean stop (RTC date, %, mV, mA, the kernel's boot decision) in p3
  `MUOS/log/battery-history.log`. T1: `t1-lowbattery.sh`.
- **Started by the charger** (issue #11; not on the R35S): `muos-frontend`
  asks `muos-charge wanted` once per boot, before the hotkeys, and opens
  `muxcharge` (dark after about 20 s; Start: the menu; cable out: poweroff).
  Not on a trial boot, a restart or the first boot. To see it on the bench:
  a user init script that creates `/run/muos/charge-test`. The answer is in
  `MUOS/log/system/frontend-loop.log` ("power-on source=").
- **Clock (M4d):** the RK817 RTC keeps UTC while off; the kernel sets the
  clock from it at boot. After each DHCP/static address, `muos-clock sync`
  runs one `ntpd -q` (pool from config `clock/pool`, at most every 6 h of
  uptime) and writes the RTC (log `MUOS/log/system/clock.log`).
  `/etc/localtime` → p3 `MUOS/port/config/localtime` (created as UTC by
  S91), which the menu's Timezone screen rewrites (frontend 0004); full
  tzdata in `/usr/share/zoneinfo`.
- **Headphones:** jack in → path `HP`, out → `SPK_HP`; each output keeps
  its own volume (upstream `SWITCH_OUTPUT_VOLUME`).
- **cpufreq:** muOS per-content governors through `muos-governor` (GPU
  floor, deep idle and DDR follow the CPU governor, as upstream). Menu:
  `interactive` on 5.10 (decision 83), `schedutil` on 4.4. Games, per system
  from `core-assign.txt`: `performance` for 32X, PSX and the heavy systems
  (SoC ~82 °C after minutes, throttling starts near 85 °C), `schedutil` for
  the light ones; per folder or game: muOS Content Options → Governor.
  Volume/brightness keys boost CPU/GPU floors for 2 s (`muos-boost`). The
  port DTS carries the stock OPPs to 1512 MHz; the CPU stays at
  1296 MHz unless config `danger/cpu_max` (menu: Danger → Processor
  Maximum; 0 = highest) says otherwise (`muos-governor`, `muos-rc`).
- **Wi-Fi and SSH (M4a):** muOS's Connectivity menu (Wi-Fi Network:
  X scans, a profile connects; Web Services: SSH/SFTP) drives
  `usr/libexec/muos-network/worker` through adapters at upstream's script
  paths. Profiles: p3 `MUOS/network/<name>.ini`. Developer images also
  load the private `network.conf` and run key-only dropbear on :2222.
  No network configured → the radio stays off. `worker status` shows
  radio, wpa state, address, active profile and SSH services; logs in
  `/run/muos/network/private/` (never print `network.conf`).
- **User init scripts:** p3 `MUOS/init/*.sh` run at boot (S98) when
  `settings/advanced/user_init` is 1 (upstream feature, default off).
- **Unattended discharge log:** `t2-discharge.sh log-start` (idle, no
  game) installs `MUOS/init/zz-discharge-log.sh` and sets `user_init=1`,
  so the log (`MUOS/log/discharge.csv`, one line a minute incl. the
  gauge's coulomb counter `cc_mah`) survives reboots; `status`, `report`
  (after recharging), `log-stop`.
- **T2 hygiene:** `t2-sleep-cycle.sh --game` uses the NES test game with a
  pickles snapshot (never the user's saves); keep the volume at 10 during
  T2 runs at night.

Source lives in `port/device/rk-r35s-p0/rootfs/`; the init scripts are
symlinks to the files Buildroot also uses. Deploy with
`port/scripts/install-rootfs.sh [paths]` (atomic; keeps the first original
in `/var/lib/muos-m1-backup`; `--restore` undoes). Build outputs:
`--tree DIR path` (e.g. `build/m4c/frontend-libs/tree`,
`build/m3d/muxretro/tree`). A path with a bind mount on it fails with
EBUSY (unmount test binds first); for frontend files stop the UI first,
and restart `S97muos-battery` (mubattery maps `libmuxmod.so`), or `/`
stays rw until the next boot.

**Frontend libraries (M4c):** `port/scripts/build-frontend-libs.sh`
builds `libmuxmod.so` from the C65 source + `port/patches/frontend/`
(`check`: an unpatched build equals the pinned libmuxmod and has the
pinned libmuxcom's symbols; `mkpatch NAME FILE…` as in
`build-muxretro.sh`: it writes only the FILEs named, diffed against the
pristine base, so name every file the patch touches and no file another
patch owns (2026-11-30: 0001 had lost its ui_muxconnect hunks and 0014
repeated 0012's; the reused src tree hid both until a patch change
rebuilt it), `libmuxcom.so` too once a patch touches
`frontend/common/` (function bodies only: muxfrontend and muxretro share
its structs), and the upstream tool `musftpjail` (M4g). Pin a new
build in `firmware-inputs.json` (sha256 + origin) and run
`firmware-inputs.py store port/packaging/firmware-inputs.json
build/m3a/inputs` before `build-image.sh build`. `mkpatch` takes the
file name with `.patch`. A full rebuild relinks libmuxcom.so with a
different hash for the same code (object order): pin the build that
matches the committed patches.

**muinput (M21):** the input daemon is Buildroot's `muos-core`, built
from `build/phase4/core/source` that `prepare-phase4-core.py` patches
(port/patches/0002, 0004, 0016, 0017). After a patch change:
`GOAL=muos-core-dirclean build-image.sh build`. Quick test:
cross-build `frontend/input` in the rootfs container with
`/m3a/output/host/bin/aarch64-linux-gcc`, bind-mount it over
`/opt/muos/frontend/muinput` and restart it.

**Release frontend (M6):** the image ships the `TEST_IMAGE=0` build:
`build-frontend-libs.sh release` (libraries + muxfrontend, muhotkey,
mubattery → `build/m4c/frontend-libs/release`), then
`build-muxretro.sh release` (own tree, links the release libraries →
`build/m3d/muxretro/release`). Both use every frontend/muxretro patch;
`build` (test build) stays for `check` and quick tests. Re-pin with
`pin-input.py PATH…`; a new input file: `pin-input.py --origin PATH
ORIGIN` (then `build-image.sh inputs`); a new file in a Buildroot-owned
folder (`/usr/lib`: libvpx, libgomp) is added to firmware-inputs.json by
hand. Extra target libraries from the toolchain's GCC source (not
enabled in Buildroot): `build-libgomp.sh` (OpenMP, for Scrappy).
Threaded core run (the core overlaps the present): a muxretro coredef
with `COREDEF_CORE_THREADED` (patch 0003 pcsx_rearmed), or adaptive:
`coredef_threaded_adaptive`'s allowlist (patch 0007; only cores that
call no libco); measure with `/run/muos/perf-capture` (`performance.csv`:
`emulation_fps`, frame histogram, `audio_underruns`).

**Cores (M3c, M6):** `build-cores.sh fetch|build NAME…` (table: repo,
commit, tarball SHA256, output, licence; a new row has `-` until its
first fetch prints the SHA256). Folder, core, coredb system, launcher
key and governor per system: `rootfs/usr/share/muos-r35s/core-assign.txt`
(S91 seeds folders; the post-build sets coredb governors and default
cores). Smoke content without game dumps: `make-smoke-roms.py DIR` then
`t2-nes-fps.sh --dir DIR --rom smoke.EXT`. A core crash: `prlimit --pid
<frontend sh> --core=unlimited` and a core_pattern on p3, pull the dump,
`CORE_DEBUG=1 build-cores.sh build NAME` (-g; the stripped result must
equal the shipped .so) and gdb with a sysroot whose core path points at
`build/m3c/cores/debug/<so>`. Kernel modules:
`build-boot.sh modules-check` after a kernel build.
Core patches (M8): `port/patches/cores/<row>/*.patch` (git apply, see its
README). Standalone emulators (M8): `build-ppsspp-sa.sh`,
`build-drastic.sh stage-adv` (advanced DraStic tree + config),
`build-yabasanshiro-sa.sh build` (static Boost; its offline inputs:
`build/m8/dl` tarballs and `build/yabasanshiro-sa-deps` clones, pinned
in the script), then
`firmware-inputs.py pin-tree`/`pin-file`. P3 (GCC 13 SDK, offline):
`build-yabasanshiro-pirry.sh` and `build-davstation.sh fetch|deps|build`
(`RESUME=1` goes on after a compile error), pinned by `stage-k510.sh pin`;
`build-openbios.sh` makes DavStation's PS1 BIOS from source (run it before
`build-davstation.sh`, which packs it);
`build-flycast-jk.sh image|fetch|build` and `build-ppsspp-jk.sh fetch|build`
(jokubasver's recipes, clang container);
`build-davcast.sh fetch|build` (a new PGO profile: `generate`, play on the
device with `GCOV_PREFIX` set, `pull`, `profile DIR`; `build-dsperate.sh fetch|build`
the same way (`plain` = no profile; `t2-nds-ab.sh` with a variant called
`generate` collects the counts in p3 `MUOS/t2/dsperate/gcov`).
A new emulator is tested without a new image: its tree on p3 linked into
`/opt/muos/share/emulator` (a boot tmpfs), changed `/usr/libexec` scripts
bind-mounted, then `S99muos-ui stop`/`start`; all gone at a reboot.
On the charger the thermal governor cuts the CPU at ~83 °C (down to 408
MHz): use only windows with "cut 0", 1008 MHz as the bench clock, and let the
console cool first (`T2_COOL`).
Bench: `t2-emu-bench.sh` (emulators that log their own speed),
`t2-davcast-ab.sh` and `t2-davstation-ab.sh` (builds and settings on one
state), `t2-emu-sleep.sh` (volume bar, sleep, wake, quit and resume of a
standalone), `t2-wireplumber.sh` (sound back after WirePlumber ends, in the
menu and a game), `t2-bar-speed.sh` (emulator speed while the volume bar
shows, old or new `muos-levelbar.so`), `t2-nds-ab.sh`
(DraStic and DSperate builds) and `t2-core-ab.sh` (libretro cores and
Mupen64Plus) from power-on with scripted keys, a contact sheet per run: look
at it, a menu, title or paused game is not a measurement. On N64 the
console's A is the pad's B (`muos-press b`). A new GL core's first run
compiles its shaders: measure the second. Two traps: an SSH
session is bound to CPU3 (`taskset -p f $$` first), and Fn+Start sends Start
to the game, so the state it saves can be the game's pause screen: look at
the grabbed picture. Screenshots of a GL emulator
for T2 (M8): `t2-swapstat.sh arm`, launch, `t2-swapstat.sh grab FILE.png`
(the next frame's default framebuffer; PPSSPP, DraStic, Mupen64Plus);
`t2-psp-fps.sh` takes `T2_PSP_GRAB=1`. Ports, applications and the
official PICO-8 (v1.1.1): `port/scripts/build-levelbar.sh` builds
`muos-levelbar.so` (then `firmware-inputs.py pin-file`
`/usr/lib/muos-levelbar.so`); `t2-levelbar.sh` checks the board pad
mapping, the cursor plane and the bar; a frame of any of them:
`touch /run/muos/levelbar-grab` → `/run/muos/levelbar-grab.ppm` (with
`/run/muos/levelbar-nodraw` too, a preloaded library only grabs: the
program's own bar, e.g. muxretro's). Quit fade of a standalone emulator:
`t2-quit-fade.sh [NAME CORE DIR FILE PROCESS]` (default N64). Heavy-system speed: compare
settings at a fixed CPU cap (`T2_CAP`), not under thermal throttling;
DC: `t2-dc-fps.sh` (variants, `T2_DC_SO`, `T2_DC_STATE=none`,
`T2_COREMETER=1`). Real game speed of any libretro core (M8e):
`t2-coremeter.sh build|arm|mark|report` (preloaded into muxretro by
muos-frontend while armed; audio frames per second of the core as % of
44100, independent of threaded rendering). YabaSanshiro: emulated fps on
stderr with `/run/muos/perf-capture` (`yabafps 22/60 skip=11`; the
frontend log); `build-yabasanshiro-sa.sh` keeps an unstripped
`build/m8/yabasanshiro/yabasanshiro.debug` for its crash stacks
(`addr2line` from the SDK). Wake
diagnosis: `t2-wake-frames.sh` with `T2_WAKE_SAMPLE` / `T2_WAKE_STACKS`
(sysrq-l backtraces, symbols from `build/m3b/kernel-output/System.map`).
The dongle's return in a game: `t2-wake-interrupt.sh` (asleep again, game
quit meanwhile); hooks `/run/muos/game-wake-mode` (`bt`, or `off` for the
baseline), `/run/muos/game-wake-delay` (seconds) and `/run/muos/bt-return-test` (a MAC to call after the wake).

**Safe mode:** create `/boot/muos-noui` on the FAT partition; the UI is
skipped, SSH still comes up.

**Seed:** stock seedrng only; images ship without `seed.*`; the dropbear
host key is the only persistent identity (M1 decision, see archive/milestones-m1-m7.md).

## 3DS games (Pocket Native, decision 107)

`ROMS/3DS` has the core `ext-pocketnative`. `muos-frontend` asks
`muos-3ds status ROM`: `ready` plays it (`run`, as a port: `run_port`);
`install` or `build` opens the task screen with `muos-3ds-task.sh` (task
autorun, coming back to Explore), which then hands the game to the menu's loop.
- p3 `MUOS/port/3ds`: `engine/` (the pinned release, unmodified), `games/ID/`
  (built), `roms/ID.3ds` (a link to the user's file, or a bind mount while it
  plays where there are no links; a real copy only for a game that had to be
  decrypted), `saves/ID/` (saves, settings and `log.txt`), `config/`,
  `build.log`. Never call this folder `pocket-native` (roadmap).
- New release: change `ver` and `sha` in `muos-3ds`; users get theirs from a
  zip in `MUOS/update`. A game is built again when `engine/VERSION` changes.
- T2: don't take a framebuffer grab while the game starts. Seen once: the
  game could not open the GPU and drew in software (`log.txt`), probably
  because the grab held DRM at that moment.

## Safety mechanisms kept

| Mechanism | Why it stays |
|---|---|
| Flashable images + `flash-card.sh` (verify by re-read) | The recovery path. |
| Trial-boot fallback in the init shim | Turns a broken init into a power cycle instead of a reflash. |
| Root ro at runtime; p3 journal; ordered, bounded `muos-rc stop`; `umount -a -r` | Power-loss and shutdown safety. |
| 4.4-safe ext4 features (no 64bit, metadata_csum_seed, orphan_file or fast_commit) | Kernel 4.4 compatibility. |
| `rtk_btusb` blacklist | Realtek's own Bluetooth driver would claim the dongle that btusb + btrtl drive (M20). |
| `muos-run-bounded` | Time limits for services. |
| Boot records + one-shot trial kernel; previous = the 4.4 kernel | Kernel/DTB changes never touch the bootloader; a bad kernel costs a power cycle. |
| Never `saveenv` or dArkOSen `flash_uboot.sh` | Protects the bootloader. |
| ≤ 5 firmware versions (`retention.py`) | Host disk space. |

The M1 retirements are listed in archive/milestones-m1-m7.md. M3a retired 410 Phase 4
scripts (in Git at `e7d67a2`). M3b retired `install-dtb.sh` (it overwrote
the DTB the previous record pins); the Phase 4 U-Boot/kernel probe
scripts remain only as the producers of the Phase 4 references.

