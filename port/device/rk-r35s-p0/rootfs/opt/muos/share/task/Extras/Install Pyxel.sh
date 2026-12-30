#!/bin/sh
# HELP: Download Pyxel (about 45 MB, from the Python Package Index) to the card (needs Wi-Fi). Its .pyxapp games then open from Explore Content.
# ICON: update
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M17): Pyxel for upstream's Pyxel system, as upstream's
# ext-pyxel.sh installs it (pip, --user), on p3 (muos-pyxel install).

. /opt/muos/script/var/base.sh
. /opt/muos/script/var/ui.sh
T() {
	t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
		"/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
	printf '%s' "${t:-$1}"
}
TASK_BEGIN "install_pyxel" "$(T "Install Pyxel")"
TASK_STATUS "$(T 'Downloading')"
TASK_DETAIL "$(T 'Keep Wi-Fi on until it finishes')"
TASK_PROGRESS 0 1
/usr/libexec/muos-pyxel install 2> /run/muos/extra-install.err
if [ "$(/usr/libexec/muos-pyxel status)" != installed ]; then
	TASK_ERROR "extra_failed" "$(T 'Could not be installed') ($(tail -n 1 /run/muos/extra-install.err 2>/dev/null))"
	exit 1
fi
TASK_PROGRESS 1 1
mkdir -p /mnt/mmc/ROMS/PYXEL
TASK_COMPLETE "$(T 'Installed: its games open from Explore Content') (ROMS/PYXEL)"
exit 0
