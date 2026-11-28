#!/bin/sh
# SPDX-License-Identifier: MIT
# Port shim for upstream script/var/stage.sh (sourced by upstream
# applications' mux_launch.sh): upstream's stage overlay (libmustage) is
# not part of the port; its volume/brightness bar is muos-levelbar.so,
# which muos-frontend preloads for applications already.
SETUP_STAGE_OVERLAY() { :; }
