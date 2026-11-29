#!/bin/sh
# HELP: PPSSPP
# ICON: ppsspp
# GRID: PPSSPP
# SPDX-License-Identifier: MIT
# muOS R35S port (M17): Applications -> PPSSPP, as upstream's application:
# the standalone PPSSPP (v1.20, the port's muos-ppsspp with its settings,
# controls and memory stick) on its own menu, without a game.
exec /usr/libexec/muos-ppsspp --ui
