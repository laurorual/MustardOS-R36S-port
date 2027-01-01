#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# shellcheck disable=SC2016 # the container script expands its own variables
# M3c: libretro cores for muxretro, cross-built with the Buildroot SDK.
#
#   build-cores.sh fetch [NAME...]   network: shallow clone of the pinned
#                                    commit (+ submodules) -> reproducible
#                                    tarball in build/m3c/cores/cache; checks
#                                    or prints its SHA256
#   build-cores.sh build [NAME...]   offline, in the phase4-rootfs container:
#                                    unpack, make, copy the .so to
#                                    build/m3c/cores/out (+ SHA256SUMS);
#                                    ppsspp also its system assets
#                                    (out/ppsspp-assets)
#   CORE_DEBUG=1 build NAME          -g build for gdb: unstripped .so in
#                                    build/m3c/cores/debug, the stripped one
#                                    in debug/stripped (out/ untouched)
#
# NAME: a table row (default: all). Each line of
# the table: name repo commit tarball-sha256 output-so license.
# Patches for a row: port/patches/cores/NAME/*.patch (git apply).
set -euo pipefail
export LC_ALL=C
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
work=$repo/build/phase4 area=$repo/build/m3c/cores
cache=$area/cache out=$area/out
mkdir -p "$cache" "$out" "$area/logs"
table() {
    cat <<'EOF'
snes9x2005 https://github.com/libretro/snes9x2005 a79dfe9047e7fec58808aefe48ad2bf499c7af11 180a70f1dab01113418b41bd7a7cc4a639b6f3fa8b45bae9eb0ca8d5c58e59be snes9x2005_plus_libretro.so non-commercial(snes9x)
gpsp https://github.com/libretro/gpsp 5819380c2ffb0900219d700a382ee68c464ebb99 9a2f10b490d569cec7e08d62157dfaa1e8abef6a71384716d5031d04cc804657 gpsp_libretro.so GPL-2.0
picodrive https://github.com/libretro/picodrive 1890c2932234c9d30f4cd3851d02228baae8f09e 85fed6169938d1321dd43ef7d58a505ac482439bbdca3ff98570b3259b4cd8cb picodrive_libretro.so non-commercial(picodrive)
pcsx_rearmed https://github.com/libretro/pcsx_rearmed 69dbebafa1bd71e873a054c1751636907044f0fe c634958ae8a140a0647039c09b7056f74934107b31b26f063484da825632af60 pcsx_rearmed_libretro.so GPL-2.0
stella2014 https://github.com/libretro/stella2014-libretro 7d1361e407e63f29e52892655069e5fb4096e691 b00e898f3bbe95802b3a7ad7c64de4f7dd9714a936e2f32fb2c4d8e30f17fbf9 stella2014_libretro.so GPL-2.0
prosystem https://github.com/libretro/prosystem-libretro 8a88014287c7a01cd568067e5a557d0a2b2a051f 38e633de20a4fe1f40a8067fd1228cc145a667312eb0508a7a267c9bd67fdf34 prosystem_libretro.so GPL-2.0
handy https://github.com/libretro/libretro-handy bc55d462f0b2d6b073ea93dc552ebd73cec60fd1 ef78a0130dac48525971cdfc573e1dcc3c317fb19791328fad01cac26cad8bc3 handy_libretro.so Zlib
pce_fast https://github.com/libretro/beetle-pce-fast-libretro 2e08e70fdb558ad865b738d48ffab5b03c4716e7 d556475c9b582f0d0ab6c1e7ae5e696c904971f9c2e6b21b34c126d20c52ccda mednafen_pce_fast_libretro.so GPL-2.0
ngp https://github.com/libretro/beetle-ngp-libretro a50d5ac288a81f2104ddf43195a4efdd15c72227 3c06ba341e65483d5d778b086d49a0cd690c2d26b6d4ab5e922da6c213700935 mednafen_ngp_libretro.so GPL-2.0
wswan https://github.com/libretro/beetle-wswan-libretro 4b01295838ea89e3f1355bbe4cb5cf98aa6108cd e03d534ca36480ab1256007c6c0906da7943c9c37e63cb5897eadc4b0b8cd09d mednafen_wswan_libretro.so GPL-2.0
bluemsx https://github.com/libretro/blueMSX-libretro 75de53a3c851e1e951f09add6b59314cdf06b46b 5ffa2735fc536b3bde9d72ef148ca03a19b8a7a1805d20ecb47a81151249f60f bluemsx_libretro.so GPL-2.0
gearcoleco https://github.com/drhelius/Gearcoleco e1b903873523e79ed75659fe8e1a2b36500602ef f6ac03846ed5512e9b091b8fab441450b5283c256aa2222daa7bc14eb92c32f0 platforms/libretro/gearcoleco_libretro.so GPL-3.0
gearsystem https://github.com/drhelius/Gearsystem bcf7408f1b6872016d1492536ec9c9cab7ce7b10 fe8580499e7c547899a2d84cd04298b975cc7bc3627301212cd07f6c8c72933d platforms/libretro/gearsystem_libretro.so GPL-3.0
pokemini https://github.com/libretro/PokeMini 132111b76343559860532a1ccc094f93f1ed5650 8fade789e8990d4066e9c77a714c9728bfbbf8bada46de5415c955191be249a5 pokemini_libretro.so GPL-3.0
fbneo https://github.com/libretro/FBNeo d31b38812e1b7bc810c864f038bbce6873490288 43707ea6fd077eae604e3bca86df7877d205c12510da965bcff4a6ab4f6fbda0 src/burner/libretro/fbneo_libretro.so non-commercial(fbneo)
mame2003_plus https://github.com/libretro/mame2003-plus-libretro aa8f157957c3c70ac624b8e473034a57899d66ae 6f186d41b5a9906185100052d8ffc5abfd2d4585e2416934688ebeaee56f371f mame2003_plus_libretro.so non-commercial(mame)
mupen64plus_next https://github.com/libretro/mupen64plus-libretro-nx 8623e490a8773fcb6c10f424cebbdb0ac44e88ea 6da4bdf3669c302dcfe217a1e6c551158827b9d955ed380b4c52be8d9b3f0684 mupen64plus_next_libretro.so GPL-2.0
dosbox_pure https://github.com/libretro/dosbox-pure e39497e7c2a32c67c26e6598dd14f6d58c384bfd 37652b8c45d1ef176c1eecbbb6b2c5cb9444bd7d3e0cffb803006e183a6a882b dosbox_pure_libretro.so GPL-2.0
flycast https://github.com/libretro/flycast 328a768ab56b84623974b935b20d5a518265ba4e 3119db6b76cbbdceee304dc8b9f39fc1b9dff64c8aa5e4054068c717d1c4c565 parallel_dc_libretro.so GPL-2.0
ppsspp https://github.com/hrydgard/ppsspp fa50bb1976065c4f8b1b47af227d367fe9771555 8e8c50a3f7f5d40c9ac4207ce2dc4df1107ed97d9494b14c64ab9602df2b44a2 b/lib/ppsspp_libretro.so GPL-2.0
flycast2 https://github.com/flyinghead/flycast 5aa091fde632fb332c8d8c34e280d62dc951954c 6b39696378b3662c95a22c31790f54665f817cf741175c63309351c4ca8401a5 b/flycast_libretro.so GPL-2.0
melonds https://github.com/libretro/melonds 4081e8358e66f1ea11879560be6b813dfeaab75a cc4b9d3290e4c829981858d1f0278d8f12d183bebf1b06825ea606ce4f02a707 melonds_libretro.so GPL-3.0
yabasanshiro https://github.com/libretro/yabause 09ed8e5b2e97e7a848ea2514545c34c7b809e399 6b8f29e7754143971c5db22fcdaafb8ad0ce237a04bb53fd1f71a959403d6cab yabause/src/libretro/yabasanshiro_libretro.so GPL-2.0
gambatte https://github.com/libretro/gambatte-libretro b14881d382d251c75dcf465ccc9e0f1e1bb39ca9 34c5ceac0a5dce737e1de87bb3e409c917a4d447747292937d19865157aeae85 gambatte_libretro.so GPL-2.0
fceumm https://github.com/libretro/libretro-fceumm fb919fb6fa881aaa6279b765d480220579e5c606 24ae90660fb099493a0e5adcbac1fc9b2d4ba69ac395e4482c70a7e84d7cb989 fceumm_libretro.so GPL-2.0
picante8 https://github.com/MustardOS/picante8 86236842fd65500544fba0cf705ca35a379604d3 abf47ac1f82c1802f305ed540b871a063bb148ecf05892cbdd24596d8dadd054 picante8_libretro.so GPL-3.0
fake08 https://github.com/jtothebell/fake-08 814991a2571ad3970e386cef48f3b148aa1c27b9 120cd07b26c8e7264bac4973360314cde2672e6b862b4d4a0050eceb452a024c platform/libretro/fake08_libretro.so MIT
prboom https://github.com/libretro/libretro-prboom ab781e69a8bdb1e8b086df960b09a786f69850f1 5ea3a3bcdf85399e8abfcda80173669440bd062c7d31e38e30af93a3951265e7 prboom_libretro.so GPL-2.0
ecwolf https://github.com/libretro/ecwolf 0cccd9a85d7ffa33fb695691a8a5db246606518c 9f182ad889048b38d67b3e5052e50cc824a779c2c270592eaf6f5b0ab3d8e0f9 src/libretro/ecwolf_libretro.so GPL-2.0
nxengine https://github.com/libretro/nxengine-libretro fd1c0686f8b4c0aea9b5addbc077e3ad7da23bb7 66b972e8b33efe28df5534b09fc2af981ce44c973273916806332f3b52e1af93 nxengine_libretro.so GPL-3.0
tyrquake https://github.com/libretro/tyrquake 67db338ff4d27fdbcead61d4e54938d758ae62cb 5e4ad009c94f300b278bfee91f6c89d59192b73f24a08779d9b13251a60e9ea6 tyrquake_libretro.so GPL-2.0
vitaquake2 https://github.com/libretro/vitaquake2 4b333fe18e8816974f04432af01f87654ae16e21 453fcb0ec0abbec7a4217ab5b72db1ee7f496c7f411c339d74d51b4263a37258 vitaquake2_libretro.so GPL-2.0
atari800 https://github.com/libretro/libretro-atari800 87ed799f7c7f4366f4253169a1cddc7efb9ab80d 29a621a15bc891328107931efbc75cf0045a8ce68a00e0d59799caf5b920fabc atari800_libretro.so GPL-2.0
a5200 https://github.com/libretro/a5200 40c6f2f1ad4a3145b328d5baaf010fae6c7e752b 45b91741278cc44ac48fbcaff1c6c2e99d25820194d4861955c958eb2f483978 a5200_libretro.so GPL-2.0
cap32 https://github.com/libretro/libretro-cap32 06ad0da5d003ab8f2359300ebce4cf31d4c55b6e 4edcbba3af2f60999036603d56f3473424d1d4da6d0076d8a0267820db0adf51 cap32_libretro.so GPL-2.0
quasi88 https://github.com/libretro/quasi88-libretro 94ff9bbd03090699749e2098bb0d1c281ac4ea06 2910265b9bb5cfebb5abc8b930d65879f8ace8703ba6c693ce19beab8b344193 quasi88_libretro.so BSD-3-Clause
supergrafx https://github.com/libretro/beetle-supergrafx-libretro 9c11dcd213a79d57d2c86313971631af801f2cdc e2731975bccd3fa7cba9ae3d42b99258dd42423294e8dda2261781c268a56417 mednafen_supergrafx_libretro.so GPL-2.0
pcfx https://github.com/libretro/beetle-pcfx-libretro c1650bad5fbdcc3c3ccd45e29e3983e1ccf16cff 31398f244c64c6a839e196623a1b11cefa0773266344bdb3d46c4499f6ea9596 mednafen_pcfx_libretro.so GPL-2.0
vb https://github.com/libretro/beetle-vb-libretro d5ae54c8e23b573a3b34e888b2d48a588027e92c d773f01c522874d33ea622ad88ba1e3d07fb39d811fcf0f09baa2b0739159d42 mednafen_vb_libretro.so GPL-2.0
potator https://github.com/libretro/potator 227c5f6f3ce74d32e9002ce24c1420288559a860 b01b155ac973452da85773c27929dacb31cac0ddb1103ab74be65b41c5a4b5f3 platform/libretro/potator_libretro.so Unlicense
gw https://github.com/libretro/gw-libretro 91d599b951e7bfe7e040347f58667cba20074adc cc07377d2ffda0ce71cd5ba21382346982986b445d175440b5cce3e15564f942 gw_libretro.so Zlib
vice_x64 https://github.com/libretro/vice-libretro 9dba3735d988a857a596cabcc0281ad20bcc90e4 68b7a3f996de1dc741be8402a6b6e0f140564186a94d57e4ec39da41b42c43a1 vice_x64_libretro.so GPL-2.0
hatari https://github.com/libretro/hatari 97182f74909036b99ac898f9fc6b6f420a6a7941 918a5d89c2ff5099548ac400ff60b52930f5584451ab720e576a442f802c2349 b/src/hatari_libretro.so GPL-2.0
neocd https://github.com/libretro/neocd_libretro b1e04c738cb48a1dae0574b8877f6a116d270ca1 9111c20a2a8a2829564c65693cfa54d5f65358495d3ded6c3a9871e845391462 neocd_libretro.so LGPL-3.0
np2kai https://github.com/AZO234/NP2kai 5939e0c6d5985c4c08fc70f289a83290e5d3e6f7 e4644079a51c61faf7e1777c8a00e7a643f85a3142a12e9873613ff9b7395a0f sdl/np2kai_libretro.so MIT
puae2021 https://github.com/libretro/libretro-uae 5dbac2bf90b2dddf9d3f8d5b2ccad0651f798c1d 48dcceda769f4c626da68ad65a59d314bb832e69fb376385ed7a3f76a523475d puae2021_libretro.so GPL-2.0
tic80 https://github.com/nesbox/TIC-80 6d2a8047fab82ead698b53b4afbd57313772f276 dd2656d2391245d58702060551a62fec500525cb266cb1454b86fbcc6976098e b/bin/tic80_libretro.so MIT
ardens https://github.com/tiberiusbrown/ardens 0af7b20e99fc98352c3f2eab8d76a50cbf6613d2 687d164e233dfac6aad3f3a86ea1575f84e8e8bf647679db7b81d17331c751c5 b/ardens_libretro.so MIT
vircon32 https://github.com/vircon32/vircon32-libretro 8b4ff35efb0f3a4c2599fa85ec0e588713f83182 4b58017a972a1a08783c3b34fd43ac0bd52f383aef64b76a044eeaca881c7ccb b/vircon32_libretro.so BSD-3-Clause
chailove https://github.com/libretro/libretro-chailove 16b533f1af5b19a9c03ef7c492587018d69d4a6f 694cccce674af71926187d92b074398b6ea8fdebe06953d120cbc31b713cf5e8 chailove_libretro.so MIT
mgba https://github.com/libretro/mgba 7a12d6d4b9acb14c0ae62c9166b6a2f3d08007f6 5ac864bc69e96fe125ea5dd3114d5ea7792aba939fba5f05aa96e50964bfecd1 b/mgba_libretro.so MPL-2.0
genesis_plus_gx https://github.com/libretro/Genesis-Plus-GX 51348f65738b0c75f4b8b4488fbc67645e3769af c02cb297cc0030e4089f9ce9f04fbd806cce916de3c036261ecb8829e95a4c06 genesis_plus_gx_libretro.so non-commercial(gpgx)
snes9x https://github.com/libretro/snes9x 204ea1c0b851f960cbf223075eb1c25641cb483c df7177756d3c68f5f5b296fcbc6379d72072a9154e0eea83cc8308363e622297 libretro/snes9x_libretro.so non-commercial(snes9x)
nestopia https://github.com/libretro/nestopia 349bc90ce4963b73120104590b3d6d893c9df8ce eba2270cdbbeee9e1563fa4f21537612843f1ecd58e8e067ffca752132cfe64a libretro/nestopia_libretro.so GPL-2.0
mesen https://github.com/libretro/Mesen db07fcfce64cb09e95b4c61bff39d94c457eeddb 7c432f8b2409af5d51156095358f8c16b637c14486c8d9bfefe15046beb1b45a Libretro/mesen_libretro.so GPL-3.0
swanstation https://github.com/libretro/swanstation 631f0fb31b809e0f889d7c551fe695788e39c1d3 0d13998b9f1ef78e00c963ad4240d235c9f982450d11e543c4f123184ac0eac0 b/swanstation_libretro.so GPL-3.0
arqn64 https://github.com/Arqulation/arqN64 88239f407d94553fd067ec7e863e2712631d5125 5385cf38929055b4837fcae3a466b3f48adc679a6e798ba3d4c6cd39ad50e943 b/arq_n64_libretro.so GPL-2.0
arqgba https://github.com/Arqulation/arqGBA 1ff6b70fbf8ae12488145645adfe6c52b964b881 6ab64010d58c9da0912b9fd3b6262af161d13cacc22ed4caaa3d42ee9755dbd3 b/arq_gba_libretro.so GPL-2.0
gearboy https://github.com/drhelius/Gearboy d931cc2af9e66bc96c14c06789d129d8cec61367 8636971a9de27e936e332dacc108dccfefbbe9296a21fdcfdcb7df60e22aecf6 platforms/libretro/gearboy_libretro.so GPL-3.0
easyrpg https://github.com/EasyRPG/Player 49822362ff4fa3c9cae17d52625fdd8096e83498 ef1dfe39b7623a451fc8238e9ecb75af89a8827b06e459df0bacdd1da40be6dd b/easyrpg_libretro.so GPL-3.0
flycastvl https://github.com/flyinghead/flycast 4a913e063c95d1fae98afc64645831de0bcad57e e103f9b0b78c7d2db452db1dcdcbdb62f3a892b13353e9e7698b14ed5156ba56 flycastvl_libretro.so GPL-2.0
superwhizkid https://github.com/ryanmsartor/superwhizkid c8181b18c6ac3f5fae96d3469fe8b71fba1d243b bb83a88c0e61163ad869c751b3132c1a5e8733714a9776bedd1a6ff225d61f15 b/superwhizkid_libretro.so GPL-2.0
freej2me https://github.com/TASEmulators/freej2me-plus 240ca7fa13bedbf86a5608596bc2dce2ce9c6f5a b7c3e04bc0256ae21a98020132281fc0b26857837901a77ed64fca00941a0adc freej2me_libretro.so GPL-3.0
EOF
}
# make invocation per core (inside the container, in the source dir)
make_cmd() {
    case $1 in
        snes9x2005) echo 'make -j4 platform=unix USE_BLARGG_APU=1' ;;
        gpsp) echo 'make -j4 platform=arm64' ;;
        picodrive) echo 'make -j4 -f Makefile.libretro platform=aarch64' ;;
        pcsx_rearmed) echo 'make -j4 -f Makefile.libretro platform=unix ARCH=arm64 DYNAREC=ari64 BUILTIN_GPU=neon HAVE_PHYSICAL_CDROM=0' ;;
        # M6 (fps verdicts in milestones.md)
        stella2014|prosystem|handy|pce_fast|ngp|wswan|pokemini) echo 'make -j8 platform=unix' ;;
        bluemsx) echo 'make -j8 -f Makefile.libretro platform=unix' ;;
        gearcoleco|gearsystem) echo 'make -j8 -C platforms/libretro platform=unix' ;;
        fbneo) echo 'make -j8 -C src/burner/libretro platform=unix' ;;
        mame2003_plus) echo 'make -j8 platform=unix' ;;
        # N64: GLES3 through muxretro's hw render, aarch64 dynarec (the unix
        # rule picks the dynarec from the build host's uname -m). M7: the GLES2
        # build crashed in GLideN64's BufferedDrawer (Mali advertises
        # GL_EXT_buffer_storage, glMapBufferRange returned NULL in the 2.0
        # context); the Mali-G31 has GLES 3.2.
        mupen64plus_next) echo 'make -j8 platform=unix GLES3=1 FORCE_GLES3=1 ARCH=aarch64 WITH_DYNAREC=aarch64 HAVE_PARALLEL_RSP=0 HAVE_THR_AL=1 LLE=0' ;;
        # its unix rule picks CPU flags from the build host (uname -m)
        dosbox_pure) echo 'make -j8 platform=unix CPUFLAGS="-DPAGESIZE=4096 -mcpu=cortex-a35"' ;;
        # M8 (decision 20): GLES3 through muxretro's hw render, CMake from the
        # Buildroot SDK with its toolchain file
        # libretro/flycast is the Makefile fork; its RK3326-class platform
        flycast) echo 'make -j8 platform=arm64_cortex_a53_gles2 AS="$CC"' ;; # its .S go through ASFLAGS = gcc flags
        # M8 (M8 T3, decision 23: the fastest emulator): flyinghead's
        # Flycast v2.7 (the upstream libretro/flycast is now the parallel_dc
        # fork, which hangs at boot here), GLES3, arm64 dynarec
        flycast2) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DLIBRETRO=ON -DUSE_GLES=ON -DUSE_VULKAN=OFF -DUSE_OPENMP=ON && make -j8 flycast_libretro)' ;;
        ppsspp) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DLIBRETRO=ON -DUSING_GLES2=ON -DUSING_EGL=OFF -DUSING_FBDEV=OFF -DVULKAN=OFF -DUSING_X11_VULKAN=OFF -DUSE_WAYLAND_WSI=OFF -DUSE_DISCORD=OFF -DUSE_MINIUPNPC=OFF -DUSE_FFMPEG=ON -DUSE_SYSTEM_FFMPEG=OFF -DARM64=ON -DUNITTEST=OFF -DHEADLESS=OFF && make -j8 ppsspp_libretro)' ;;
        melonds) echo 'make -j8 platform=odroidgoa' ;;
        yabasanshiro) echo 'make -j8 -C yabause/src/libretro platform=arm64_cortex_a53_gles3' ;;
        # M9 (licences): the Phase 4 GB/NES builds (build-phase4-gb-core.py,
        # build-phase4-nes-core.py) moved here, same commits and options
        gambatte) echo 'make -j8 -f Makefile.libretro platform=unix HAVE_NETWORK=0 VIDEO_RGB565=1' ;;
        fceumm) echo 'make -j8 -f Makefile.libretro platform=unix HAVE_HDPACK=0 HAVE_NTSC=0 WANT_32BPP=0' ;;
        # M12: PICO-8 (muOS's default Picante8, MustardOS; FAKE-08 as the
        # second libretro core)
        picante8) echo 'make -j8 platform=unix' ;;
        fake08) echo 'make -j8 -C platform/libretro platform=unix' ;;
        # M16: the systems MustardOS shows by default that had no core here
        prboom|nxengine|tyrquake|atari800|a5200|cap32|quasi88|supergrafx|pcfx|vb|gw|neocd) echo 'make -j8 platform=unix' ;;
        ecwolf) echo 'make -j8 -C src/libretro platform=unix' ;;
        vitaquake2) echo 'make -j8 platform=rockchip' ;; # GLES (unix = desktop GL)
        potator) echo 'make -j8 -C platform/libretro platform=unix' ;;
        vice_x64) echo 'make -j8 platform=unix EMUTYPE=x64' ;;
        np2kai) echo 'make -j8 -C sdl -f Makefile.libretro platform=unix NP2KAI_VERSION=5939e0c NP2KAI_HASH=5939e0c' ;;
        # libretro's own CI flags (.gitlab-ci-libretro.yml); zlib and capsimage from the system/off (no network)
        hatari) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DENABLE_LIBRETRO=ON -DENABLE_HATARI=OFF -DENABLE_TOOLS=OFF -DENABLE_STATIC_ZLIB=OFF -DENABLE_STATIC_CAPSIMAGE=OFF -DCMAKE_DISABLE_FIND_PACKAGE_Udev=ON -DENABLE_TRACING=OFF && make -j8 hatari_libretro)' ;;
        puae2021) echo 'make -j8 platform=unix TARGET_NAME=puae2021' ;;
        # M16 batch 2: fantasy consoles and the alternative cores
        tic80) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DBUILD_LIBRETRO=ON -DBUILD_PLAYER=OFF -DBUILD_SDL=OFF -DBUILD_SOKOL=OFF -DBUILD_DEMO_CARTS=OFF -DBUILD_TOOLS=OFF -DBUILD_WITH_MRUBY=OFF -DBUILD_STATIC=ON && make -j8 tic80_libretro)' ;;
        ardens) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DARDENS_LIBRETRO=ON -DARDENS_PLAYER=OFF -DARDENS_DEBUGGER=OFF -DARDENS_WEB_JS=OFF && make -j8 ardens_libretro)' ;;
        vircon32) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DENABLE_OPENGLES3=1 -DOPENGL_LIBRARIES=GLESv2 && make -j8)' ;;
        mgba) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DLIBMGBA_ONLY=ON -DBUILD_LIBRETRO=ON && make -j8)' ;; # libretro CI flags
        mesen) echo 'make -j8 -C Libretro platform=unix' ;;
        chailove) echo 'make -j8 platform=unix' ;;
        genesis_plus_gx) echo 'make -j8 -f Makefile.libretro platform=unix' ;;
        snes9x) echo 'make -j8 -C libretro platform=unix' ;;
        nestopia) echo 'make -j8 -C libretro platform=unix' ;;
        # decision 95: ARQ_N64_TUNE would add -march=armv8-a -mtune=cortex-a55
        arqn64) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DARQ_N64_TUNE=OFF && make -j8 arq_n64_libretro)' ;;
        arqgba) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release && make -j8 arq_gba_libretro)' ;;
        swanstation) echo 'mkdir -p b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DBUILD_LIBRETRO_CORE=ON && make -j8 swanstation_libretro)' ;;
        gearboy) echo 'make -j8 -C platforms/libretro platform=unix' ;;
        easyrpg) cat "$repo/port/scripts/cores/easyrpg.sh" ;;
        # M25 (2612 Release 2), roux's options: Flycast before its rewrite, without Vulkan
        flycastvl) echo 'make -j8 platform=arm64 TARGET_NAME=flycastvl FORCE_GLES=1 HAVE_VULKAN=0 HAVE_GENERIC_JIT=0 HAVE_OPENMP=0 AS="$CC"' ;;
        # decision 124 (J2ME), roux's recipe: the core and its Java side, built together (they share a pipe
        # protocol); newer pins do not start (port/patches/cores/README); the JDK and ant are build tools only (tools below)
        freej2me) echo '(export JAVA_HOME=/stage/tools/jdk; sh ../tools/ant/bin/ant -Dsource.version=8 -Dtarget.version=8 jar-libretro) && make -j8 -C src/libretro platform=unix && mv src/libretro/freej2me_plus_libretro.so freej2me_libretro.so' ;;
        superwhizkid) echo 'mkdir cc65 && tar -C cc65 -xf deps/cc65.tgz --strip-components=1 && (env -u CFLAGS -u LDFLAGS -u CROSS_COMPILE CC=gcc AR=ar LD=gcc make -s -j8 -C cc65/src ca65 ld65) && mkdir b && (cd b && $sdk/bin/cmake .. -DCMAKE_TOOLCHAIN_FILE=$sdk/share/buildroot/toolchainfile.cmake -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF -DPython3_EXECUTABLE="$(command -v python3)" -DSUPERWHIZKID_CA65=/stage/src/cc65/bin/ca65 -DSUPERWHIZKID_LD65=/stage/src/cc65/bin/ld65 && make -j8 superwhizkid_libretro)' ;;
    esac
}
# Extra archives a row needs, put as they are into src/deps (easyrpg: the
# pins of MustardOS's recipes): name sha256 url
deps() {
    # its data is 6502 code, assembled on the host by cc65
    [ "$1" != superwhizkid ] || echo cc65.tgz 157b8051aed7f534e5093471e734e7a95e509c577324099c3c81324ed9d0de77 https://codeload.github.com/cc65/cc65/tar.gz/refs/tags/V2.19
    [ "$1" = easyrpg ] || return 0
    cat <<'EOF'
fmt.tgz 1723f27eed50e751037f49dcdf73e33b17658f1178ea1c1f829a30bb02335745 https://codeload.github.com/fmtlib/fmt/tar.gz/e69e5f977d458f2650bb346dadf2ad30c5320281
inih.tgz 335de1a0303c9c23e72132d20ea1e70ae5f35a7475312b0047bf809ac8f97f3f https://codeload.github.com/benhoyt/inih/tar.gz/611ab51f8dd7ec583543815b0de693495045fbf8
lcf.tgz 767dd5353dcb9bc792b215bd33c935eda6ea4b1bde7ad3da150d210ad573d6d8 https://codeload.github.com/EasyRPG/liblcf/tar.gz/2df84eb9dc9ce239dc0627763f7e4c92e9a2aabb
lrc.tgz fd8775b3aad3d2a00e8ecc073cfc4d82bd43619ce75c639b93f60950fb6c1e36 https://codeload.github.com/libretro/libretro-common/tar.gz/ae22debd425c33fe355ac2e51d9a140d7e8b3fa6
pixman.txz a098c33924754ad43f981b740f6d576c70f9ed1006e12221b1845431ebce1239 https://cairographics.org/releases/pixman-0.46.4.tar.xz
ogg.txz 5c8253428e181840cd20d41f3ca16557a9cc04bad4a3d04cce84808677fa1061 https://downloads.xiph.org/releases/ogg/libogg-1.3.6.tar.xz
vorbis.txz b33cc4934322bcbf6efcbacf49e3ca01aadbea4114ec9589d1b1e9d20f72954b https://downloads.xiph.org/releases/vorbis/libvorbis-1.3.7.tar.xz
mpg123.tbz2 e96ff1978a60511fa2e23c06bcd056d81f57e2a11de7d3dcbbaca71975fcb0ad https://downloads.sourceforge.net/project/mpg123/mpg123/1.34.1/mpg123-1.34.1.tar.bz2
speexdsp.tgz 8c777343e4a6399569c72abc38a95b24db56882c83dbdb6c6424a5f4aeb54d3d https://downloads.xiph.org/releases/speex/speexdsp-1.2.1.tar.gz
opus.tgz 6ffcb593207be92584df15b32466ed64bbec99109f007c82205f0194572411a1 https://downloads.xiph.org/releases/opus/opus-1.6.1.tar.gz
opusfile.tgz 118d8601c12dd6a44f52423e68ca9083cc9f2bfe72da7a8c1acb22a80ae3550b https://downloads.xiph.org/releases/opus/opusfile-0.12.tar.gz
xmp.tgz a25583aa3b031c78ba0b4e83387fa596fb05742622e60f60d1540ee2af79b8d9 https://github.com/libxmp/libxmp/releases/download/libxmp-4.7.4/libxmp-4.7.4.tar.gz
icu.tgz 06fa63ecb521048f8082f12ad988f6b678d90cbd88aafce24cbc94902b191d99 https://github.com/unicode-org/icu/releases/download/release-79.1/icu4c-79.1-sources.tgz
EOF
}
# Build tools a row needs on the host side, unpacked beside the source (not
# part of it, so not in the source bundle): name sha256 url
tools() {
    [ "$1" = freej2me ] || return 0
    cat <<'EOF'
jdk 0b0ac5eab6db6abaec68c9913bcddb31321e5da411c45073d520d9c125e6f7b4 https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.21.1%2B2/OpenJDK17U-jdk_x64_linux_hotspot_17.0.21.1_2.tar.gz
ant b45db2fdd76d639301550930d33dd7bc672c9d4fdea0fe8cfd2e6a3518388d59 https://archive.apache.org/dist/ant/binaries/apache-ant-1.10.18-bin.tar.gz
EOF
}
# T1: every undefined dynamic symbol must be defined by the target's libc,
# libm or ld.so (M6: also libstdc++, libgcc_s, libpthread, libdl, librt, libz
# for the C++ cores; M25: the text and picture libraries of EasyRPG) (M3c: pcsx_rearmed once linked cdrom.c without dir_list.c).
check_symbols() { # SO
    local rel=$work/graphics-config/output/host/bin/aarch64-buildroot-linux-gnu-readelf
    local t=$repo/build/m3a/output/target missing
    missing=$(comm -23 \
        <("$rel" --dyn-syms -W "$1" | awk '$7 == "UND" && $5 == "GLOBAL" && $8 != "" {sub(/@.*/, "", $8); print $8}' | sort -u) \
        <(for l in "$t/lib/libc.so.6" "$t/lib/libm.so.6" "$t/lib/ld-linux-aarch64.so.1" \
                   "$t/usr/lib/libstdc++.so.6" "$t/lib/libgcc_s.so.1" "$t/lib/libpthread.so.0" \
                   "$t/lib/libdl.so.2" "$t/lib/librt.so.1" "$t/usr/lib/libz.so.1" "$t/usr/lib/libmali.so.1" \
                   "$t/usr/lib/libfreetype.so.6" "$t/usr/lib/libharfbuzz.so.0" "$t/usr/lib/libpng16.so.16" "$t/usr/lib/libexpat.so.1"; do
              [ -e "$l" ] || l=$t/usr/lib/${l##*/}
              "$rel" --dyn-syms -W "$l" | awk '$7 != "UND" && $8 != "" {sub(/@.*/, "", $8); print $8}'; done | sort -u))
    [ -z "$missing" ] || { echo "$(basename "$1"): unresolved symbols: $(echo "$missing" | tr '\n' ' ')" >&2; return 1; }
}
mode=${1:-}; shift || :
names=("$@"); [ ${#names[@]} -gt 0 ] || mapfile -t names < <(table | cut -d' ' -f1)
row() { table | awk -v n="$1" '$1 == n' | grep . || { echo "unknown core $1" >&2; exit 2; }; }

case "$mode" in
fetch)
    for n in "${names[@]}"; do
        read -r _ url commit want _ _ < <(row "$n")
        tarball=$cache/$n-$commit.tar
        if [ ! -s "$tarball" ]; then
            tmp=$(mktemp -d "$area/fetch.XXXXXX")
            git -C "$tmp" init -q src
            git -C "$tmp/src" remote add origin "$url" # relative submodule URLs (arq*) start from it
            git -C "$tmp/src" fetch -q --depth 1 origin "$commit"
            git -C "$tmp/src" checkout -q FETCH_HEAD
            # M6: mupen64plus-nx has a gitlink without a .gitmodules file
            # (the paraLLEl RSP's gnulib, not built): nothing to init then
            git -C "$tmp/src" submodule -q update --init --recursive --depth 1 || [ ! -e "$tmp/src/.gitmodules" ]
            deps "$n" | while read -r f h u; do
                mkdir -p "$tmp/src/deps"; curl -sSfL -o "$tmp/src/deps/$f" "$u"
                echo "$h  $tmp/src/deps/$f" | sha256sum -c --quiet -
            done
            tar -C "$tmp" --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner \
                --exclude=.git --exclude=.git/* -cf "$tarball" src
            rm -rf "$tmp"
        fi
        tools "$n" | while read -r f h u; do
            [ -s "$cache/tool-$f.tgz" ] || curl -sSfL -o "$cache/tool-$f.tgz" "$u"
            echo "$h  $cache/tool-$f.tgz" | sha256sum -c --quiet -
        done
        got=$(sha256sum "$tarball" | cut -d' ' -f1)
        if [ "$want" = - ]; then echo "$n $got (not pinned yet)"
        elif [ "$got" = "$want" ]; then echo "$n ok $got"
        else echo "$n SHA256 MISMATCH $got != $want" >&2; exit 1; fi
    done ;;
build)
    for n in "${names[@]}"; do
        read -r _ _ commit want so _ < <(row "$n")
        tarball=$cache/$n-$commit.tar
        [ -s "$tarball" ] || { echo "$n: run fetch first" >&2; exit 1; }
        [ "$want" = - ] || [ "$(sha256sum "$tarball" | cut -d' ' -f1)" = "$want" ] || { echo "$n: tarball SHA256 mismatch" >&2; exit 1; }
        stage=$area/stage-$n; rm -rf "$stage"; mkdir -p "$stage"
        tar -C "$stage" -xf "$tarball"
        tools "$n" | while read -r f h _; do
            echo "$h  $cache/tool-$f.tgz" | sha256sum -c --quiet - || exit 1
            mkdir -p "$stage/tools/$f"; tar -C "$stage/tools/$f" --strip-components=1 -xzf "$cache/tool-$f.tgz"
        done
        # port/patches/cores/NAME/*.patch (M8), in name order; the ceiling
        # keeps git from finding this repository above build/ (it would
        # skip every path then)
        for p in "$repo/port/patches/cores/$n"/*.patch; do
            [ -e "$p" ] || continue
            GIT_CEILING_DIRECTORIES=$stage git -C "$stage/src" apply "$p" || { echo "$n: $(basename "$p") does not apply" >&2; exit 1; }
        done
        code='sdk=/work/graphics-config/output/host t=$sdk/bin/aarch64-buildroot-linux-gnu-
export CC=${t}gcc CXX=${t}g++ AR=${t}ar LD=${t}gcc STRIP=${t}strip CROSS_COMPILE=$t
export CFLAGS="-O2 -mcpu=cortex-a35 -fstack-protector-strong -ffile-prefix-map=/stage=.'"${CORE_DEBUG:+ -g}"'" CXXFLAGS="-O2 -mcpu=cortex-a35 -fstack-protector-strong -ffile-prefix-map=/stage=.'"${CORE_DEBUG:+ -g}"'"
export LDFLAGS="-Wl,-z,relro,-z,now"
export CCACHE_DISABLE=1 # the SDK toolchain file wraps ccache; its dir is read-only here
cd /stage/src
'"$(make_cmd "$n")"'
'"${CORE_DEBUG:+cp \"$so\" /stage/unstripped.so}"'
${t}strip --strip-unneeded '"$so"''
        podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
            --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev -v "$work:/work:ro,z" -v "$stage:/stage:rw,z" \
            "$(cat "$work/rootfs-container.iid")" sh -eu -c "$code" > "$area/logs/$n.log" 2>&1 ||
            { tail -20 "$area/logs/$n.log"; echo "$n: build failed (log $area/logs/$n.log)" >&2; exit 1; }
        b=${so##*/}
        if [ -n "${CORE_DEBUG:-}" ]; then # gdb symbols for a core dump; never shipped
            mkdir -p "$area/debug"; cp "$stage/unstripped.so" "$area/debug/$b"
            out=$area/debug/stripped; mkdir -p "$out"
        fi
        cp "$stage/src/$so" "$out/$b"
        if [ "$n" = ppsspp ]; then # M8: what the libretro core reads from system/PPSSPP
            rm -rf "$out/ppsspp-assets"; mkdir -p "$out/ppsspp-assets"
            (cd "$stage/src/assets" && cp -r --parents flash0/font ppge_atlas.zim ppge_atlas.meta \
                compat.ini knownfuncs.ini langregion.ini "$out/ppsspp-assets/")
        fi
        [ "$n" != freej2me ] || cp "$stage/src/build/freej2me_plus-lr.jar" "$out/"
        rm -rf "$stage"
        check_symbols "$out/$b" || exit 1
        echo "$n built $(sha256sum "$out/$b" | cut -c1-16) $(du -h "$out/$b" | cut -f1)"
    done
    (cd "$out" && sha256sum ./*.so > SHA256SUMS) ;;
*) sed -n '3,14p' "$0"; exit 2 ;;
esac
