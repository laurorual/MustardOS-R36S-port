#!/bin/sh
# HELP: Eject the USB storage before you unplug it
# ICON: storage
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M15): upstream's Storage Tasks entry for the port's
# storage.sh (USB storage; plugging it in mounts it by itself too).

. /opt/muos/script/var/ui.sh

TASK_BEGIN "eject_usb_external_storage" "Eject USB External Storage"
if /opt/muos/script/device/storage.sh usb eject; then
	sync
	TASK_COMPLETE "USB External Storage ejected"
	exit 0
fi
exit 1
