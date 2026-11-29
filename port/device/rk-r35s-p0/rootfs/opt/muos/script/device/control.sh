#!/bin/sh
# SPDX-License-Identifier: MIT
# Port adapter for upstream script/device/control.sh, which upstream's
# mux/extract.sh runs after a Core Management download (and fails the task
# when it fails): link the new core in (muos-cores refresh, the manifest)
# and run the control scripts the port has (RetroArch's, once its data is
# installed).
/usr/libexec/muos-cores refresh > /dev/null 2>&1
if [ -f /opt/muos/share/emulator/retroarch/retroarch.default.cfg ]; then
	/opt/muos/script/control/retroarch.sh "$@" > /dev/null 2>&1
fi
exit 0
