#!/bin/sh
# HELP: Switch between the 5.10 kernel (the default: Vulkan, faster PSP) and the older 4.4 kernel. The device restarts on the other kernel; if it does not start, the current one comes back by itself.
# ICON: update
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1
# SPDX-License-Identifier: MIT
# muOS R35S port (M19, decision 79): see /usr/libexec/muos-kernel.

. /opt/muos/script/var/base.sh
. /opt/muos/script/var/ui.sh
. /usr/share/muos-r35s/update-task.sh

TASK_BEGIN "switch_kernel" "$(T 'Switch Kernel')"
# shellcheck disable=SC2046 # three words
set -- $(/usr/libexec/muos-kernel status 2>/dev/null)
run=${1#running=} other=${3#other=}
case $run in
	k510) cur=5.10 new=4.4 ;;
	k44) cur=4.4 new=5.10 ;;
	*)
		TASK_ERROR "no_kernels" "$(T 'The kernel could not be switched')"
		exit 1
		;;
esac
yes=$(T 'Restart') no=$(T 'Cancel')
# ASCII "->": the theme font has no arrow glyph (round 18 T3 1)
answer=$(TASK_PROMPT switch_kernel confirm "$(T 'Switch Kernel'): $cur -> $new" \
	"$(T 'The device restarts on the other kernel; if it does not start, the current one comes back by itself.')" \
	"$yes|$no" "$no") || answer=$no
if [ "$answer" != "$yes" ]; then
	TASK_COMPLETE "$(T 'Cancel')"
	exit 0
fi
if ! /usr/libexec/muos-kernel switch "$other" >> /opt/muos/log/kernel-switch.log 2>&1; then
	TASK_ERROR "switch_failed" "$(T 'The kernel could not be switched'): $(tail -n 1 /opt/muos/log/kernel-switch.log)"
	exit 1
fi
TASK_COMPLETE "$(T 'Restarting on the other kernel')"
sleep 2
reboot
exit 0
