#!/bin/sh
# SPDX-License-Identifier: MIT
# M24 (decision 80) developer tool (never shipped): p3 MUOS/init/52-pf-mesa.sh
# for the 5.10 Panfrost trial kernel (release *-pf, build-kernel-510.sh
# K510_VARIANT=panfrost). Its kbase is off, so libmali cannot run: the
# frontend (a p3 copy of muos-frontend bound over the p2 one) and every
# program it starts get Mesa (build-mesa-panfrost.sh, p3 MUOS/kernel/mesa)
# by LD_LIBRARY_PATH, its DRI drivers and the Panfrost Vulkan ICD. Runs in
# S98 (user init) before S99 starts the UI; nothing on other kernels.
#   install (host): device.sh push port/scripts/t2-panfrost-init.sh /run &&
#     device.sh run 'cp /run/t2-panfrost-init.sh /userdata/MUOS/init/52-pf-mesa.sh'
case $(uname -r) in *-pf) ;; *) exit 0 ;; esac
m=/userdata/MUOS/kernel/mesa/usr
[ -d $m/lib/dri ] || exit 0
f=/run/muos/muos-frontend.pf icd=/run/muos/panfrost_icd.json
# Mesa's ICD names /usr/lib (its build prefix); point it at the p3 copy.
printf '{"file_format_version":"1.0.0","ICD":{"library_path":"%s","api_version":"1.0.274"}}\n' \
    $m/lib/libvulkan_panfrost.so > $icd
{
    echo '#!/bin/sh'
    echo "export LD_LIBRARY_PATH=$m/lib LIBGL_DRIVERS_PATH=$m/lib/dri GBM_DRIVERS_PATH=$m/lib/dri"
    echo "export VK_ICD_FILENAMES=$icd PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1"
    tail -n +2 /usr/libexec/muos-frontend
} > $f
chmod 755 $f
mountpoint -q /usr/libexec/muos-frontend || mount --bind $f /usr/libexec/muos-frontend
echo "$(date '+%F %T') pf: frontend with Mesa from $m" >> /userdata/MUOS/log/trial-kmods.log
