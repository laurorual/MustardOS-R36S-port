#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2 of the issue #11/#13 test package on the R35S (5.10, v1.3.4.1's muinput,
# menu up): its own volume keys are taken away and a uinput keypad named
# muos-adc-keys, as on the clones, stands in for them. About 40 s.
#   1 the bug: with the shipped muinput the key never reaches the system's pad
#   2 an incomplete copy changes nothing; a program that doesn't start: the
#     original comes back, with its pad
#   3 the package: active, clone profile, input-ready, the key arrives and
#     the volume changes; the stick enable pin of a Variant 2 Panel 1 (its
#     device tree node made up) goes from UART2 to GPIO; a second run says "already active"
#   4 the monitor logs the axes and the volume key
#   5 not a clone (the real keys back): nothing changed
# Everything is put back at the end, also after a failure.
set -euo pipefail
cd "$(dirname "$0")/../.."
log=build/logs/t2-issue13.log; mkdir -p "${log%/*}"
dev=port/scripts/device.sh
"$dev" run 'rm -rf /run/t2-13; mkdir -p /run/t2-13'
"$dev" push build/issues/13-package/zip/MUOS/init /run/t2-13 > /dev/null
"$dev" run sh -s > "$log" 2>&1 <<'R' || { cat "$log"; exit 1; }
export PATH=/opt/muos/frontend/tool:/opt/muos/frontend/module:/opt/muos/frontend/daemon:/opt/muos/bin:/usr/sbin:/usr/bin:/sbin:/bin
t=/run/t2-13 bin=/opt/muos/frontend/daemon/muinput core=/run/muos/core
i=$(dirname "$(find $t -name issue13-clone-input.sh | head -n 1)")
s=$i/issue13-clone-input.sh d=$i/issue13-clone-input-3 clog=/userdata/MUOS/log/clone-input.log
vol=/opt/muos/config/settings/general/volume
fail=0
ok() { echo "ok   $*"; }
bad() { echo "FAIL $*"; fail=1; }
have() { grep -q "^N: Name=\"$1\"\$" /proc/bus/input/devices; }
case $(uname -r) in 5.10.*) ;; *) echo 'FAIL needs the 5.10 kernel'; exit 1 ;; esac
[ "$(findmnt -rn -M $bin)" = '' ] || { echo 'FAIL muinput is already bound over'; exit 1; }
v0=$(cat $vol)
ev=$(grep -lx odroidgo3-keys /sys/class/input/event*/device/name | head -n 1)
[ -n "$ev" ] || { echo 'FAIL no odroidgo3-keys'; exit 1; }
plat=$(readlink -f "${ev%/name}/device"); drv=$(readlink -f "$plat/driver"); id=${plat##*/}
pad_open() { for f in "/proc/$(cat $core/input.pid)/fd"/*; do readlink "$f"; done 2>/dev/null | grep -q '^/dev/muinput/.*-source$'; }
input() { # PROFILE: the input daemon again
    start-stop-daemon -K -p $core/input.pid > /dev/null 2>&1; sleep 0.5
    for k in source joystick; do for q in p0 clone510; do
        [ -z "$1" ] || [ "$1" = rk-r35s-$q ] || [ ! -e /dev/muinput/rk-r35s-$q-$k ] || mv /dev/muinput/rk-r35s-$q-$k "/dev/muinput/$1-$k"
    done; done
    [ -z "$1" ] || start-stop-daemon -S -b -m -p $core/input.pid -x $bin -- --device "$1" --foreground --rumble-strength 0
}
back() {
    [ -z "${pad:-}" ] || kill "$pad" 2>/dev/null
    input ''
    umount $bin 2>/dev/null
    [ -e "$plat/driver" ] || echo "$id" > "$drv/bind"
    sleep 0.3; input rk-r35s-p0; sleep 1
    /etc/init.d/S96muos-input-ready stop; /etc/init.d/S96muos-input-ready start
    echo "$v0" > $vol
    if have odroidgo3-keys && have muOS-Keys && pad_open && [ -z "$(findmnt -rn -M $bin)" ]; then echo 'ok   put back'; else echo 'FAIL not put back: reboot'; fi
}
trap back EXIT
cat > $t/pad.py <<'P'
import fcntl, os, struct, sys, time
f = os.open('/dev/uinput', os.O_WRONLY)
for req, v in ((0x40045564, 1), (0x40045565, 114), (0x40045565, 115)):
    fcntl.ioctl(f, req, v)
os.write(f, struct.pack('80sHHHHi', b'muos-adc-keys', 0x19, 1, 1, 0x100, 0) + bytes(4 * 64 * 4))
fcntl.ioctl(f, 0x5501)
go = sys.argv[1]
while True: # a file named after the key code presses it for 0.3 s
    for code in (114, 115):
        p = '%s/%d' % (go, code)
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
input rk-r35s-p0; sleep 1
[ "$(press 115)" = 0 ] && ok '1 the bug: the volume key is lost with the shipped muinput' || bad '1 the key arrived without the fix'

mkdir $t/cut $t/cut/issue13-clone-input-3; cp "$s" $t/cut/; head -c 5000 "$d/muinput" > $t/cut/issue13-clone-input-3/muinput
sh $t/cut/issue13-clone-input.sh
grep -q 'missing or incomplete: nothing changed' $clog && [ -z "$(findmnt -rn -M $bin)" ] && ok '2 incomplete copy refused' || bad '2 incomplete copy'

mkdir -p $t/bin/issue13-clone-input-3; cp /bin/busybox $t/bin/issue13-clone-input-3/muinput # starts, is no muinput
sed "s/^\(old=[0-9a-f]* new=\).*/\1$(sha256sum /bin/busybox | cut -d' ' -f1)/" "$s" > $t/bin/issue13-clone-input.sh
sh $t/bin/issue13-clone-input.sh
grep -q 'back to the original' $clog && ! grep -q 'the original did not start' $clog && pad_open && [ -z "$(findmnt -rn -M $bin)" ] &&
    grep -aq rk-r35s-p0 "/proc/$(cat $core/input.pid)/cmdline" && ok '2 a program that does not start: the original is back with its pad' || { bad '2 fallback'; cat $clog; }

mkdir -p $t/dt/odroidgo3-joypad "$t/dt/pinctrl/gpio2@ff260000" # a Variant 2 Panel 1's stick enable, G2_B4 (a debug pin here)
printf '\0\0\0\157' > "$t/dt/pinctrl/gpio2@ff260000/phandle"; printf '\0\0\0\157\0\0\0\14\0\0\0\1' > $t/dt/odroidgo3-joypad/amux-en-gpios
cal=$(find /sys/devices/platform -name adc_cal | head -n 1)
mux0=$(($(devmem 0xff14002c 32) & 15))
T2_DT=$t/dt sh "$s" & run=$!
n=0; while ! grep -q 'active\|back to\|changed' $clog && [ $n -lt 60 ]; do sleep 0.1; n=$((n + 1)); done
sleep 1.5
grep -q 'test version active' $clog && grep -aq rk-r35s-clone510 "/proc/$(cat $core/input.pid)/cmdline" && pad_open && ok '3 active with the clone profile and the pad' || { bad '3 not active'; cat $clog; }
[ $(($(devmem 0xff14002c 32) & 15)) = 0 ] && grep -q "stick enable pin: function $mux0, now 0" $clog && ok "3 stick enable pin $mux0 -> 0" || bad '3 stick enable pin'
devmem 0xff14002c 32 0x000f000$mux0
c1=$(sed -n 's/.*centres now: //p' $clog) # four plausible centres (1800 = the middle), the driver's own now
[ "$c1" = "$(tr '\n' ' ' < "$cal")" ] && [ "$(echo "$c1" | grep -oE 'cal = [0-9]+' | awk '$3 > 1300 && $3 < 2300' | wc -l)" = 4 ] &&
    ok "3 centres taken again: $c1" || bad "3 centres: $c1"
/etc/init.d/S96muos-input-ready status && ok '3 input-ready' || bad '3 input-ready'
up=115 down=114; [ "$v0" -lt 50 ] || { up=114; down=115; }
[ "$(press $up)" = 1 ] && ok '3 the volume key reaches the system pad' || bad '3 the key is lost'
v1=$(cat $vol); [ "$v1" != "$v0" ] && ok "3 volume $v0 -> $v1" || bad "3 volume stays at $v0"
press $down > /dev/null; ok "3 other way: $(cat $vol)"
kill $run 2>/dev/null; pkill -f monitor.py
sh "$s" & run=$!; sleep 1.5
grep -q 'already active' $clog && ok '3 second run: already active' || bad '3 second run'
kill $run 2>/dev/null; pkill -f monitor.py

python3 -I "$d/monitor.py" $clog 3 3 & m=$!; sleep 0.8; touch $t/$up; wait $m; sleep 0.2; touch $t/$down; sleep 0.8
grep 'keys=.*volume:vol' $clog | grep -q 'system.X=' && grep 'keys=.*volume:vol' $clog | grep -q 'pad.X=' && ok '4 monitor logs axes and the volume key' || bad '4 monitor'
tail -n 2 $clog

kill $pad; pad=; echo "$id" > "$drv/bind"; sleep 0.5
sh "$s" & run=$!; sleep 1.5
grep -q 'not a clone on the 5.10 kernel: nothing changed' $clog && ok '5 not a clone: nothing changed' || bad '5 not a clone'
kill $run 2>/dev/null; pkill -f monitor.py
exit $fail
R
cat "$log"; ! grep -q '^FAIL' "$log"
