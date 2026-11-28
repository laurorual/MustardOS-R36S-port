#!/bin/sh
# HELP: Reinstall PortMaster (needs Wi-Fi, or muos.portmaster.zip in MUOS/update). Your ports and their saves stay.
# ICON: sdcard
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M14): upstream's Restore PortMaster for the port's
# install path (muos-portmaster install: the pinned release over Wi-Fi or
# MUOS/update/muos.portmaster.zip). The old MUOS/PortMaster is set aside
# and comes back if the install fails; its runtimes (libs/) move into the
# new one. Ports (/mnt/mmc/ports, ROMS/Ports) are not touched. Fixes a
# PortMaster that lost its port list ("Unable to find a source").

. /opt/muos/script/var/base.sh
. /opt/muos/script/var/ui.sh
# T TEXT: TEXT in the menu's language (/usr/share/muos-r35s/task-text)
T() {
	t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
		"/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
	printf '%s' "${t:-$1}"
}

PM=/mnt/mmc/MUOS/PortMaster
OLD=/mnt/mmc/MUOS/PortMaster.restore

TASK_BEGIN "restore_portmaster" "$(T 'Restore PortMaster')"
TASK_STATUS "$(T 'Downloading PortMaster (about 25 MB)')"
TASK_DETAIL "$(T 'Needs Wi-Fi, or muos.portmaster.zip in MUOS/update')"
TASK_PROGRESS 0 4
rm -rf "$OLD"
[ ! -d "$PM" ] || mv "$PM" "$OLD"
/usr/libexec/muos-portmaster install 2> /run/muos/portmaster-install.err | while read -r _ n m; do
	TASK_PROGRESS "$n" "$m"
done
if [ "$(/usr/libexec/muos-portmaster status)" = missing ]; then
	rm -rf "$PM"
	[ ! -d "$OLD" ] || mv "$OLD" "$PM"
	sync
	TASK_ERROR "portmaster_failed" "$(T 'PortMaster could not be installed') ($(tail -n 1 /run/muos/portmaster-install.err 2>/dev/null | sed 's/^muos-portmaster: //'))"
	exit 1
fi
if [ -d "$OLD/libs" ]; then
	rm -rf "$PM/libs"
	mv "$OLD/libs" "$PM/libs"
fi
rm -rf "$OLD"
sync
TASK_STATUS "$(T 'PortMaster restored')"
TASK_DETAIL ""
TASK_PROGRESS 4 4
TASK_COMPLETE "$(T 'PortMaster restored')"

exit 0
