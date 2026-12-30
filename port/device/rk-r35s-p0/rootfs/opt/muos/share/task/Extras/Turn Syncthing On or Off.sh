#!/bin/sh
# HELP: Syncthing copies saves and other folders between your devices by itself. Turning it on downloads it once (about 12 MB, needs Wi-Fi).
# ICON: network
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M25, decision 120): Syncthing left MustardOS in
# 2612; web/service.sh starts it, the settings of 2606 stay.

. /opt/muos/script/var/config.sh
. /opt/muos/script/var/ui.sh
T() {
	t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
		"/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
	printf '%s' "${t:-$1}"
}
TASK_BEGIN "syncthing_toggle" "Syncthing"
if [ "$(GET_VAR "config" "web/syncthing")" = 1 ]; then
	SET_VAR "config" "web/syncthing" 0
	/opt/muos/script/web/service.sh apply syncthing
	TASK_COMPLETE "$(T 'Syncthing is now off')"
	exit 0
fi
TASK_STATUS "$(T 'Downloading')"
TASK_DETAIL "$(T 'Keep Wi-Fi on until it finishes')"
if ! /usr/libexec/muos-syncthing install 2> /run/muos/extra-install.err; then
	TASK_ERROR "syncthing_failed" "$(T 'Could not be installed') ($(tail -n 1 /run/muos/extra-install.err | sed 's/^muos-syncthing: //'))"
	exit 1
fi
SET_VAR "config" "web/syncthing" 1
/opt/muos/script/web/service.sh apply syncthing
PORT=$(GET_VAR "config" "web/syncthing_port")
IP=$(cat /run/muos/network/address 2>/dev/null || cat /run/muos/network/ether-address 2>/dev/null)
TASK_DETAIL "http://${IP:-muos.local}:${PORT:-7070}"
TASK_COMPLETE "$(T 'Syncthing is now on')"
exit 0
