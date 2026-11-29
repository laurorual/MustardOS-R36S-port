#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# muOS R35S port: script/mux/screenshot.sh, after MustardOS internal
# (550cc58f). The panel is a KMS plane that /dev/fb0 does not show. M15:
# muos-kmsgrab reads the plane's framebuffer itself, so games, standalone
# emulators, ports and applications are captured too (X+L2+R2); the menu
# and a failed grab go to the frontend (frontend patch 0007 serves the
# request on every output), as before M15.
#   screenshot.sh [FILE]   default MUOS/screenshot/muOS_<date>_<n>.png

. /opt/muos/script/var/display.sh

SS_LOCK="$MUOS_RUN_DIR/screenshot.lock"
mkdir "$SS_LOCK" 2>/dev/null || {
	# a lock left by a killed capture is older than the 8 s wait below
	[ -n "$(find "$SS_LOCK" -maxdepth 0 -mmin +1 2>/dev/null)" ] || exit 0
}
trap 'rmdir "$SS_LOCK" 2>/dev/null' EXIT
trap 'exit 1' HUP INT TERM

BASE_DIR="$MUOS_STORE_DIR/screenshot"
mkdir -p "$BASE_DIR"
SS_FILE=$1
# a given path is replaced (the wait below takes any non-empty file)
[ -z "$SS_FILE" ] || rm -f "$SS_FILE"
if [ -z "$SS_FILE" ]; then
	CURRENT_DATE="$(date +"%Y%m%d_%H%M")"
	INDEX=0
	while [ -f "${BASE_DIR}/muOS_${CURRENT_DATE}_${INDEX}.png" ]; do INDEX=$((INDEX + 1)); done
	SS_FILE="${BASE_DIR}/muOS_${CURRENT_DATE}_${INDEX}.png"
fi

LOG_INFO "$0" 0 "SCREENSHOT" "Capturing screenshot"
# the menu keeps its own capture (it flashes the screen as confirmation);
# anything else on screen is grabbed from KMS, a short backlight dip confirms
# (M16 T3: muxretro is a game, not the menu: it took the frontend path and
# never dipped the backlight)
case "$(GET_VAR "system" "foreground_process" 2>/dev/null)" in
	"" | muxfrontend | muxlaunch | muxplore) KMS=0 ;;
	*) KMS=1 ;;
esac
if [ "$KMS" = 1 ] && /usr/bin/muos-kmsgrab "$SS_FILE" 2>/dev/null && [ -s "$SS_FILE" ]; then
	BL=/sys/class/backlight/backlight/brightness
	# T3 round 2: a camera shutter: black at once, then a quick fade back
	# (~0.3 s in all; eased, the last steps the largest)
	if LEVEL=$(cat "$BL" 2>/dev/null) && [ "$LEVEL" -gt 0 ] 2>/dev/null; then
		echo 0 >"$BL"
		sleep 0.08
		for STEP in 1 2 3 4 5 6; do
			echo $((LEVEL * STEP * STEP / 36)) >"$BL"
			sleep 0.035
		done
		echo "$LEVEL" >"$BL"
	fi
	LOG_SUCCESS "$0" 0 "SCREENSHOT" "$(printf "Screenshot saved: '%s'" "$SS_FILE")"
	printf '%s\n' "$SS_FILE"
	exit 0
fi
SS_REQUEST="$MUOS_RUN_DIR/screenshot_request"
rm -f "$SS_REQUEST" "$SS_REQUEST.$$"
printf '%s\n' "$SS_FILE" >"$SS_REQUEST.$$" && mv -f "$SS_REQUEST.$$" "$SS_REQUEST"

# The frontend polls every 32 ms while it draws; an idle screen still ticks.
SS_WAIT=0
while [ "$SS_WAIT" -lt 80 ]; do
	[ -s "$SS_FILE" ] && break
	sleep 0.1
	SS_WAIT=$((SS_WAIT + 1))
done
rm -f "$SS_REQUEST"

if [ -s "$SS_FILE" ]; then
	RUMBLE "$(GET_VAR "device" "board/rumble")" 0.3
	LOG_SUCCESS "$0" 0 "SCREENSHOT" "$(printf "Screenshot saved: '%s'" "$SS_FILE")"
	printf '%s\n' "$SS_FILE"
else
	LOG_ERROR "$0" 0 "SCREENSHOT" "Screenshot capture failed"
	exit 1
fi
