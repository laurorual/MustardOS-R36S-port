# Project status

Current state only; update at the end of every milestone. Release plan:
[roadmap.md](roadmap.md); answered decisions: [decisions.md](decisions.md);
licences: [LICENSING.md](LICENSING.md); how-tos: [procedures.md](procedures.md);
finished milestones and T3 rounds: [milestones.md](milestones.md) (M1–M7
in [archive/](archive/milestones-m1-m7.md)); hardware facts:
[hardware-findings.md](hardware-findings.md); host storage:
[storage.md](storage.md).

## Current phase

Phase 5 (own-card firmware). M1–M20 done; **v1.1.3 published
2026-11-30** (GitHub's latest). **Now: M22, v1.2.0 (rg351v clone
models, decision 69).** Rounds 10–13 done; items 12–13 (the centre LED
on every model, its settings, kernel patch 0015) done to T2 on both
consoles in **m22k**, the v1.2.0 candidate (public image and zips
rebuilt). **m22i is the recovery image** until round 14. Next: round 14,
then the user publishes v1.2.0; then P2 (M19). Plan: roadmap.md.

## Device and bench

- **R35S** (Panel 0, DT model "R36S-V12 2023-08-18 Panel 0"): the bench
  device, test128 in slot 1, **p2 = test128-m22k** (trial-root T2,
  write-p2 2026-12-01; p2-previous = m22j), kernel `Image-c00fe5926868`
  (patch 0015) promoted by boot-sync's kernel-update trial, main DTB
  `panel0-fe60c4625ecc` (uv-50-25, LDO1 on); battery capacity learned
  2434 mAh.
- **The clone** (R36S-V12 2023-08-18 Variant 1 Panel 3 A, decision 70):
  original32, p2 = m22i plus the hand-deployed LED files (muos-led,
  muos-lowbattery, muos-suspend, a test libmuxmod, the pt-BR strings);
  kernel `Image-c00fe5926868` (patch 0015) promoted as main (trial
  `led-0015`); model DTB `panel0-655205641a79`, undervolt off; jack
  polarity learned. Off now (one of test128/original32 online at a
  time: same SSH host key). Next time online: m22k by trial root +
  write-p2. Stock card untouched (`build/clone/stock/`).
- Wi-Fi dongle 0bda:c820 in the only USB-C port (a hub or an LED
  keyboard browns it out). `user_init` = 1 on the dev cards (trial
  guard `MUOS/init/zz-trial-guard.sh`), time zone −03.
- **test128 p3 (T2 data):** ROMs (also `port/roms/`), Wi-Fi profile
  `Home.ini`, six themes, BIOS (PSX, DC, Saturn, Sega CD, PCE CD),
  `MUOS/t2` (God of War and DC states), CTR state, ScummVM test game,
  Extras and Pyxel (milestones M20). original32 after the reflash: none
  yet (God of War, MK64, NSMB, Power Stone 2, SMB3 to copy back for T2).
- Access, identity, card layout: procedures.md.
- `build/a4c`: a sparse arkos4clone clone (scripts, clone DTBs). Host
  disk: storage.md.

## Images

Developer images are **private** (Wi-Fi PSK, SSH host key,
authorized_keys): never commit or share them. Flashing rewrites the whole
card, bootloader included (procedures.md).

| Image | Content | State |
|---|---|---|
| `dist/firmware/test128-m22k.img.zst` (raw `dd8897c1…`, p2 `f44c01c7…`; `build/m3a/test128-m22k.p2.img`) | v1.2.0 candidate: m22j + the Power rows per LED hardware (one-line R35S: blue/red, no sleep row) | on the R35S (T2: trial root, t2-m20 22/22, headphone, the rows checked on screen); T3 round 14 |
| `dist/firmware/test128-m22j.img.zst` (raw `dfc48571…`, p2 `e1c656cf…`) | m22i + the centre LED (muos-led, Power rows, kernel 0015) | the R35S's p2-previous; the user found Off/Both meaningless on the R35S |
| **`dist/firmware/test128-m22i.img.zst`** (raw `91529a85…`, p2 `dedf2a3f…`) | M22 through PPSSPP patch 011 | **recovery since 2026-12-01** (round 13 clean) |
| `dist/firmware/MustardOS-R36S-port-v1.2.0.img.xz` + p2 update assets (raw `74b0744b…`, p2 `6309060e…`) | public v1.2.0 candidate (m22k) | T3 round 14 |
| `dist/recovery/test128-m2-20261111.img.zst` (raw `34beb417…`) | M2 | **base of every image build**; never retire |
| v1.0.0-rc2 … v1.1.3 public | on GitHub (v1.1.3 = latest); local files deleted | T3 ok |

`storage-retention.json`: 5/5 (M2, m22i, m22j, m22k, v1.2.0-public; m22h retired).
`build/release`: notes and publish scripts (v1.1.1–v1.2.0),
`v1.2.0-notes.md` (Portuguese in `docs/releases/v1.2.0.pt-BR.md`),
`publish-v1.2.0.sh` and the v1.2.0 source zips (rebuilt with each
candidate; the script's commit names them).

## Open problems

- **Licences:** Exophase (DraStic) never answered; Hardkernel answered
  without a position (decision 47). LICENSING.md request log.
- **Wi-Fi:** warm-reboot H2C error (1 in 7); a real zombie dongle is
  unverified (watchdog tested with injected errors only).
- **Heavy systems:** held by heat, not the clock cap; best on battery.
  Saturn too heavy for Sonic R.
- **Audio:** occasional PipeWire sink stall (self-healed before each
  game, cause open); 200 % overdrive distorts (as upstream).
- **Panel 4 user (2026-11-26/27):** black screen and B lowering the
  volume on his console; the vfp-16 test build showed no picture; what he
  selected is unknown (hardware-findings "Panel 4 timing variants").
- **Untested in the menu:** Direct Link, Proxy Settings, static
  addresses; USB Function (MTP/ADB) on a PC.
- **Hardware:** the R35S headphone jack contact (deprioritized); DDR
  devfreq not synced to the VOP.
- **Trial root:** p3 can't be unmounted at shutdown while it runs.
- **p2 space:** 1 GiB, ~84 MB free.
- **Root rw at runtime (confirmed on m22i, 2026-12-01):** S85 logs
  "root: stays rw (busy)" every boot, so p2 is rw all along (it let
  PPSSPP 2021 fill p2). A later `mount -o remount,ro /` also fails
  (EBUSY) with no process holding a root file for write, no shared
  writable mapping, no deleted-open file, no loop/swap on p2 (checked:
  fds, maps, losetup); the two `muos-cores` bind mounts of `/` are rw.
  Also on the R35S (m22j). Still busy with S99 (UI), S98, S97, S95 and the
  `muos-cores` binds stopped/undone (2026-12-01). Left: S91, S90, S89,
  S77 gadget, S76/S40 Bluetooth (bluetoothd writes /var/lib/bluetooth on
  p2 before S76 mounts the loop over it), S50 crond, S41 network (cuts
  SSH: test from a user-init script or at S85 with a boot log).
- **THIRD-PARTY generator:** `third-party.sh` lags the hand-edited M20
  lines of THIRD-PARTY.txt; bring it up to date before regenerating.
- **Bluetooth controllers:** Player 2 until chosen for Port 1 (Pickles);
  turning Wi-Fi back on reconnects them (the combo dongle's USB reset).
- **Menu stalls during an SFTP copy** (round 14, the public image on the
  R35S): ~3 MB/s to exFAT, CPU 60–89 % idle, iowait ~25 %; dirty 16 % /
  background 4 % (upstream's Danger defaults). Known issue; smaller
  dirty limits could shorten the stalls (to measure after v1.2.0).
- **First-boot clock:** the public card's first boot ran at 2026-01-01
  until NTP stepped it 335 days at 22:30 (RTC written then); check
  whether muxinstall's date screen sets the RTC from its default.
- One unexplained clean reboot during the m22g trial-root T2 (at a God
  of War quit; not repeated).

## Decisions for the user

- Which [emulator-survey.md](emulator-survey.md) items go into P3
  (decision 53, after P2).
- Answered recently: 71 (N64 buttons as upstream), 72 (README and
  release notes layout), 73 (the clone LED before v1.2.0).

## T3 queue

Rounds up to 13 done (results in milestones.md); the clone's LED rows
checked by the user on 2026-12-01 (OK).

**Round 14 (M22, the R35S on m22k, then the public v1.2.0).** Volume low
at night.
1. R35S: Configuração → Energia → (fim da lista) LED central: só Azul e
   Vermelho; Vermelho → salvar → vermelho; Azul → azul. A linha "em
   repouso" não aparece no R35S.
2. R35S: LED central com bateria baixa: Vermelho piscando; Indicador de
   Bateria Baixa acima da carga atual (ex. 95 %) → salvar → o LED pisca
   vermelho; voltar o indicador a 25 % e a opção a Vermelho.
3. Imagem pública `dist/firmware/MustardOS-R36S-port-v1.2.0.img.xz` num
   cartão, modelo do clone escolhido no PC → no clone: primeiro início,
   Configuração → Energia mostra as três linhas do LED com todas as
   opções; LED azul.
4. R35S com a mesma imagem pública (sem escolher modelo): primeiro
   início, LED azul, God of War abre o novo jogo.

## Current milestone: M22 — rg351v clones, v1.2.0

Plan and per-item results: milestones.md M22. Open: round 14. Items 12
and 13 (decision 73 and the user's LED request): dArkOSen has no clone
LED; arkos4clone's driver uses red GPIO 17 + blue GPIO 0 on every clone
type, the original R36S has one bicolour line (GPIO 77). `muos-led`
drives each, MustardOS's default (steady red with the warning), with
Configuration → Power rows (frontend 0014 now battery capacity + LED);
kernel patch 0015 stops the BSP charger driving GPIO 0. T2 on both
consoles in m22k (the R35S's rows: blue/red only, round 13 extra).

Then: the user runs `build/release/publish-v1.2.0.sh`; m22k → recovery;
the clone onto m22k when it is back on SSH.

## Next milestone: M19 (P2, started 2026-11-29, paused)

Plan and progress: roadmap.md "M19". Test data: `build/logs/m19`,
`build/m19/out`, `build/m19/libmali`.
