#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# muOS R35S port (M20, decision 62): script/mux/resume.sh after MustardOS
# internal (550cc58f). Startup = Last Game / Resume Game (General Settings)
# relaunches the last content at boot: config/boot/last_play names its
# record, which goes to ROM_GO (/run/muos/content) with the content's
# governor/controller/RetroArch/filter/shader requests. RetroArch Network
# Wait (Advanced Settings, settings/advanced/retrowait) first waits up to
# 60 s for the network and 6 tries for the internet; START goes on, SELECT
# goes to the main menu (share/hotkey/retrowait.json -> muos-hotkey ->
# run/net_start). Port differences: called by the port's frontend loop
# (muos-frontend) before its first screen, exit 0 = content queued; the
# content settings are copied here (upstream's var/storage.sh is not in
# the port).
[ -n "$MUOS_RUNTIME_LOADED" ] || . /opt/muos/script/var/runtime.sh
. /opt/muos/script/var/boot.sh

NET_STATE=$(GET_VAR "device" "network/state")
RETROWAIT=$(GET_VAR "config" "settings/advanced/retrowait")
HAS_NETWORK=$(GET_VAR "device" "board/network")
NET_START="$MUOS_RUN_DIR/net_start"
LAST_PLAY_FILE="/opt/muos/config/boot/last_play"
NET_WAIT_MAX=60
PING_WAIT_MAX=6
GO_LAST_BOOT=1

NET_CHOICE() { # 0 = the user chose (GO_LAST_BOOT set)
	[ -r "$NET_START" ] || return 1
	case "$(head -n1 "$NET_START")" in
		ignore)
			rm -f "$NET_START"
			LOG_SUCCESS "$0" 0 "FRONTEND" "Ignoring network connection"
			SHOW_MESSAGE 100 "Ignoring network connection... Booting content!"
			GO_LAST_BOOT=1
			;;
		menu)
			rm -f "$NET_START"
			LOG_SUCCESS "$0" 0 "FRONTEND" "Booting to main menu"
			SHOW_MESSAGE 100 "Booting to main menu!"
			GO_LAST_BOOT=0
			;;
		*) return 1 ;;
	esac
}

WAIT_FOR_NETWORK() {
	rm -f "$NET_START"
	n=0
	while [ "$n" -lt "$NET_WAIT_MAX" ]; do
		SHOW_MESSAGE 0 "$(printf "Waiting for network to connect... (%s/%s)\n\nPress START to continue loading\nPress SELECT to go to main menu" "$n" "$NET_WAIT_MAX")"
		if [ -r "$NET_STATE" ] && [ "$(head -n1 "$NET_STATE")" = up ]; then
			LOG_SUCCESS "$0" 0 "FRONTEND" "Network connected"
			SHOW_MESSAGE 35 "Network connected"
			p=0
			while ! ping -c 1 -W 5 8.8.8.8 >/dev/null 2>&1; do
				p=$((p + 1))
				SHOW_MESSAGE 70 "$(printf "Verifying connectivity... (%s/%s)" "$p" "$PING_WAIT_MAX")"
				if [ "$p" -ge "$PING_WAIT_MAX" ]; then
					LOG_WARN "$0" 0 "FRONTEND" "Connectivity check timed out; continuing"
					SHOW_MESSAGE 100 "Connectivity check timed out... Booting content!"
					return 0
				fi
				NET_CHOICE && return 0
				sleep 1
			done
			LOG_SUCCESS "$0" 0 "FRONTEND" "Connectivity verified"
			SHOW_MESSAGE 100 "Connectivity verified! Booting content!"
			return 0
		fi
		NET_CHOICE && return 0
		n=$((n + 1))
		sleep 1
	done
	LOG_WARN "$0" 0 "FRONTEND" "Network wait timed out; continuing"
	SHOW_MESSAGE 100 "Network wait timed out... Booting content!"
}

COPY_PICK() { # TARGET FILE... : the first non-empty FILE
	t=$1; shift
	for f in "$@"; do [ -s "$f" ] && { cat "$f" >"$t"; return 0; }; done
	return 0
}

if IN_SAFE_MODE 2>/dev/null; then exit 1; fi
LAST_PLAY=$(head -n1 "$LAST_PLAY_FILE" 2>/dev/null)
if [ -z "$LAST_PLAY" ] || [ ! -r "$LAST_PLAY" ]; then
	LOG_WARN "$0" 0 "FRONTEND" "No valid last launched content found"
	exit 1
fi

LOG_INFO "$0" 0 "FRONTEND" "Checking for network and retrowait"
if [ "$RETROWAIT" = 1 ] && [ "$HAS_NETWORK" = 1 ]; then
	WAIT_FOR_NETWORK
	sleep 1
	MESSAGE stop
fi
[ "$GO_LAST_BOOT" = 1 ] || exit 1

LOG_INFO "$0" 0 "FRONTEND" "Booting to last launched content"
cat "$LAST_PLAY" >"$ROM_GO"
# 2612 Release 2: Last Game with Launch Swap on "always fresh" (3) starts fresh
if [ "$(GET_VAR "config" "settings/general/startup")" = last ] && [ "$(GET_VAR "config" "visual/launch_swap")" = 3 ]; then
	LOG_INFO "$0" 0 "FRONTEND" "Starting last content fresh"
	printf 1 >/tmp/ra_no_load
fi
b=$(basename "$LAST_PLAY" .cfg) d=$(dirname "$LAST_PLAY")
COPY_PICK "$GOV_GO" "$d/$b.gov" "$d/core.gov"
COPY_PICK "$CON_GO" "$d/$b.con" "$d/core.con"
COPY_PICK "$RAC_GO" "$d/$b.rac" "$d/core.rac"
COPY_PICK "$FLT_GO" "$d/$b.flt" "$d/core.flt"
COPY_PICK "$SHD_GO" "$d/$b.shd" "$d/core.shd"
exit 0
