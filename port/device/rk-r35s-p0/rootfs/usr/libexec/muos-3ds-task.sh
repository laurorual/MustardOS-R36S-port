#!/bin/sh
# SPDX-License-Identifier: MIT
# Decision 107: installs Pocket Native and builds a 3DS game on the frontend's
# progress screen (task autorun) when a game of ROMS/3DS that isn't ready is
# opened (muos-frontend; /run/muos/3ds-content = its launch record), then
# opens the game. Not a Task Toolkit entry.

. /opt/muos/script/var/base.sh
. /opt/muos/script/var/ui.sh
# T TEXT: TEXT in the menu's language (/usr/share/muos-r35s/task-text)
T() {
	t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
		"/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
	printf '%s' "${t:-$1}"
}
rec=/run/muos/3ds-content err=/run/muos/3ds-task.err
{
	read -r name; read -r _; read -r _; read -r _; read -r _
	read -r _; read -r d1; read -r d2; read -r file
} < "$rec"
rom=$d1$d2/$file
state() { /usr/libexec/muos-3ds status "$rom"; }
fail() {
	why=$(tail -n 1 "$err" 2>/dev/null | sed 's/^muos-3ds: //')
	case $why in
		'space '*) why="$(T 'Not enough free space on the card. Free up at least:') ${why#space } MB" ;;
		*) why=$(T "$why") ;;
	esac
	# the screen cuts the error's own line: the reason goes below it
	TASK_DETAIL "$why"
	TASK_ERROR "3ds_failed" "$1"
	exit 1
}

TASK_BEGIN "prepare_3ds" "$(T 'Preparing the 3DS game')"
if [ "$(state)" = install ]; then
	TASK_STATUS "$(T 'Downloading Pocket Native (about 35 MB)')"
	TASK_DETAIL "$(T 'Only the first time. Needs Wi-Fi')"
	TASK_PROGRESS 0 4
	/usr/libexec/muos-3ds install 2> "$err" | while read -r _ n m; do
		TASK_PROGRESS "$n" "$m"
	done
	[ "$(state)" != install ] || fail "$(T 'Pocket Native could not be installed')"
fi
if [ "$(state)" = build ]; then
	TASK_DETAIL "$name"
	/usr/libexec/muos-3ds build "$rom" 2> "$err" | {
		was=
		while read -r k v; do
			case $k in
				step)
					[ "$v" = "$was" ] || TASK_STATUS "$(T "$v")"
					was=$v
					;;
				progress) TASK_PROGRESS "${v% *}" "${v#* }" ;;
			esac
		done
	}
	[ "$(state)" = ready ] || fail "$(T 'The game could not be prepared')"
fi
TASK_COMPLETE "$(T 'Ready: the game opens now')"
# the menu's own hand-over: its launch record, then a safe quit of the menu
mv "$rec" /run/muos/content
echo performance > /run/muos/governor
echo explore > /run/muos/action
setsid sh -c 'sleep 1.5; killall -TERM muxfrontend' > /dev/null 2>&1 < /dev/null &
exit 0
