#!/bin/sh
# SPDX-License-Identifier: MIT
# Port adapter for upstream script/web/service.sh (muxwebserv, the network
# worker, shutdown). SSH (web/sshd) and SFTP (web/sftp) stay in the port's
# network worker (its Dropbear and SFTP jail). M15: the other web services
# (Local DNS mdns, Web Dashboard landing, ttyd, Syncthing) run through
# upstream's unmodified script, installed as web/upstream-service.sh, one
# service at a time ("apply KEY": stop, then start if enabled).
#   service.sh apply KEY   muxwebserv toggled KEY
#   service.sh extra       (re)start the enabled upstream services (worker,
#                          after the network is up)
#   service.sh stopextra   stop the upstream services (the worker, network down)
#   service.sh stopall     stop everything (shutdown)
#   service.sh             all services per their toggles
up=/opt/muos/script/web/upstream-service.sh
extra="mdns landing ttyd syncthing"
apply_extra() {
    for k in $extra; do
        [ "$k" != syncthing ] || [ "$(cat /opt/muos/config/web/syncthing 2>/dev/null)" != 1 ] ||
            /usr/libexec/muos-syncthing install > /dev/null 2>&1
        "$up" apply "$k" > /dev/null 2>&1
    done
}
stop_extra() {
    for k in $extra; do /opt/muos/script/var/process.sh stop-group "web-$k" > /dev/null 2>&1; done
    /opt/muos/script/var/process.sh stop-group web-landstat > /dev/null 2>&1
    rm -f /run/muos/mdns_name /run/muos/landing/state/devices.json
}
case "${1:-}" in
    apply)
        case "${2:-}" in
            sshd|sftp) exec /usr/libexec/muos-network/worker service "$2" ;;
            # Syncthing comes from its release on the first start (muos-syncthing)
            syncthing)
                [ "$(cat /opt/muos/config/web/syncthing 2>/dev/null)" != 1 ] || /usr/libexec/muos-syncthing install
                exec "$up" apply syncthing ;;
            *) exec "$up" apply "${2:-}" ;;
        esac ;;
    extra) apply_extra ;;
    stopextra) stop_extra ;;
    stopall) /usr/libexec/muos-network/worker service off; stop_extra ;;
    *) /usr/libexec/muos-network/worker service all; apply_extra ;;
esac
exit 0
