#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# muOS R35S port (M20, decision 59): init/S75bluetooth.sh after MustardOS
# internal (550cc58f). Upstream attaches the UART Bluetooth of its boards;
# here Bluetooth is the USB dongle's (RTL8821CU: btusb + btrtl, firmware
# rtl_bt/rtl8821c_fw.bin), which comes and goes with the dongle (the
# network worker's 20 s reset, a replug, suspend), so bluetoothd runs from
# boot and udev (93-muos-bluetooth.rules) calls `hotplug` when hci0 appears
# or leaves. State in /run/muos/bluetooth_state (ready | starting |
# unavailable), which the frontend's Bluetooth screens read.
# Pairings: bluetoothd keeps them in /var/lib/bluetooth (names with ':',
# which exFAT/FAT32 refuse): a folder on an ext4 games card, else a small
# ext4 image there (MUOS/port/bluetooth.img), both under MUOS/port.
#   S75bluetooth.sh start|stop|restart|hotplug
[ -n "$MUOS_RUNTIME_LOADED" ] || . /opt/muos/script/var/runtime.sh
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

BT_STATE="$MUOS_RUN_DIR/bluetooth_state"
BT_CONF="$MUOS_SHARE_DIR/conf/bluetooth.conf"
BT_DAEMON="/usr/libexec/bluetooth/bluetoothd"
BT_PID="$MUOS_RUN_DIR/bluetoothd.pid"
LIB=/var/lib/bluetooth STORE=/userdata/MUOS/port

SET_STATE() { printf '%s\n' "$1" >"$BT_STATE.tmp" && mv -f "$BT_STATE.tmp" "$BT_STATE"; }
HCI_UP() { [ -d /sys/class/bluetooth/hci0 ]; }
BLUETOOTHD_READY() { timeout 2 bluetoothctl show >/dev/null 2>&1; }
WAIT_FOR() { # FN TENTHS
	n=0
	while [ "$n" -lt "$2" ]; do "$1" && return 0; sleep 0.1; n=$((n + 1)); done
	return 1
}

# M21: S76 starts this in the background before S89 mounts the games card
# on /userdata; the store made then (MUOS/port/bluetooth.img in the root's
# empty /userdata, loop-mounted rw) kept p2 open for write, so S85 could not
# make the root read-only. Wait for the card (the boot does not wait).
# v1.3.1 T3: not only until p3 is mounted: on the first boot's Install
# restart S89 must unmount p3 to grow and format it, and the store mounted
# from it at that moment made the unmount fail (busy), so the install
# rolled back and the first boot came back. Wait for S91's ready file
# (p3 set up, after S89's install step).
USERDATA_UP() { [ -e /run/muos/runtime/ready ] && awk '$2 == "/userdata" { f = 1 } END { exit !f }' /proc/mounts; }
STORE_MOUNT() {
	grep -q " $LIB " /proc/mounts && return 0
	WAIT_FOR USERDATA_UP 3000 || return 1
	mkdir -p "$STORE" "$LIB" 2>/dev/null || return 1
	if [ "$(awk '$2 == "/userdata" {print $3; exit}' /proc/mounts)" = ext4 ]; then
		mkdir -p "$STORE/bluetooth" && mount --bind "$STORE/bluetooth" "$LIB"
	else
		img=$STORE/bluetooth.img
		if [ ! -s "$img" ]; then
			dd if=/dev/zero of="$img" bs=1M count=4 2>/dev/null && mke2fs -q -t ext4 -F "$img" || { rm -f "$img"; return 1; }
		fi
		mount -o loop,noatime "$img" "$LIB"
	fi
}

# boot's start and udev's hotplug both see hci0 appear: one READY at a
# time (two raced past bt_monitor.sh's pid check: two monitors)
READY() {
	mkdir "$MUOS_RUN_DIR/bt_ready.lock" 2>/dev/null || { LOG_INFO "$0" 0 "BLUETOOTH" "Adapter setup already running"; return 0; }
	READY_ONCE
	rc=$?
	rmdir "$MUOS_RUN_DIR/bt_ready.lock" 2>/dev/null
	return "$rc"
}
MONITOR_UP() { [ -s "$MUOS_RUN_DIR/bt_monitor.pid" ]; }

READY_ONCE() { # an adapter is there: power it, refresh the device list, monitor
	if ! WAIT_FOR BLUETOOTHD_READY 50; then
		LOG_WARN "$0" 0 "BLUETOOTH" "bluetoothd did not respond within timeout"
		SET_STATE unavailable
		return 1
	fi
	if ! timeout 5 bluetoothctl power on >/dev/null 2>&1; then
		LOG_WARN "$0" 0 "BLUETOOTH" "HCI device could not be powered"
		SET_STATE unavailable
		return 1
	fi
	/opt/muos/script/mux/bt_device.sh list
	/opt/muos/script/mux/bt_monitor.sh start
	WAIT_FOR MONITOR_UP 20 || :
	SET_STATE ready
	LOG_SUCCESS "$0" 0 "BLUETOOTH" "Bluetooth is ready"
}

DO_START() {
	if IN_SAFE_MODE; then SET_STATE unavailable; exit 0; fi
	[ "$(GET_VAR "device" "board/bluetooth")" = 1 ] || { SET_STATE unavailable; return 0; }
	SET_STATE starting
	modprobe btusb 2>/dev/null
	STORE_MOUNT || LOG_WARN "$0" 0 "BLUETOOTH" "Pairings are not kept (no store on the games card)"
	if ! pidof bluetoothd >/dev/null 2>&1; then
		LOG_INFO "$0" 0 "BLUETOOTH" "Starting bluetoothd"
		if [ -r "$BT_CONF" ]; then
			"$BT_DAEMON" -n -f "$BT_CONF" >/dev/null 2>&1 &
		else
			"$BT_DAEMON" -n >/dev/null 2>&1 &
		fi
		printf "%s" "$!" >"$BT_PID"
	fi
	if WAIT_FOR HCI_UP 50; then
		READY &
	else
		LOG_INFO "$0" 0 "BLUETOOTH" "No Bluetooth adapter (dongle unplugged?)"
		SET_STATE unavailable
	fi
}

DO_STOP() {
	/opt/muos/script/mux/bt_monitor.sh stop
	if [ -r "$BT_PID" ]; then kill "$(cat "$BT_PID")" 2>/dev/null; rm -f "$BT_PID"; fi
	pkill -x bluetoothd 2>/dev/null
	rmdir "$MUOS_RUN_DIR/bt_ready.lock" 2>/dev/null
	SET_STATE unavailable
	LOG_SUCCESS "$0" 0 "BLUETOOTH" "Bluetooth stack stopped"
}

case "${1:-}" in
	start) DO_START ;;
	stop) DO_STOP ;;
	restart)
		DO_STOP
		DO_START
		;;
	hotplug) # udev: hci0 added (ACTION=add) or removed
		pidof bluetoothd >/dev/null 2>&1 || exit 0
		if [ "${ACTION:-add}" = remove ]; then
			LOG_INFO "$0" 0 "BLUETOOTH" "Adapter removed"
			/opt/muos/script/mux/bt_monitor.sh stop
			SET_STATE unavailable
		else
			LOG_INFO "$0" 0 "BLUETOOTH" "Adapter added"
			SET_STATE starting
			READY
		fi
		;;
	*)
		printf "Usage: %s {start|stop|restart|hotplug}\n" "$0" >&2
		exit 1
		;;
esac
