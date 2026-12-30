#!/bin/sh
# SPDX-License-Identifier: MIT
# HELP: Restores the default friendly name files that turn content file names into readable titles. Names you have changed by hand may be replaced.
# ICON: sdcard
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# The image has no upstream archive (muos.name.zip): the files come from
# share/info/name.

. /opt/muos/script/var/base.sh
. /opt/muos/script/var/ui.sh

TASK_BEGIN "restore_friendly_name_files" "Restore Friendly Name Files"
DEST="$MUOS_STORE_DIR/info/name"
mkdir -p "$DEST"
if cp -f "$MUOS_SHARE_DIR"/info/name/* "$DEST/" && sync; then
	TASK_COMPLETE "Friendly name files restored"
	exit 0
fi
TASK_ERROR "copy" "The files could not be copied to $DEST"
TASK_COMPLETE "Friendly name files not restored"
exit 1
