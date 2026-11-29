#!/bin/sh
# HELP: Script Creation Utility for Maniac Mansion Virtual Machine (ScummVM)
# ICON: scummvm
# GRID: ScummVM
# SPDX-License-Identifier: MIT
# muOS R35S port (M17): Applications -> ScummVM, as upstream's application:
# the standalone ScummVM's launcher (the port's muos-scummvm files: settings,
# saves in MUOS/port/scummvm), without a game.
exec /usr/libexec/muos-scummvm --ui
