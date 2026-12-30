#!/bin/sh
# SPDX-License-Identifier: MIT
# M19 developer tool (never shipped): modules for a trial kernel whose
# /lib/modules/<release> is not on the read-only p2 (the 5.10 candidates).
# Installed as p3 MUOS/hook/startup/00-trial-kmods.sh and run by S98 (user init,
# settings/advanced/user_init = 1) before zz-trial-guard.sh. When the
# running kernel has no module folder on p2 but p3 has
# MUOS/kernel/lib/modules/<release>, that folder is bind-mounted over
# /lib/modules and the bench Wi-Fi driver loaded (the network worker
# starts it before user init, without a driver). If p3 also has
# MUOS/kernel/lib/libmali.so (a Mali userspace matching the trial kernel's
# kbase, e.g. g24p0 for 5.10's g29p1), it is bind-mounted over the image's
# r13p0 libmali before the UI starts (S99); MUOS/kernel/lib32/libmali.so.1
# (the armhf g29p1 GLES build, 32-bit ports) likewise over /usr/lib32's.
# On the 4.4 kernel it does nothing. Log: MUOS/log/trial-kmods.log
#
#   install (host): device.sh push port/scripts/trial-kmods.sh /run &&
#     device.sh run 'cp /run/trial-kmods.sh /userdata/MUOS/hook/startup/00-trial-kmods.sh'
r=$(uname -r) src=/userdata/MUOS/kernel/lib/modules log=/userdata/MUOS/log/trial-kmods.log
[ ! -d "/lib/modules/$r" ] && [ -d "$src/$r" ] || exit 0
{
    echo "$(date '+%F %T') kernel $r: modules from p3"
    mount --bind "$src" /lib/modules && echo "bound $src"
    modprobe 8821cu && echo "8821cu loaded"
    m=/userdata/MUOS/kernel/lib/libmali.so
    [ ! -f "$m" ] || { mount --bind "$m" /usr/lib/libmali-bifrost-g31-rxp0-gbm.so && echo "libmali from p3: $(sha256sum "$m" | cut -c1-12)"; }
    m=/userdata/MUOS/kernel/lib32/libmali.so.1
    [ ! -f "$m" ] || { mount --bind "$m" /usr/lib32/libmali.so.1 && echo "lib32 libmali from p3: $(sha256sum "$m" | cut -c1-12)"; }
    lsmod | head -n 20
} >> "$log" 2>&1
exit 0
