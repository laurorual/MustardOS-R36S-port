#!/bin/sh
# HELP: Switch the network interface muOS shows and checks between Wi-Fi and a USB Ethernet adapter.
# ICON: ethernet
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: GPL-3.0-only
# muOS R35S port (M20, decision 62): upstream's Network Tasks -> Toggle
# Ethernet (550cc58f). The port brings a USB Ethernet adapter up by itself
# when it is plugged in (muos-network/ether); this switches the interface
# the frontend reports (network/iface, network/state) between wlan0 and
# that adapter, as upstream does between wlan0 and eth0. The device config
# is the boot's copy: the next start shows Wi-Fi again.

. /opt/muos/script/var/config.sh
. /opt/muos/script/var/ui.sh

TASK_BEGIN "toggle_ethernet" "Toggle Ethernet"

ETH=$(cat /run/muos/network/ether-interface 2>/dev/null)
if [ "$(GET_VAR "device" "network/iface")" = "wlan0" ]; then
	if [ -z "$ETH" ] || [ ! -d "/sys/class/net/$ETH" ]; then
		TASK_STATUS "No USB Ethernet adapter is connected"
		TASK_COMPLETE "Network interface stays wlan0"
		exit 1
	fi
	IFACE=$ETH
else
	IFACE=wlan0
fi
TASK_STATUS "$(printf "Switching to '%s'" "$IFACE")"
SET_VAR "device" "network/iface" "$IFACE"
SET_VAR "device" "network/iface_active" "$IFACE"
# A wired interface reports through the port's state file: a phone's USB
# tethering keeps its operstate at "unknown" (GitHub issue #2).
if [ "$IFACE" = wlan0 ]; then
	SET_VAR "device" "network/state" "/sys/class/net/wlan0/operstate"
else
	SET_VAR "device" "network/state" "/run/muos/network/ether-operstate"
fi

TASK_STATUS "Sync Filesystem"
sync
TASK_COMPLETE "$(printf "Network interface is now %s" "$IFACE")"
exit 0
