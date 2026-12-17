#!/bin/sh
# SPDX-License-Identifier: MIT
# M24 (decision 80) developer tool (never shipped): p3 MUOS/init/52-pf-mesa.sh
# for the 5.10 Panfrost trial kernel (release *-pf, build-kernel-510.sh
# K510_VARIANT=panfrost). Its kbase is off, so libmali cannot run: every
# program must get Mesa (build-mesa-panfrost.sh, p3 MUOS/kernel/mesa)
# instead. The frontend resets LD_LIBRARY_PATH and some children run with
# it unset, and the kernel has no overlayfs, so /usr/lib itself is
# replaced: a tmpfs farm of symlinks to every entry of the original
# /usr/lib (bound at /run/muos/usrlib) in which the GL names (libEGL,
# libGLESv2, libgbm, libglapi, libGLESv1_CM, libvulkan_panfrost, dri/)
# point at Mesa and libmali.so* at its shim (build-mesa-panfrost.sh),
# bound over /usr/lib. The Vulkan ICD folder gets only
# Mesa's Panfrost ICD (mali.json hidden). /usr/lib32 (armhf GLES ports)
# keeps libmali and fails on this kernel. Runs in S98 (user init) before
# S99 starts the UI; nothing on other kernels. PanVK on Bifrost also needs
# PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1 in the program's environment.
#   install (host): device.sh push port/scripts/t2-panfrost-init.sh /run &&
#     device.sh run 'cp /run/t2-panfrost-init.sh /userdata/MUOS/init/52-pf-mesa.sh'
case $(uname -r) in *-pf) ;; *) exit 0 ;; esac
m=/userdata/MUOS/kernel/mesa/usr
[ -d $m/lib/dri ] || exit 0
mountpoint -q /usr/lib && exit 0
log=/userdata/MUOS/log/trial-kmods.log
orig=/run/muos/usrlib farm=/run/muos/pflib icd=/run/muos/pf-icd
mkdir -p $orig $farm $icd
mount --bind /usr/lib $orig
mount -t tmpfs -o mode=755 pflib $farm
for e in "$orig"/* "$orig"/.[!.]*; do
    [ -e "$e" ] || [ -L "$e" ] || continue
    ln -s "$e" "$farm/${e##*/}"
done
rm -f "$farm"/libEGL.so* "$farm"/libGLESv2.so* "$farm"/libGLESv1_CM.so* "$farm"/libgbm.so* \
    "$farm"/libglapi.so* "$farm"/libmali.so* "$farm"/libMali.so
for e in "$m"/lib/*.so* "$m"/lib/dri; do
    ln -sfn "$e" "$farm/${e##*/}"
done
ln -s "$m"/lib/libmali.so.1 "$farm"/libmali.so
ln -s "$m"/lib/libmali.so.1 "$farm"/libMali.so
mount -o remount,ro $farm
cp "$m"/share/vulkan/icd.d/panfrost_icd.*.json $icd/
mount --bind $icd /usr/share/vulkan/icd.d
mount --bind $farm /usr/lib
echo "$(date '+%F %T') pf: /usr/lib with Mesa from $m ($(readlink /usr/lib/libEGL.so.1))" >> $log
