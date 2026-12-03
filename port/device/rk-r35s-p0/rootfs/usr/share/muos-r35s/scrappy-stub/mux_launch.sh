#!/bin/sh
# HELP: Scrappy
# ICON: app
# GRID: Scrappy
# SPDX-License-Identifier: MIT
# muOS R35S port (v1.2.0.1): Applications -> Scrappy before Scrappy is
# installed (muos-seed-share puts this stub in MUOS/application/Scrappy
# once). It opens Task Toolkit -> Extras -> Install Scrappy; the .muxapp's
# own mux_launch.sh replaces this file.
printf '%s\n%s\n%s\n' "/opt/muos/share/task/Extras/Install Scrappy.sh" "Scrappy" app > /run/muos/task_autorun
echo task > /run/muos/action
exit 0
