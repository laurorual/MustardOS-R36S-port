#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# M8 thermal block T9 (DC; heavy systems = performance first, AGENTS.md):
# standalone Flycast as dArkOSen ships it since 2026-11 (/opt/flycastsa,
# `dreamcast.sh standalone-Flycast`, version v2.7). Its binary in the
# dArkOSen repository is damaged (the repo's `* text eol=lf` attribute
# turned 42 CRLF pairs into LF), so it is built here the way dArkOS does
# (christianhaitian/rk3326_core_builds scripts/flycastsa.sh: -Ofast,
# GLES, OpenMP, no Vulkan, no PulseAudio, system zlib, patch 003 for
# SDL_GAMECONTROLLERCONFIG_FILE; the system SDL2, which has the KMSDRM/Mali
# setup, not its bundled copy) from the same flyinghead/flycast commit
# as the Flycast v2.7 core (build-cores.sh row flycast2).
#   build-flycast-sa.sh build  -> build/m8f/flycast-sa/tree/opt/muos/share/emulator/flycast/flycast
#   build-flycast-sa.sh build vk  M19 item 6: the same with Vulkan too
#                       (USE_VULKAN=ON: volk loads libvulkan at run time,
#                       SDL makes the Vulkan window; renderer pvr.rend 4)
#                       -> build/m8f/flycast-sa-vk/tree (5.10 + g29p1 only)
set -euo pipefail
export LC_ALL=C
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
vk=OFF name=flycast-sa
[ "${2:-}" != vk ] || { vk=ON name=flycast-sa-vk; }
# diagnostics: FLYCAST_LOG=1 keeps INFO/DEBUG log lines (-dbg tree)
xcxx=''; [ -z "${FLYCAST_LOG:-}" ] || { xcxx='-DMAX_LOGLEVEL=LogTypes::LOG_LEVELS::LDEBUG'; name=$name-dbg; }
work=$repo/build/phase4 area=$repo/build/m8f/$name
tree=$area/tree dest=opt/muos/share/emulator/flycast
mkdir -p "$area/logs"
read -r _ _ commit want _ < <(grep "^flycast2 " "$repo/port/scripts/build-cores.sh")
tarball=$repo/build/m3c/cores/cache/flycast2-$commit.tar
patch003=$repo/build/rk3326-core-builds/patches/flycastsa-patch-003-fix-sdl-controller.patch
case "${1:-}" in
build)
    [ "$(sha256sum "$tarball" | cut -d' ' -f1)" = "$want" ] || { echo 'flycast2 tarball SHA256 mismatch' >&2; exit 1; }
    stage=$area/stage; rm -rf "$stage" "$tree"; mkdir -p "$stage"
    tar -C "$stage" -xf "$tarball"
    # DavCast is the same Flycast commit: its fast quit (v2.7 needed over 3 s
    # to write the auto state and got SIGKILL, m21n T2: a cut state) and its
    # digital trigger fix (L2/R2)
    cp "$patch003" "$repo"/port/patches/davcast/0003-*.patch "$repo"/port/patches/flycast-sa/*.patch "$stage/"
    code='set -eu
sdk=/work/graphics-config/output/host
export PATH=$sdk/bin:$PATH CCACHE_DISABLE=1
cd /stage/src
patch -s -Np1 < /stage/flycastsa-patch-003-fix-sdl-controller.patch
patch -s -Np1 < /stage/0003-muos-fast-quit.patch
patch -s -Np1 < /stage/0001-muos-digital-triggers.patch
sed -i "s/\-O[23]/-Ofast/" CMakeLists.txt
if [ -n "$XCXX" ]; then # diagnostics: why the Vulkan swap chain is recreated
    v=core/rend/vulkan/vulkan_context.cpp
    sed -i -e "s/resized = true;/{ resized = true; NOTICE_LOG(RENDERER, \"diag: resized at %d\", __LINE__); }/" \
        -e "s/DEBUG_LOG(RENDERER, \"Surface capabilities/NOTICE_LOG(RENDERER, \"diag: Surface capabilities/" \
        -e "s/INFO_LOG(RENDERER, \"vk::SystemError/NOTICE_LOG(RENDERER, \"diag: vk::SystemError/" \
        -e "s/throw InvalidVulkanContext();/{ NOTICE_LOG(RENDERER, \"diag: invalid at %d\", __LINE__); throw InvalidVulkanContext(); }/" $v
    sed -i "s/if (resized || HasSurfaceDimensionChanged())/if (resized || (HasSurfaceDimensionChanged() \&\& (GenericLog(LogTypes::LNOTICE, LogTypes::RENDERER, __FILE__, __LINE__, \"diag: dimension changed %u x %u\", width, height), true)))/" $v
    sed -i "s/if (res != vk::Result::eSuccess)/if (res != vk::Result::eSuccess \&\& (GenericLog(LogTypes::LNOTICE, LogTypes::RENDERER, __FILE__, __LINE__, \"diag: result %d\", (int) res), true))/" $v
    grep -c "diag:" $v
fi
mkdir -p sa && cd sa
cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_FLAGS_RELEASE="-DNDEBUG" -DCMAKE_CXX_FLAGS_RELEASE="-DNDEBUG" \
    -DCMAKE_C_FLAGS="-march=armv8-a+crc -mtune=cortex-a35 -ffile-prefix-map=/stage=." \
    -DCMAKE_CXX_FLAGS="-march=armv8-a+crc -mtune=cortex-a35 -ffile-prefix-map=/stage=. -Wno-error=array-bounds $XCXX" \
    -DWITH_SYSTEM_ZLIB=ON -DUSE_HOST_SDL=ON -DUSE_PULSEAUDIO=OFF -DUSE_LIBAO=OFF -DUSE_BREAKPAD=OFF -DUSE_OPENMP=ON -DUSE_VULKAN=$VK -DUSE_GLES=ON
make -j16 flycast
aarch64-buildroot-linux-gnu-strip flycast'
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec -e VK="$vk" -e XCXX="$xcxx" -v "$work:/work:ro,z" -v "$stage:/stage:rw,z" \
        "$(cat "$work/rootfs-container.iid")" sh -c "$code" > "$area/logs/build.log" 2>&1 ||
        { tail -25 "$area/logs/build.log"; echo "build failed (log $area/logs/build.log)" >&2; exit 1; }
    mkdir -p "$tree/$dest"
    cp "$stage/src/sa/flycast" "$tree/$dest/"
    cp "$stage/src/LICENSE" "$tree/$dest/" 2>/dev/null || :
    rm -rf "$stage"
    (cd "$tree/$dest" && find . -type f | sort | xargs -d '\n' sha256sum > "$area/SHA256SUMS")
    ls -la "$tree/$dest" ;;
*) sed -n '3,13p' "$0"; exit 2 ;;
esac
