#!/bin/sh
# HELP: With the headphones unplugged: learn again which way this console's headphone jack reads (use it when the speaker stays silent with nothing plugged in).
# ICON: diagnostic
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M22): the jack switch's wiring differs between consoles
# that share a model DTB; muos-headphone learns it at a model's first start
# (nothing plugged in). This learns it again, e.g. when headphones were in
# at that start. The R35S/R36S Panel 0 default needs none.

. /opt/muos/script/var/ui.sh
T() {
	t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
		"/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
	printf '%s' "${t:-$1}"
}

TASK_BEGIN "recheck_headphone_jack" "$(T 'Recheck Headphone Jack')"
case $(/usr/libexec/muos-model running 2>/dev/null) in
	'' | default | unknown)
		TASK_COMPLETE "$(T 'Not needed on this model')"
		exit 0
		;;
esac
TASK_PROGRESS 0 0
if /usr/libexec/muos-headphone calibrate >> /opt/muos/log/headphone.log 2>&1; then
	TASK_COMPLETE "$(T 'Headphone jack checked')"
	exit 0
fi
TASK_ERROR 1 "$(T 'Unplug the headphones and run it again')"
exit 1
