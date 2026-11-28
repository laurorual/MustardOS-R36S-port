#!/bin/sh
# NEVER_CANCEL: 1
# SPDX-License-Identifier: GPL-3.0-only
# muOS R35S port (M15): script/system/prepare.sh after MustardOS internal
# (550cc58f) system/prepare.sh (Storage space -> X: prepare a card or USB
# storage). The disk is found by its controller (slot 2: ff380000.dwmmc)
# or its bus (USB) through the port's storage.sh, never by a fixed name:
# the kernel numbers cards in detection order. The card in slot 1 (the
# system, muos-boot-disk) is always refused.
#   prepare.sh sdcard|usb vfat|exfat|ext4

. /opt/muos/script/var/base.sh
. /opt/muos/script/var/config.sh
. /opt/muos/script/var/log.sh
. /opt/muos/script/var/ui.sh

ALL_DONE() {
	TASK_COMPLETE "$2"
	exit "$1"
}
REFUSE() {
	TASK_ERROR "$1" "$2"
	ALL_DONE 1 "Nothing was changed"
}
ABANDON() {
	TASK_ERROR "$1" "$2"
	ALL_DONE 1 "The storage is now empty and needs preparing again"
}

STORAGE=${1:-}
FSTYPE=${2:-}
case "$STORAGE" in
	sdcard | usb) ;;
	*) REFUSE "protected_storage" "$(printf "'%s' cannot be prepared" "$STORAGE")" ;;
esac
case "$FSTYPE" in
	vfat) MKFS="mkfs.vfat -F 32 -n" PART_TYPE=c ;;
	exfat) MKFS="mkfs.exfat -L" PART_TYPE=7 ;;
	ext4) MKFS="mkfs.ext4 -q -F -L" PART_TYPE=83 ;;
	*) REFUSE "bad_arguments" "Usage: prepare.sh <sdcard|usb> <vfat|exfat|ext4>" ;;
esac

ST=/opt/muos/script/device/storage.sh
DEV=$("$ST" "$STORAGE" disk) || REFUSE "no_device" "No storage is connected there"
[ -b "/dev/$DEV" ] || REFUSE "no_device" "$(printf "/dev/%s is not a block device" "$DEV")"
SYS=$(/usr/libexec/muos-boot-disk 2>/dev/null)
[ -n "$SYS" ] || REFUSE "system_storage" "The system card could not be identified"
[ "/dev/$DEV" != "$SYS" ] || REFUSE "system_storage" "That storage is in use by the system"
# a partition used elsewhere (MUOS folders bound from it) is in use
awk -v d="/dev/${DEV}" -v m="/mnt/${STORAGE}" 'index($1, d) == 1 && $2 != m { f = 1 } END { exit !f }' /proc/mounts &&
	REFUSE "system_storage" "That storage is in use by the system"
case "$DEV" in mmcblk*) PART=/dev/${DEV}p1 ;; *) PART=/dev/${DEV}1 ;; esac
case "$STORAGE" in sdcard) LABEL=SDCARD ;; usb) LABEL=USB ;; esac

LOG_INFO "$0" 0 "PREPARE STORAGE" "Preparing $STORAGE (/dev/$DEV) as $FSTYPE"
TASK_STATUS "Unmounting Storage"
TASK_PROGRESS 10 100
"$ST" "$STORAGE" down
awk -v d="/dev/$DEV" 'index($1, d) == 1 {print $2}' /proc/mounts | while IFS= read -r OPEN; do
	umount "$OPEN" 2>/dev/null || umount -l "$OPEN" 2>/dev/null
done

TASK_STATUS "Writing Partition Table"
TASK_PROGRESS 35 100
printf 'label: dos\n,,%s\n' "$PART_TYPE" | sfdisk --quiet --wipe always --wipe-partitions always "/dev/$DEV" ||
	ABANDON "partition_failed" "Could not write a new partition table"
sync
n=0
while [ "$n" -lt 10 ] && [ ! -b "$PART" ]; do sleep 0.5; n=$((n + 1)); done
[ -b "$PART" ] || ABANDON "partition_failed" "$(printf "%s did not appear" "$PART")"

TASK_STATUS "Formatting Storage"
TASK_DETAIL "$FSTYPE"
TASK_PROGRESS 65 100
# shellcheck disable=SC2086 # MKFS is the command and its options
$MKFS "$LABEL" "$PART" > /dev/null 2>&1 || ABANDON "format_failed" "$(printf "Could not format as %s" "$FSTYPE")"

TASK_STATUS "Mounting Storage"
TASK_PROGRESS 85 100
SET_VAR "device" "storage/$STORAGE/type" "$FSTYPE"
"$ST" "$STORAGE" mount || ALL_DONE 1 "$(printf "Formatted, but %s could not be mounted" "$STORAGE")"
sync
LOG_INFO "$0" 0 "PREPARE STORAGE" "Prepared $STORAGE as $FSTYPE"
TASK_PROGRESS 100 100
ALL_DONE 0 "Completed"
