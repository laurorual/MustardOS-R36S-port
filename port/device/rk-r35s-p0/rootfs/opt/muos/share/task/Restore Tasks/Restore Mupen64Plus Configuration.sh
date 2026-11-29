#!/bin/sh
# HELP: Restore the emulator's default settings and controls. Saves and save states stay.
# ICON: retroarch
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M14): upstream's Restore Tasks entry for the port's
# standalone Mupen64Plus (muos-restore-config; the launcher copies the defaults
# again at the next start).

. /opt/muos/script/var/base.sh
. /opt/muos/script/var/ui.sh
# T TEXT: TEXT in the menu's language (/usr/share/muos-r35s/task-text)
T() {
	t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
		"/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
	printf '%s' "${t:-$1}"
}

TASK_BEGIN "restore_mupen64plus_configuration" "$(T 'Restore Mupen64Plus Configuration')"
/usr/libexec/muos-restore-config mupen64plus
TASK_COMPLETE "$(T 'Configuration restored')"

exit 0
