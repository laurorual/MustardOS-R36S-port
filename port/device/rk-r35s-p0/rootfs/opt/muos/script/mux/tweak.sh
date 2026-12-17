#!/bin/sh
# SPDX-License-Identifier: MIT
# muOS R35S port: the frontend runs script/mux/tweak.sh after saving Power,
# Custom, Theme and Danger settings (muxshare run_tweak_script), then
# re-reads its config. The pinned script set lacked it (M4f). Upstream's
# tweak.sh restarts muOS services the port replaced (hotkey via process.sh,
# USB gadget, speaker/sdl_map/swap scripts, card scheduler); this applies
# what has an effect here:
#   - audio/max from settings/advanced/overdrive (1 = 200 %, as upstream);
#     the device config is S91's tmpfs copy, so the boot needs it too
#   - the saved brightness (device/bright.sh, the port's)
#   - the menu's CPU governor (muos-governor, as SET_DEFAULT_GOVERNOR; M19:
#     /run/muos/menu-governor, else the device default),
#     only while no content runs; it also applies the Danger CPU/GPU
#     speed caps (M7; in a game they apply at the next content start)
# Hotkeys come from the port's own JSON (S99 loop). M20: the Danger
# kernel/storage/core settings (muos-danger) and swap.sh, boot and save.
#   tweak.sh          after a save (frontend)
#   tweak.sh boot     audio/max only (S97 start)
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
cfg=/opt/muos/config dev=/opt/muos/device/config
get() { v=$(head -n1 "$1" 2>/dev/null); echo "${v:-$2}"; }
say() { echo "tweak: $*"; }
max=100
[ "$(get $cfg/settings/advanced/overdrive 0)" != 1 ] || max=200
if [ -d "$dev/audio" ] && [ "$(get $dev/audio/max)" != "$max" ]; then
    printf '%s\n' "$max" > "$dev/audio/max" && say "audio/max $max"
fi
# M20 (decision 62): the Danger screen's kernel/storage settings and the
# Swapfile/Zramfile sizes (upstream: KERNEL_TUNING, CARD_MODE_SWITCH,
# SYNC_CPU_CORES, swap.sh), at boot and after every save
/usr/libexec/muos-danger apply > /dev/null 2>&1 || say 'danger settings failed'
/opt/muos/script/system/swap.sh > /dev/null 2>&1 &
# M20: Advanced -> USB Function (upstream tweak.sh): none, ADB or MTP
# through upstream's usb_gadget.sh (FunctionFS on the OTG port). v1.1.3:
# muos-usb-role puts the port in device mode once it is empty (the R35S
# port is wired as a host) and back to host when set to Disabled.
role() { /usr/libexec/muos-usb-role "$@" >> /opt/muos/log/usb-role.log 2>&1; }
case "$(get $cfg/settings/advanced/usb_function 0)" in
    1) role watch & pidof adbd > /dev/null 2>&1 || /opt/muos/script/system/usb_gadget.sh start > /dev/null 2>&1 & ;;
    2) role watch & pidof umtprd > /dev/null 2>&1 || /opt/muos/script/system/usb_gadget.sh start > /dev/null 2>&1 & ;;
    *) { /opt/muos/script/system/usb_gadget.sh disable; /opt/muos/script/system/usb_gadget.sh stop; role host; } > /dev/null 2>&1 & ;;
esac
# M20: Advanced -> Thermal Zones (upstream S05device.sh): 0 = the kernel's
# thermal zones disabled (no throttling: the user's choice), 1 = enabled
t=disabled; [ "$(get $cfg/settings/advanced/thermal 1)" = 0 ] || t=enabled
for z in /sys/class/thermal/thermal_zone*/mode; do
    [ -w "$z" ] && [ "$(cat "$z")" != "$t" ] && echo "$t" > "$z" && say "thermal ${z%/mode} $t"
done
[ "${1:-}" != boot ] || exit 0
b=$(get $cfg/settings/general/brightness)
case "$b" in ''|*[!0-9]*) ;; *) /opt/muos/script/device/bright.sh "$b" > /dev/null 2>&1 || say "brightness $b failed" ;; esac
if ! pidof muxretro > /dev/null 2>&1; then
    # M19 (decision 83): the menu's governor (muos-frontend menu_governor)
    g=$(cat /run/muos/menu-governor 2>/dev/null); [ -n "$g" ] || g=$(get $dev/cpu/default schedutil)
    /usr/libexec/muos-governor "$g" > /dev/null 2>&1 || say 'governor failed'
fi
say applied
