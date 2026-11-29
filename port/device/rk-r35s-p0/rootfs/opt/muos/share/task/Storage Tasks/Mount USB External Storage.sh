#!/bin/sh
# HELP: Mount the USB storage connected to the USB port (exFAT, FAT32 or ext4) at /mnt/usb
# ICON: storage
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M15): upstream's Storage Tasks entry for the port's
# storage.sh (USB storage; plugging it in mounts it by itself too).

. /opt/muos/script/var/ui.sh

TASK_BEGIN "mount_usb_external_storage" "Mount USB External Storage"
if /opt/muos/script/device/storage.sh usb mount; then
	sync
	TASK_COMPLETE "USB External Storage mounted"
	exit 0
fi
exit 1
