#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# P3: OpenBIOS, the free PlayStation BIOS of the PCSX-Redux project (MIT),
# that DavStation 1.0.0 falls back to when the card has no real one
# (resources/openbios.bin). Built from source, as DavStation's README says,
# with Debian 12's MIPS compiler.
#   build-openbios.sh fetch   network: the pinned clone build/openbios-src and
#                             the compiler's container image
#   build-openbios.sh build   offline -> build/m8/openbios/openbios.bin
#                             (512 KiB) and LICENSE
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
src=$repo/build/openbios-src commit=7d8f44d6044c6474ddf41bf8af30e5b3f5c5c91e
area=$repo/build/m8/openbios image=localhost/muos-r35s-openbios:1
case "${1:-}" in
fetch)
    [ -d "$src/.git" ] || git clone -q https://github.com/pcsx-redux/nugget.git "$src"
    git -C "$src" checkout -q "$commit"
    podman image exists "$image" || podman build -q -t "$image" -f "$repo/port/packaging/openbios.Containerfile" "$repo/port/packaging" ;;
build)
    [ "$(git -C "$src" rev-parse HEAD)" = "$commit" ] || { echo 'build/openbios-src is not at the pinned commit (fetch)' >&2; exit 1; }
    stage=$area/stage; rm -rf "${stage:?}"; mkdir -p "$stage" "$area/logs"
    git -C "$src" archive "$commit" | tar -C "$stage" -x
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges --userns=keep-id \
        --tmpfs /tmp:rw,nosuid,nodev,exec -v "$stage:/s:rw,z" "$image" \
        make -C /s/openbios -j8 PREFIX=mipsel-linux-gnu FORMAT=elf32-tradlittlemips > "$area/logs/build.log" 2>&1 ||
        { tail -25 "$area/logs/build.log"; echo "build failed (log $area/logs/build.log)" >&2; exit 1; }
    cp "$stage/openbios/openbios.bin" "$area/openbios.bin"; cp "$src/LICENSE" "$area/LICENSE"
    [ "$(stat -c %s "$area/openbios.bin")" -le 524288 ] || { echo 'openbios.bin is larger than 512 KiB' >&2; exit 1; }
    truncate -s 524288 "$area/openbios.bin"
    rm -rf "${stage:?}"; ls -l "$area/openbios.bin"; sha256sum "$area/openbios.bin" ;;
*) sed -n '3,11p' "$0"; exit 2 ;;
esac
