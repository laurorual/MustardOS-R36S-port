#!/bin/sh
# shellcheck disable=SC2034
# SPDX-License-Identifier: GPL-3.0-only
# muOS R35S port (M16, decisions 55-56): script/archive/core.sh after
# MustardOS internal (550cc58f). A core package ("Core - NAME.muxzip":
# core/NAME_libretro.so) from Core Management or Archive Manager is
# unpacked on p3 (MUOS/port/core): the root is read-only. muos-cores links
# it into /opt/muos/share/core.
ARC_DIR="/userdata/MUOS/port"
ARC_LABEL="Libretro Cores"
ARC_SPACE="$ARC_DIR/core"

ARC_EXTRACT() {
	mkdir -p "$ARC_SPACE"
	DEST="$ARC_DIR"
	LABEL="$ARC_LABEL"
}

ARC_EXTRACT_POST() {
	printf "Updating Cores...\n"
	chmod -R +x "$ARC_DIR/core" >/dev/null 2>&1
	# Core Management's installed state (the local manifest)
	/usr/libexec/muos-cores record "$ARCHIVE" >/dev/null 2>&1
	/usr/libexec/muos-cores refresh >/dev/null 2>&1
	printf "Updating Catalogue...\n"
	/opt/muos/script/system/catalogue.sh >/dev/null 2>&1
}
