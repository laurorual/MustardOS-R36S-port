#!/bin/sh
# HELP: Download MustardOS's MIDI soundfonts (about 128 MB) to MUOS/soundfont on the card (needs Wi-Fi), for MIDI music in games and the menu. Your own soundfonts there stay.
# ICON: download
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M17, decisions 55-56): installs an upstream application
# from MustardOS/internal (muos-extra; the name is this file's, after
# "Install ").

. /opt/muos/script/var/base.sh
. /opt/muos/script/var/ui.sh
T() {
	t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
		"/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
	printf '%s' "${t:-$1}"
}
NAME=$(basename "$0" .sh)
NAME=${NAME#Install }
TASK_BEGIN "install_extra" "$(T "Install $NAME")"
TASK_STATUS "$(T 'Downloading')"
TASK_DETAIL "$(T 'Keep Wi-Fi on until it finishes')"
TASK_PROGRESS 0 1
/usr/libexec/muos-extra install "$NAME" 2> /run/muos/extra-install.err | while read -r _ n m; do
	TASK_PROGRESS "$n" "$m"
done
if [ "$(/usr/libexec/muos-extra status "$NAME")" != installed ]; then
	TASK_ERROR "extra_failed" "$(T 'Could not be installed') ($(tail -n 1 /run/muos/extra-install.err 2>/dev/null | sed 's/^muos-extra: //'))"
	exit 1
fi
TASK_COMPLETE "$(T 'Installed: open it from Applications')"
exit 0
