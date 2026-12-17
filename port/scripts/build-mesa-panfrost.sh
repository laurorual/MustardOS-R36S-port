#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M24 (decision 80) developer tool: Mesa with the Panfrost Gallium driver
# (GLES 2/3, EGL on GBM, kmsro for the Rockchip display) for the GPU
# driver evaluation on the 5.10 Panfrost trial kernel (build-kernel-510.sh,
# K510_VARIANT=panfrost). Mesa 24.0.9, Buildroot 2025.02's version and
# tarball hash (24.x Panfrost needs no LLVM/libclc), cross-built with the
# firmware Buildroot SDK (meson 1.7, python 3.12) in the rootfs container;
# Mako (pure Python) from PyPI, pinned below, on PYTHONPATH (MarkupSafe
# from its sdist without the C speedups).
# Output: build/m24/mesa/stage/usr/{lib,share} for p3 (LD_LIBRARY_PATH;
# never in the image).
#
#   build-mesa-panfrost.sh fetch   network
#   build-mesa-panfrost.sh build   offline, in the rootfs container
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
area=$repo/build/m24/mesa dl=$repo/build/m24/mesa/dl
iid=$(cat "$repo/build/phase4/rootfs-container.iid")
sdk=$repo/build/m3a/output
mesa='mesa-24.0.9'
files="$mesa.tar.xz 51aa686ca4060e38711a9e8f60c8f1efaa516baf411946ed7f2c265cd582ca4c https://archive.mesa3d.org/$mesa.tar.xz
Mako-1.3.8-py3-none-any.whl 42f48953c7eb91332040ff567eb7eea69b22e7a4affbc5ba8e845e8f730f6627 https://files.pythonhosted.org/packages/1e/bf/7a6a36ce2e4cafdfb202752be68850e22607fccd692847c45c1ae3c17ba6/Mako-1.3.8-py3-none-any.whl
MarkupSafe-2.1.5.tar.gz d283d37a890ba4c1ae73ffadf8046435c76e7bc2247bbb63c00bd1a709c6544b https://files.pythonhosted.org/packages/87/5b/aae44c6655f3801e81aa3eef09dbbf012431987ba564d7231722f68df02d/MarkupSafe-2.1.5.tar.gz"
mkdir -p "$dl"
check() { echo "$files" | while read -r f s _; do
    [ "$(sha256sum < "$dl/$f" | cut -d' ' -f1)" = "$s" ] || { echo "$f: sha256 differs" >&2; exit 1; }; done; }
case ${1:-} in
fetch)
    echo "$files" | while read -r f _ u; do [ -s "$dl/$f" ] || curl -sfL -o "$dl/$f" "$u"; done
    check; echo fetched ;;
build)
    check
    rm -rf "$area/src" "$area/py" "$area/b" "$area/stage"; mkdir -p "$area/src" "$area/py" "$area/stage"
    tar -C "$area/src" -xJf "$dl/$mesa.tar.xz"
    (cd "$area/py" && python3 -I -m zipfile -e "$dl/Mako-1.3.8-py3-none-any.whl" . &&
        tar -xzf "$dl/MarkupSafe-2.1.5.tar.gz" --strip-components=2 MarkupSafe-2.1.5/src/markupsafe)
    # the SDK's meson cross file with its install paths (/m3a/output)
    podman run --rm --network=none --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --memory=6g --tmpfs /tmp:rw,nosuid,nodev,size=1g \
        -v "$sdk:/m3a/output:ro,z" -v "$area:/s:rw,z" "$iid" bash -euc '
        h=/m3a/output/host
        export PATH=$h/bin:$PATH PYTHONPATH=/s/py
        python3 -c "import mako, markupsafe"
        cd /s/src/'"$mesa"'
        meson setup /s/b --cross-file $h/etc/meson/cross-compilation.conf \
            --prefix=/usr --buildtype=release -Db_ndebug=true \
            -Dgallium-drivers=panfrost,kmsro -Dvulkan-drivers=panfrost \
            -Dplatforms= -Dglx=disabled -Dopengl=false -Dgles1=disabled -Dgles2=enabled \
            -Degl=enabled -Dgbm=enabled -Dshared-glapi=enabled -Dglvnd=false \
            -Dllvm=disabled -Dvalgrind=disabled -Dlibunwind=disabled -Dzstd=disabled \
            -Dgallium-va=disabled -Dgallium-vdpau=disabled -Dgallium-xa=disabled \
            -Dgallium-nine=false -Dgallium-opencl=disabled -Dgallium-rusticl=false \
            -Dbuild-tests=false -Dtools= -Dvideo-codecs= > /s/setup.log 2>&1 || { tail -30 /s/setup.log; exit 1; }
        ninja -C /s/b > /s/build.log 2>&1 || { tail -40 /s/build.log; exit 1; }
        DESTDIR=/s/stage ninja -C /s/b install > /s/install.log 2>&1
        $h/bin/aarch64-buildroot-linux-gnu-strip --strip-unneeded /s/stage/usr/lib/*.so.*.* /s/stage/usr/lib/dri/*.so 2>/dev/null || :
        ls /s/stage/usr/lib /s/stage/usr/lib/dri'
    echo "built: $area/stage" ;;
*) sed -n '3,15p' "$0" >&2; exit 2 ;;
esac
