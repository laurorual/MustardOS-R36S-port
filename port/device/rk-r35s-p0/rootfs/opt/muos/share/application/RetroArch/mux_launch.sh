#!/bin/sh
# HELP: RetroArch
# ICON: retroarch
# GRID: RetroArch
# SPDX-License-Identifier: MIT
# muOS R35S port (M18): Applications -> RetroArch. The port's RetroArch
# build is /usr/bin/retroarch; its data folder (assets, autoconfig, shaders,
# the default config) comes from MustardOS/internal through muos-extra. The
# first start opens that download on the task screen (as PortMaster's);
# after that upstream's mux_launch.sh (mux_launch.upstream.sh) runs.
if [ "$(/usr/libexec/muos-extra status RetroArch 2>/dev/null)" != installed ]; then
	printf '%s\n%s\n%s\n' "/opt/muos/share/task/Extras/Install RetroArch.sh" "RetroArch" app > /run/muos/task_autorun
	echo task > /run/muos/action
	exit 0
fi
exec sh "$(dirname "$0")/mux_launch.upstream.sh" "$@"
