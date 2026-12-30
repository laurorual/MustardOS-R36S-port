#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2 of the shipped clone input (issues #11 and #13; from v1.3.4.2 on) on the
# R35S with the 5.10 kernel, menu up, about 40 s: the R35S's own volume keys
# are taken away and a uinput keypad named muos-adc-keys, as on the clones,
# stands in for them; then the image's own S95muos-core starts the input.
#   1 S95 picks the clone profile, the volume key reaches the system's pad
#     and the volume changes
#   2 the real keys back: the R35S profile again, its pad open
# Restart the console afterwards: S95 also restarts the sound, which may stay
# off (then PPSSPP does not open and games are silent: 2026-12-28).
set -euo pipefail
cd "$(dirname "$0")/../.."
log=build/logs/t2-clone-input.log; mkdir -p "${log%/*}"
port/scripts/device.sh run sh -s > "$log" 2>&1 <<'R' || { cat "$log"; exit 1; }
export PATH=/opt/muos/frontend/tool:/opt/muos/frontend/module:/opt/muos/frontend/daemon:/opt/muos/bin:/usr/sbin:/usr/bin:/sbin:/bin
t=/run/t2-clone core=/run/muos/core vol=/opt/muos/config/settings/general/volume
jack=/opt/muos/device/config/audio/jack_inverted
rm -rf $t; mkdir -p $t; fail=0
ok() { echo "ok   $*"; }
bad() { echo "FAIL $*"; fail=1; }
have() { grep -q "^N: Name=\"$1\"\$" /proc/bus/input/devices; }
case $(uname -r) in 5.10.*) ;; *) echo 'FAIL needs the 5.10 kernel'; exit 1 ;; esac
v0=$(cat $vol); cp $jack $t/jack 2>/dev/null || :
ev=$(grep -lx odroidgo3-keys /sys/class/input/event*/device/name | head -n 1)
[ -n "$ev" ] || { echo 'FAIL no odroidgo3-keys'; exit 1; }
plat=$(readlink -f "${ev%/name}/device"); drv=$(readlink -f "$plat/driver"); id=${plat##*/}
profile() { tr '\0' ' ' < "/proc/$(cat $core/input.pid)/cmdline" | grep -o 'rk-r35s-[a-z0-9]*'; }
# muinput keeps the physical pad under its profile's name in /dev/muinput, a
# second profile in the same session finds none: hand it over (on a clone
# there is only the first start)
again() { # PROFILE
    /etc/init.d/S95muos-core stop > /dev/null 2>&1
    n=0; while pidof muinput > /dev/null && [ $n -lt 30 ]; do sleep 0.1; n=$((n + 1)); done
    for k in source joystick; do for q in p0 clone510; do
        [ "$1" = rk-r35s-$q ] || [ ! -e /dev/muinput/rk-r35s-$q-$k ] || mv /dev/muinput/rk-r35s-$q-$k "/dev/muinput/$1-$k"
    done; done
    /etc/init.d/S95muos-core start; sleep 1.5
    /etc/init.d/S96muos-input-ready stop > /dev/null 2>&1; /etc/init.d/S96muos-input-ready start > /dev/null 2>&1
}
back() {
    [ -z "${pad:-}" ] || kill "$pad" 2>/dev/null
    pad=
    [ -e "$plat/driver" ] || echo "$id" > "$drv/bind"
    if [ -f $t/jack ]; then cat $t/jack > $jack; else rm -f $jack; fi
    echo "$v0" > $vol
}
trap back EXIT
cat > $t/pad.py <<'P'
import fcntl, os, struct, sys, time
f = os.open('/dev/uinput', os.O_WRONLY)
for req, v in ((0x40045564, 1), (0x40045565, 114), (0x40045565, 115)):
    fcntl.ioctl(f, req, v)
os.write(f, struct.pack('80sHHHHi', b'muos-adc-keys', 0x19, 1, 1, 0x100, 0) + bytes(4 * 64 * 4))
fcntl.ioctl(f, 0x5501)
while True: # a file named after the key code presses it for 0.3 s
    for code in (114, 115):
        p = '%s/%d' % (sys.argv[1], code)
        if os.path.exists(p):
            for v in (1, 0):
                os.write(f, struct.pack('qqHHi', 0, 0, 1, code, v) + struct.pack('qqHHi', 0, 0, 0, 0, 0))
                time.sleep(0.3)
            os.unlink(p)
    time.sleep(0.02)
P
cat > $t/seen.py <<'P'
import glob, os, select, struct, sys, time
path = next(p for p in glob.glob('/sys/class/input/event*/device/name') if open(p).read().strip() == 'muOS-Keys')
f = os.open('/dev/input/' + path.split('/')[4], os.O_RDONLY | os.O_NONBLOCK)
open(sys.argv[1] + '/' + sys.argv[2], 'w').close()
end, seen = time.time() + 1.5, 0
while time.time() < end:
    if select.select([f], [], [], 0.1)[0]:
        b = os.read(f, 24 * 64)
        for o in range(0, len(b), 24):
            _, _, ty, code, v = struct.unpack_from('qqHHi', b, o)
            seen |= ty == 1 and code == int(sys.argv[2]) and v == 1
print(int(seen))
P
press() { python3 -I $t/seen.py $t "$1"; }
echo "$id" > "$drv/unbind"
python3 -I $t/pad.py $t & pad=$!
sleep 0.7
if have muos-adc-keys && ! have odroidgo3-keys; then ok 'clone keypad stands in'; else bad 'stand-in keypad'; exit 1; fi
again rk-r35s-clone510
p=$(profile); [ "$p" = rk-r35s-clone510 ] && ok "1 profile $p" || bad "1 profile '$p'"
up=115 down=114; [ "$v0" -lt 50 ] || { up=114; down=115; }
[ "$(press $up)" = 1 ] && ok '1 the volume key reaches the system pad' || bad '1 the key is lost'
sleep 0.5; v1=$(cat $vol); [ "$v1" != "$v0" ] && ok "1 volume $v0 -> $v1" || bad "1 volume stays at $v0"
press $down > /dev/null
back; sleep 0.5; again rk-r35s-p0
p=$(profile); [ "$p" = rk-r35s-p0 ] && have muOS-Keys && ok "2 the real keys back: profile $p" || bad "2 profile '$p'"
exit $fail
R
cat "$log"; ! grep -q '^FAIL' "$log"
