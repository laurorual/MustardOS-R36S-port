# Host storage and retention

The rules in AGENTS.md ("Disk Space Rules") apply in full; this file gives
the details.

## Workflow

- Rebuild only the component that changed; script- or doc-only changes
  never need a new image.
- Git: the repository is on GitHub (laurorual/MustardOS-R36S-port); the
  agent can't push, the user runs the publish scripts.
- Never in the Git index: ROMs, `refs/`, `build/`, `dist/`, Python caches,
  keys, provisioning data. Developer images are private (Wi-Fi PSK, SSH
  host key, authorized key).
- Packages and receipts referenced by a proof are immutable; Git never
  replaces private backups or frozen proofs.

## Limits

- At most **5 firmware versions**, inventoried in
  `port/packaging/storage-retention.json` and managed by
  `port/scripts/retention.py`. The kept versions, their roles and the
  reason for any exception live only in that file (`retention.py check`
  prints them); the recovery image is named in STATUS.md. The tool
  refuses a 6th version; only files listed for a version are ever
  deleted. The M2 image stays while `build-image.sh` uses it as the base.
- At most **5 named Git checkpoints** (tags `checkpoint/*`).
- `keep` in the inventory lists what is never pruned: private material
  (`build/phase4/private`), SDKs, sources and downloads, `dist/phase4`
  proofs, `dist/recovery`, and the latest `build/recovery` capture.
- Release leftovers: once a release is published and confirmed, its
  local public image, update assets and source zips are deleted.

## Cleanup procedure

1. `port/scripts/retention.py check`: limit, presence and sizes.
2. `port/scripts/retention.py retire VERSION`: dry run listing the files
   and bytes; add `--apply` to delete them and drop the entry.
3. `port/scripts/retention.py add VERSION REASON FILE...` after building
   a new image.
4. Measure the gain with `df`, not `du` (Btrfs CoW shares blocks).

`port/scripts/sparsify-phase4-images.py` sparsifies images
(`fallocate --dig-holes`, SHA256 checked before and after); never on
private, root-migration or offline-backup areas.

## Big consumers to watch

- `refs/darkosen/.git` (361 MB): a blobless clone at the same commit
  frees most of it; refs/ is the user's to change
  (`build/tools/reclone-darkosen.sh`, run by the user).
  `build/upstream/internal` was re-cloned on 2026-12-01
  (`fetch-upstream-share.sh fetch`, .git 349 → 73 MB, files identical).
- `build/m3a/output` (~14 GB, the firmware Buildroot), `build/m20/armhf`
  (~10 GB, the armhf Buildroot), `build/release/` (source zips, ~3 GB
  per release until published).
- Unstripped or experimental builds (e.g. a debug PPSSPP) are deleted
  after use.

History: the Phase 3/4 cleanups of 2026-11-04 to 11-11 (~28 GiB freed,
Phase 4 raw captures and non-project podman images removed) are in
`build/cleanup/retention-summary.json` and
[archive/phase4/](archive/phase4/README.md); the Steam Deck reader was
retired on 2026-11-05.
