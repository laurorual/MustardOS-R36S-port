#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container scripts expand their own variables
# P3 (decision 93): DavStation, DavOS's PS1 emulator (a DuckStation fork by
# djparentx; tag v1.0.0 of github.com/djparentx/DavStation, GPL-3.0: every
# DuckStation file in it is "GPL-3.0 OR CC-BY-NC-ND-4.0"/"OR PolyForm", used
# under GPL-3.0). Its own SDL3 frontend, Vulkan on KMSDRM.
# Dependencies as its scripts/deps/build-dependencies-linux.sh pins them,
# plus SDL3 3.2.0; zstd, libjpeg, libpng, freetype, curl, zlib are the
# firmware's. Private libraries go to the emulator's lib/ (rpath).
#
#   build-davstation.sh fetch   network: the dependency tarballs (sha256
#                               pinned) into build/m8/dl/davstation
#   build-davstation.sh deps    offline: build/m8/davstation/deps (kept)
#   build-davstation.sh build   offline: the clone build/davstation-src
#       (pinned commit; port/patches/davstation) -> build/m8/davstation/
#       tree/opt/muos/share/emulator/davstation
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
area=$repo/build/m8/davstation dl=$repo/build/m8/dl/davstation
tree=$area/tree dest=opt/muos/share/emulator/davstation
src=$repo/build/davstation-src src_commit=269e2b654b67a8277eea0999e9b113fc990a4ab5
sdk=$repo/build/m3a/output/host openbios=$repo/build/m8/openbios
gh=https://github.com
inputs="fd6f417fe9e3a071cf1424a5152d926a34c4a3c5070745470be6cf12a404ed79 libbacktrace.zip $gh/ianlancetaylor/libbacktrace/archive/ad106d5fdd5d960bd33fae1c48a351af567fd075.zip
e1351218d270db49c3dddcba04fb2153b09731ea3fa6830e423f5952f44585be cpuinfo.tar.gz $gh/stenzek/cpuinfo/archive/7524ad504fdcfcf75a18a133da6abd75c5d48053.tar.gz
4c1780b6c65c27c4dcb109f08ab632241c98b77fe2e22be726c151ff514482bf shaderc.tar.gz $gh/stenzek/shaderc/archive/f60bb80e255144e71776e2ad570d89b78ea2ab4f.tar.gz
fe45c2af99f6102d2704277d392c1c83b55180a70bfd17fb888cc84a54b70573 soundtouch.tar.gz $gh/stenzek/soundtouch/archive/463ade388f3a51da078dc9ed062bf28e4ba29da7.tar.gz
61f873ec69e3be1b99535634340d5bde750b2e4447caa1db9f61be3fd49ab1e5 libwebp-1.4.0.tar.gz https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-1.4.0.tar.gz
bf308f92c5688b1479faf5cfe24af72f3cd4ce08d0c0670d6ce55bc2ec1e9a5e SDL3-3.2.0.tar.gz $gh/libsdl-org/SDL/releases/download/release-3.2.0/SDL3-3.2.0.tar.gz
1333fd2a05ab8a0572106e3b7fb8161ea0b67ab7d0a1b8bdd14b47f89ac8a611 SPIRV-Cross-1.3.290.0.tar.gz $gh/KhronosGroup/SPIRV-Cross/archive/refs/tags/vulkan-sdk-1.3.290.0.tar.gz"
opt="-O3 -mcpu=cortex-a35 -ffile-prefix-map=/s=."

in_container() { # LOG CODE [podman options]
    local log=$1 code=$2; shift 2
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --memory=12g --tmpfs /tmp:rw,nosuid,nodev,exec -v "$sdk:$sdk:ro,z" "$@" \
        -e H="$sdk" -e OPT="$opt" -e JOBS="${JOBS:-14}" "$(cat "$repo/build/phase4/rootfs-container.iid")" bash -euc '
unset PKG_CONFIG_LIBDIR PKG_CONFIG_SYSROOT_DIR PKG_CONFIG_PATH
export PATH=$H/bin:$PATH CCACHE_DISABLE=1 X=aarch64-buildroot-linux-gnu
# the SDK says CMAKE_SYSTEM_NAME Buildroot: LINUX unset, cpuinfo and DuckStation refuse it
cm() { cmake -G Ninja -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_TOOLCHAIN_FILE=$H/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_FLAGS="$OPT" -DCMAKE_CXX_FLAGS="$OPT" -DCMAKE_PREFIX_PATH=/deps -DCMAKE_FIND_ROOT_PATH="$H/$X/sysroot;/deps" "$@"; }
'"$code" > "$log" 2>&1 || { tail -40 "$log"; echo "failed (log $log)" >&2; exit 1; }
}

case "${1:-}" in
fetch)
    mkdir -p "$dl"
    while read -r sha f url; do
        [ -s "$dl/$f" ] || curl -sSfL --retry 2 -o "$dl/$f" "$url"
        echo "$sha  $dl/$f" | sha256sum -c --quiet
    done <<< "$inputs"
    echo "fetched" ;;
deps)
    while read -r sha f _; do echo "$sha  $dl/$f" | sha256sum -c --quiet; done <<< "$inputs"
    # a finished library leaves deps/.done-NAME; delete deps/ to redo all
    s=$area/deps-src; rm -rf "$s"; mkdir -p "$s" "$area/deps" "$area/logs"
    for f in "$dl"/*.tar.gz; do tar -C "$s" -xzf "$f"; done
    (cd "$s" && unzip -q "$dl/libbacktrace.zip" && mv shaderc-* shaderc && mv cpuinfo-* cpuinfo && mv soundtouch-* soundtouch &&
        mv libwebp-* libwebp && mv SDL3-* SDL3 && mv SPIRV-Cross-* SPIRV-Cross && mv libbacktrace-* libbacktrace)
    in_container "$area/logs/deps.log" '
cd /s
b() { local d=$1; shift; [ ! -e /deps/.done-$d ] || return 0; cm -S $d -B $d/b -DCMAKE_INSTALL_PREFIX=/deps -DCMAKE_INSTALL_LIBDIR=lib "$@"; ninja -C $d/b -j8 install; touch /deps/.done-$d; }
[ -e /deps/.done-libbacktrace ] || (cd libbacktrace && ./configure --host=$X --prefix=/deps --with-pic --disable-shared CC=$X-gcc CFLAGS="$OPT" && make -j8 && make install && touch /deps/.done-libbacktrace)
b soundtouch -DBUILD_SHARED_LIBS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON
b cpuinfo -DCPUINFO_LIBRARY_TYPE=static -DCPUINFO_RUNTIME_TYPE=shared -DCPUINFO_LOG_LEVEL=error -DCPUINFO_LOG_TO_STDIO=ON \
    -DCPUINFO_BUILD_TOOLS=OFF -DCPUINFO_BUILD_UNIT_TESTS=OFF -DCPUINFO_BUILD_MOCK_TESTS=OFF -DCPUINFO_BUILD_BENCHMARKS=OFF \
    -DUSE_SYSTEM_LIBS=ON -DCMAKE_POSITION_INDEPENDENT_CODE=ON
b libwebp -DWEBP_BUILD_ANIM_UTILS=OFF -DWEBP_BUILD_CWEBP=OFF -DWEBP_BUILD_DWEBP=OFF -DWEBP_BUILD_GIF2WEBP=OFF \
    -DWEBP_BUILD_IMG2WEBP=OFF -DWEBP_BUILD_VWEBP=OFF -DWEBP_BUILD_WEBPINFO=OFF -DWEBP_BUILD_WEBPMUX=OFF \
    -DWEBP_BUILD_EXTRAS=OFF -DBUILD_SHARED_LIBS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON
b SPIRV-Cross -DSPIRV_CROSS_SHARED=ON -DSPIRV_CROSS_STATIC=ON -DSPIRV_CROSS_CLI=OFF -DSPIRV_CROSS_ENABLE_TESTS=OFF \
    -DSPIRV_CROSS_ENABLE_GLSL=ON -DSPIRV_CROSS_ENABLE_HLSL=OFF -DSPIRV_CROSS_ENABLE_MSL=OFF -DSPIRV_CROSS_ENABLE_CPP=OFF \
    -DSPIRV_CROSS_ENABLE_REFLECT=OFF -DSPIRV_CROSS_ENABLE_C_API=ON -DSPIRV_CROSS_ENABLE_UTIL=ON
# dlopened GBM: the Mali file name of the SDK is not the one of the firmware
sed -i "/DYNAMIC_GBM /s/[$][{]GBM_LIB_SONAME[}]/libgbm.so.1/" SDL3/cmake/sdlchecks.cmake
grep -F libgbm.so.1 SDL3/cmake/sdlchecks.cmake
# the GBM 10.4 header has no LINEAR flag; CURSOR buffers take gbm_bo_write (sdl2 patch 0003)
sed -i "s/ | GBM_BO_USE_LINEAR);/);/" SDL3/src/video/kmsdrm/SDL_kmsdrmmouse.c
b SDL3 -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TESTS=OFF -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=ON -DSDL_VULKAN=ON \
    -DSDL_OPENGL=OFF -DSDL_OPENGLES=ON -DSDL_PIPEWIRE=ON -DSDL_ALSA=ON -DSDL_PULSEAUDIO=OFF -DSDL_JACK=OFF -DSDL_SNDIO=OFF \
    -DSDL_OSS=OFF -DSDL_DBUS=OFF -DSDL_IBUS=OFF -DSDL_HIDAPI=OFF -DSDL_LIBUDEV=ON -DSDL_CAMERA=OFF -DSDL_GPU=OFF -DSDL_RENDER=OFF
b shaderc -DSHADERC_SKIP_TESTS=ON -DSHADERC_SKIP_EXAMPLES=ON -DSHADERC_SKIP_COPYRIGHT_CHECK=ON -DPython3_EXECUTABLE=$(command -v python3)
' -v "$s:/s:rw,z" -v "$area/deps:/deps:rw,z"
    [ ! -d "$s/SDL3/b" ] || grep -E "SDL_(VIDEO_DRIVER_KMSDRM|VIDEO_VULKAN|AUDIO_DRIVER_PIPEWIRE|AUDIO_DRIVER_ALSA)" "$s"/SDL3/b/include-config-*/build_config/SDL_build_config.h
    rm -rf "$s"; ls "$area/deps/lib" ;;
build)
    [ "$(git -C "$src" rev-parse HEAD)" = "$src_commit" ] || { echo "davstation-src is not at $src_commit" >&2; exit 1; }
    [ -d "$area/deps/lib" ] || { echo 'run build-davstation.sh deps first' >&2; exit 1; }
    [ -s "$openbios/openbios.bin" ] || { echo 'run build-openbios.sh build first' >&2; exit 1; }
    stage=$area/stage
    if [ "${RESUME:-0}" = 1 ] && [ -d "$stage/b" ]; then # go on after an error (stage/src as it is)
        mkdir -p "$stage/nopatch"; patches=$stage/nopatch
    else
        rm -rf "$stage" "$tree"; mkdir -p "$stage" "$area/logs" "$repo/port/patches/davstation"
        cp -r --reflink=auto "$src" "$stage/src"; patches=$repo/port/patches/davstation
    fi
    in_container "$area/logs/build.log" '
cd /s/src
for p in /patches/*.patch; do [ ! -f "$p" ] || patch -s -Np1 < "$p"; done
OPT="$OPT -flax-vector-conversions" # clang mixes NEON vector types freely
cm -B /s/b -S . -DBUILD_DAVSTATION_FRONTEND=ON -DENABLE_X11=OFF -DENABLE_WAYLAND=OFF -DENABLE_OPENGL=ON -DENABLE_VULKAN=ON \
    -DHOST_PAGE_SIZE=4096 -DHOST_CACHE_LINE_SIZE=64 -DCMAKE_CXX_STANDARD_LIBRARIES="-L/deps/lib -lsharpyuv" \
    -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON -DCMAKE_SKIP_BUILD_RPATH=OFF -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DCMAKE_INSTALL_RPATH="\$ORIGIN/lib"
ninja -C /s/b -j"${JOBS:-14}" -k 0 davstation
' -v "$stage:/s:rw,z" -v "$area/deps:/deps:ro,z" -v "$patches:/patches:ro,z"
    d=$tree/$dest; mkdir -p "$d/lib"
    cp "$stage/b/bin/davstation" "$d/"; cp -r "$stage/b/bin/resources" "$d/"
    cp "$src/LICENSE" "$d/"
    # the free BIOS for cards without a real one (build-openbios.sh)
    cp "$openbios/openbios.bin" "$d/resources/"; cp "$openbios/LICENSE" "$d/OPENBIOS-LICENSE"; chmod 644 "$d/resources/openbios.bin"
    for l in libSDL3.so.0 libsoundtouch.so.2 libshaderc_shared.so libspirv-cross-c-shared.so.0; do
        cp -L "$area/deps/lib/$l" "$d/lib/$l"
    done
    cp "$d/davstation" "$area/davstation.debug" # unstripped, for addr2line (not shipped)
    "$sdk/bin/aarch64-buildroot-linux-gnu-strip" --strip-unneeded "$d/davstation" "$d"/lib/*
    rm -rf "$stage"
    (cd "$d" && find . -type f | sort | xargs -d '\n' sha256sum > "$area/SHA256SUMS")
    du -sh "$d"; ls -l "$d" "$d/lib"; readelf -d "$d/davstation" | grep -E 'NEEDED|RUNPATH' ;;
*) sed -n '4,20p' "$0"; exit 2 ;;
esac
