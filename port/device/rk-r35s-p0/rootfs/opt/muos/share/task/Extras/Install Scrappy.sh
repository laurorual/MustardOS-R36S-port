#!/bin/sh
# HELP: Download Scrappy (about 55 MB, from its GitHub releases) to the card (needs Wi-Fi). It then opens from Applications, where it scrapes box art for your games.
# ICON: download
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (v1.2.0.1): Scrappy, the artwork scraper, from its project's
# pinned release (muos-scrappy install); Applications -> Scrappy opens this
# task while it is missing.

. /opt/muos/script/var/base.sh
. /opt/muos/script/var/ui.sh
T() {
	t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
		"/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
	printf '%s' "${t:-$1}"
}
TASK_BEGIN "install_scrappy" "$(T 'Install Scrappy')"
TASK_STATUS "$(T 'Downloading')"
TASK_DETAIL "$(T 'Keep Wi-Fi on until it finishes')"
TASK_PROGRESS 0 4
/usr/libexec/muos-scrappy install 2> /run/muos/scrappy-install.err | while read -r _ n m; do
	TASK_PROGRESS "$n" "$m"
done
if [ "$(/usr/libexec/muos-scrappy status)" != installed ]; then
	TASK_ERROR "extra_failed" "$(T 'Could not be installed') ($(tail -n 1 /run/muos/scrappy-install.err 2>/dev/null | sed 's/^muos-scrappy: //'))"
	exit 1
fi
TASK_COMPLETE "$(T 'Installed: open it from Applications')"
exit 0
