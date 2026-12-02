#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Build libgomp.so.1 (GCC's OpenMP runtime) for the firmware: Scrappy's
# bundled Skyscraper links Ubuntu's libb2, which needs it, and the Buildroot
# toolchain is built without OpenMP (BR2_GCC_ENABLE_OPENMP would rebuild the
# whole toolchain). Built from the same GCC 13.4.0 source tree the
# toolchain came from (build/m3a/output/build/host-gcc-final-13.4.0), with
# the toolchain's own cross compiler, so it matches the image's libstdc++ and
# libgcc_s and is covered by the same GCC source offer.
#
#   build-libgomp.sh   -> build/m23/libgomp/tree/usr/lib/libgomp.so.1
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
host=$repo/build/m3a/output/host
gcc_src=$repo/build/m3a/output/build/host-gcc-final-13.4.0
out=$repo/build/m23/libgomp/tree/usr/lib
log=$repo/build/logs/libgomp-build.log
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
[ -x "$gcc_src/libgomp/configure" ] || { echo "no GCC source at $gcc_src" >&2; exit 1; }
mkdir -p "$out" "${log%/*}"
podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
    --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev,exec,size=1g \
    -v "$host:$host:ro,z" -v "$gcc_src:/src/gcc:ro,z" -v "$out:/out:rw,z" "$iid" sh -euc '
    t='"$host"'/bin/aarch64-buildroot-linux-gnu
    mkdir -p /tmp/b && cd /tmp/b
    CC="$t-gcc" AR="$t-ar" RANLIB="$t-ranlib" \
    CFLAGS="-mcpu=cortex-a35 -O2 -pipe -fstack-protector-strong -D_FORTIFY_SOURCE=1" \
    LDFLAGS="-Wl,-z,relro,-z,now" \
        /src/gcc/libgomp/configure --host=aarch64-buildroot-linux-gnu \
        --build="$(/src/gcc/config.guess)" --prefix=/usr --disable-multilib \
        --disable-werror --enable-shared --disable-static --enable-linux-futex
    make -j"$(nproc)"
    "$t-strip" --strip-unneeded -o /out/libgomp.so.1.tmp .libs/libgomp.so.1.0.0
    mv /out/libgomp.so.1.tmp /out/libgomp.so.1' > "$log" 2>&1 || { tail -30 "$log" >&2; exit 1; }
echo "${out#"$repo"/}/libgomp.so.1: $(sha256sum "$out/libgomp.so.1" | cut -c1-16) ($(stat -c %s "$out/libgomp.so.1") bytes)"
