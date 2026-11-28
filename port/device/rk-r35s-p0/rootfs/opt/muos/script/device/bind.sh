#!/bin/sh
# SPDX-License-Identifier: MIT
# Port adapter for upstream script/device/bind.sh (called by mux/migrate.sh,
# mux/purge.sh after they move MUOS folders between the cards): the port's
# S90muos-storage owns the binds and binds every location again from the
# card that now holds it (slot 2 if it has MUOS/<location>, else p3).
exec /etc/init.d/S90muos-storage rebind
