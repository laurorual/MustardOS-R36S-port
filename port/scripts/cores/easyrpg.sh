# SPDX-License-Identifier: MIT
# shellcheck shell=sh disable=SC2154,SC2086,SC2011 # sourced text: $sdk, $t, $CC... come from build-cores.sh
# EasyRPG Player (RPG Maker 2000/2003), MustardOS's pins and options
# (roux libretro-easyrpg). The target has none of the audio libraries and
# no pixman or ICU: they are linked in, from the archives build-cores.sh
# fetched into deps/. Left out: wildmidi and fluidsynth (they need sound
# banks the image doesn't have; the built-in FM synthesizer plays MIDI),
# libsndfile (dr_wav, built in, plays WAV).
p=/stage/p S=$sdk/aarch64-buildroot-linux-gnu/sysroot d=/stage/d
export PATH="$sdk/bin:$PATH" # meson, ninja, cmake
export PKG_CONFIG=$sdk/bin/pkg-config PKG_CONFIG_SYSROOT_DIR=/
export PKG_CONFIG_LIBDIR=$p/lib/pkgconfig:$S/usr/lib/pkgconfig:$S/usr/share/pkgconfig
base=$CFLAGS; export CFLAGS="$base -fPIC" CXXFLAGS="$CXXFLAGS -fPIC"
export CPPFLAGS="-I$p/include" LDFLAGS="$LDFLAGS -L$p/lib"
mkdir -p $p/include $p/lib $d
for a in deps/*; do n=${a##*/}; n=${n%%.t*}; mkdir -p $d/$n; tar -C $d/$n -xf $a --strip-components=1; done
conf() { # NAME OPTION...
    n=$1; shift
    (cd $d/$n && ./configure -q --host=aarch64-buildroot-linux-gnu --prefix=$p --disable-shared --enable-static "$@" &&
        make -s -j4 && make -s install)
}
tc="-DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_POSITION_INDEPENDENT_CODE=ON"
# ICU: only what liblcf uses (converters, charset detection, NFKC), built
# directly; the data archive is cut to the converters and normalizers.
icu() (
    cd $d/icu/source || exit
    python3 -I - data/in/icudt79l.dat icudt.dat <<'P'
import struct, sys
b = open(sys.argv[1], 'rb').read()
h = struct.unpack_from('<H', b)[0]
n = struct.unpack_from('<I', b, h)[0]
toc = [struct.unpack_from('<II', b, h + 4 + 8 * i) for i in range(n)]
name = lambda o: b[h + o:b.index(b'\0', h + o)]
ends = [t[1] for t in toc[1:]] + [len(b) - h]
keep = [(name(o), b[h + s:h + e]) for (o, s), e in zip(toc, ends)
        if name(o).endswith((b'.cnv', b'.nrm')) or name(o).endswith(b'cnvalias.icu')]
names, pos = b'', []
base = 4 + 8 * len(keep)
for k, _ in keep:
    pos.append(base + len(names)); names += k + b'\0'
out = bytearray(struct.pack('<I', len(keep)) + bytes(8 * len(keep)) + names)
for i, (_, v) in enumerate(keep):
    out += bytes(-(h + len(out)) % 16)
    struct.pack_into('<II', out, 4 + 8 * i, pos[i], len(out)); out += v
open(sys.argv[2], 'wb').write(b[:h] + out)
print('icu data:', len(keep), 'items,', len(out), 'bytes')
P
    printf '.section .rodata\n.balign 16\n.globl icudt79_dat\n.type icudt79_dat,%%object\nicudt79_dat:\n.incbin "icudt.dat"\n.size icudt79_dat,.-icudt79_dat\n.section .note.GNU-stack,"",%%progbits\n' > dat.s
    $CC -c dat.s -o dat.o; ${t}ar rcs $p/lib/libicudata.a dat.o
    f="$CXXFLAGS -std=c++17 -w -DU_STATIC_IMPLEMENTATION -DNDEBUG -ffunction-sections -fdata-sections -Icommon -Ii18n"
    ls common/*.cpp | xargs -P8 -I{} $CXX $f -DU_COMMON_IMPLEMENTATION -c {} -o {}.o
    ls i18n/csdetect.cpp i18n/csmatch.cpp i18n/csr*.cpp i18n/inputext.cpp i18n/ucsdet.cpp i18n/ucln_in.cpp |
        xargs -P8 -I{} $CXX $f -DU_I18N_IMPLEMENTATION -c {} -o {}.o
    ${t}ar rcs $p/lib/libicuuc.a common/*.o; ${t}ar rcs $p/lib/libicui18n.a i18n/*.o
    cp -r common/unicode $p/include/; cp i18n/unicode/*.h $p/include/unicode/
)
icu & i=$!
(conf ogg && conf vorbis --with-ogg=$p --disable-oggtest --disable-examples) & v=$!
conf mpg123 --disable-components --enable-libmpg123 --with-cpu=aarch64 & m=$!
conf speexdsp --disable-examples --disable-neon & s=$!
conf opus --disable-doc --disable-extra-programs & o=$!
for j in $i $v $m $s $o; do wait $j; done
conf opusfile --disable-http --disable-examples --disable-doc
(cd $d/pixman && meson setup b --cross-file $sdk/etc/meson/cross-compilation.conf --prefix=$p --libdir=lib \
    --default-library=static --buildtype=release -Dtests=disabled -Ddemos=disabled -Dc_args="$CFLAGS" && ninja -C b install)
cmake -S $d/xmp -B $d/xmp/b $tc -DCMAKE_INSTALL_PREFIX=$p -DBUILD_SHARED=OFF -DBUILD_STATIC=ON && cmake --build $d/xmp/b -j8 --target install
cmake -S $d/fmt -B $d/fmt/b $tc -DCMAKE_INSTALL_PREFIX=$p -DCMAKE_INSTALL_LIBDIR=lib -DFMT_TEST=OFF -DBUILD_SHARED_LIBS=OFF && cmake --build $d/fmt/b -j8 --target install
$CC $CFLAGS -c $d/inih/ini.c -o $d/ini.o && ${t}ar rcs $p/lib/libinih.a $d/ini.o && cp $d/inih/ini.h $p/include/
# freetype, harfbuzz and libpng are the target's
export PKG_CONFIG_LIBDIR=$S/usr/lib/pkgconfig:$S/usr/share/pkgconfig PKG_CONFIG_SYSROOT_DIR=$S
mkdir -p lib/liblcf builds/libretro/libretro-common
cp -r $d/lcf/. lib/liblcf/; cp -r $d/lrc/. builds/libretro/libretro-common/
cmake -S . -B b $tc -DPLAYER_TARGET_PLATFORM=libretro -DPLAYER_BUILD_LIBLCF=ON -DPLAYER_WITH_LHASA=OFF \
    -DPLAYER_WITH_NATIVE_MIDI=OFF -DCMAKE_PREFIX_PATH=$p -DCMAKE_FIND_ROOT_PATH="$p;$S" -DICU_ROOT=$p \
    -DLIBLCF_WITH_ICU=ON -DLIBLCF_WITH_INI=ON -DINIH_INCLUDE_DIR=$p/include -DINIH_LIBRARY=$p/lib/libinih.a -Dfmt_DIR=$p/lib/cmake/fmt \
    -DCMAKE_CXX_FLAGS="$CXXFLAGS -DU_STATIC_IMPLEMENTATION -DOPUSFILE_STATIC -ffunction-sections -fdata-sections" \
    -DCMAKE_SHARED_LINKER_FLAGS="$LDFLAGS -Wl,--gc-sections -Wl,--exclude-libs,ALL"
cmake --build b -j8 --target easyrpg_libretro
