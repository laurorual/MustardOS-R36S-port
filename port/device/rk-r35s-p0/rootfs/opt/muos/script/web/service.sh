#!/bin/sh
# SPDX-License-Identifier: MIT
# Port adapter for upstream script/web/service.sh (muxwebserv, the network
# worker, shutdown). SSH (web/sshd) and SFTP (web/sftp) stay in the port's
# network worker (its Dropbear and SFTP jail). M15: the other web services
# (Local DNS mdns, Web Dashboard landing, ttyd, Syncthing) run through
# upstream's unmodified script, installed as web/upstream-service.sh, one
# service at a time ("apply KEY": stop, then start if enabled). M25
# (decision 120): 2612 has no Syncthing any more; the port starts it here
# (Task Toolkit -> Extras -> Syncthing), with the settings of before.
#   service.sh apply KEY   muxwebserv toggled KEY
#   service.sh extra       (re)start the enabled upstream services (worker,
#                          after the network is up)
#   service.sh stopextra   stop the upstream services (the worker, network down)
#   service.sh stopall     stop everything (shutdown)
#   service.sh             all services per their toggles
up=/opt/muos/script/web/upstream-service.sh
extra="mdns landing ttyd"
cfg=/opt/muos/config/web
helper=/opt/muos/script/var/process.sh
syncthing() {
    if [ "$("$helper" status web-syncthing > /dev/null 2>&1 && echo up)" = up ]; then
        # ask it to end by itself (its database), then the process group
        k=$(sed -n 's:.*<apikey>\([^<]*\)</apikey>.*:\1:p' /run/muos/storage/syncthing/config.xml 2>/dev/null)
        p=$(cat $cfg/syncthing_port 2>/dev/null)
        curl -s -m 5 -X POST -H "X-API-Key: $k" "http://localhost:${p:-7070}/rest/system/shutdown" > /dev/null 2>&1 && sleep 2
        "$helper" stop-group web-syncthing > /dev/null 2>&1
    fi
    [ "${1:-}" != stop ] && [ "$(cat $cfg/syncthing 2>/dev/null)" = 1 ] || return 0
    # its release on the first start (muos-syncthing)
    /usr/libexec/muos-syncthing install || return 1
    p=$(cat $cfg/syncthing_port 2>/dev/null)
    case $p in ''|*[!0-9]*) p=7070 ;; esac
    "$helper" start web-syncthing /opt/muos/bin/syncthing serve --home=/run/muos/storage/syncthing \
        --no-port-probing --gui-address="0.0.0.0:$p" --no-browser --no-upgrade > /dev/null 2>&1
}
is_on() { [ "$(cat "$cfg/$1" 2>/dev/null)" = 1 ]; }
# T3 round 41: Local DNS (muos.local) is on by default, but answers only
# while there is something to open at that name. "apply mdns" also refreshes
# the dashboard's links.
local_dns() {
    if is_on mdns && { is_on landing || is_on sshd || is_on sftp || is_on ttyd; }; then
        "$up" apply mdns
    else
        "$helper" stop-group web-mdns
        rm -f /run/muos/mdns_name /run/muos/landing/state/devices.json
    fi > /dev/null 2>&1
}
apply_extra() {
    local_dns
    for k in landing ttyd; do
        if is_on "$k"; then "$up" apply "$k"; else "$helper" stop-group "web-$k"; fi > /dev/null 2>&1
    done
    syncthing > /dev/null 2>&1
}
stop_extra() {
    syncthing stop
    for k in $extra; do /opt/muos/script/var/process.sh stop-group "web-$k" > /dev/null 2>&1; done
    /opt/muos/script/var/process.sh stop-group web-landstat > /dev/null 2>&1
    rm -f /run/muos/mdns_name /run/muos/landing/state/devices.json
}
case "${1:-}" in
    apply)
        case "${2:-}" in
            sshd|sftp) /usr/libexec/muos-network/worker service "$2"; rc=$?; local_dns; exit $rc ;;
            syncthing) syncthing; exit $? ;;
            mdns) local_dns ;;
            landing|ttyd)
                "$up" apply "$2"; rc=$?
                is_on "$2" || local_dns
                exit $rc ;;
            *) exec "$up" apply "${2:-}" ;;
        esac ;;
    extra) apply_extra ;;
    stopextra) stop_extra ;;
    stopall) /usr/libexec/muos-network/worker service off; stop_extra ;;
    *) /usr/libexec/muos-network/worker service all; apply_extra ;;
esac
exit 0
