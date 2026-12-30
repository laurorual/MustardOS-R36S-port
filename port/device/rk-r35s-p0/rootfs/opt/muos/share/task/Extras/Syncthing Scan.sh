#!/bin/sh
# HELP: Look for changes in all Syncthing folders now.
# ICON: network
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M25, decision 120): 2606's "Manual Syncthing Scan".

. /opt/muos/script/var/config.sh
. /opt/muos/script/var/ui.sh
T() {
	t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
		"/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
	printf '%s' "${t:-$1}"
}
TASK_BEGIN "syncthing_scan" "$(T 'Syncthing Scan')"
KEY=$(sed -n 's:.*<apikey>\([^<]*\)</apikey>.*:\1:p' "$MUOS_STORE_DIR/syncthing/config.xml" 2>/dev/null)
PORT=$(GET_VAR "config" "web/syncthing_port")
URL="http://localhost:${PORT:-7070}/rest"
if [ "$(GET_VAR "config" "web/syncthing")" != 1 ] || [ -z "$KEY" ] ||
	! curl -s -m 10 -o /dev/null -H "X-API-Key: $KEY" "$URL/system/ping"; then
	TASK_ERROR "syncthing_off" "$(T 'Syncthing is not running')"
	exit 1
fi
curl -s -m 60 -X POST -H "X-API-Key: $KEY" "$URL/db/scan" > /dev/null 2>&1
TASK_COMPLETE "$(T 'Done')"
exit 0
