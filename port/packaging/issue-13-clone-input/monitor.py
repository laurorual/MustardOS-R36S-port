# SPDX-License-Identifier: MIT
# Issues #11/#13 test: for five minutes, the range each stick axis moved in
# (the physical pad and the pad the system reads) and the volume keys seen,
# one line per 10 s in which something moved.
import fcntl
import glob
import struct
import sys
import time

AXES = {0: 'X', 1: 'Y', 3: 'RX', 4: 'RY'}
KEYS = {114: 'vol-', 115: 'vol+'}
PADS = {'GO-Super Gamepad': 'pad', 'muOS-Keys': 'system', 'muos-adc-keys': 'volume', 'rk29-keypad': 'volume'}


def ior(nr, size):
    return 2 << 30 | size << 16 | ord('E') << 8 | nr


def name(f):
    try:
        return fcntl.ioctl(f, ior(0x06, 256), bytes(256)).split(b'\0')[0].decode('ascii', 'replace')
    except OSError:
        return ''


def axis(f, code):
    try:
        return struct.unpack('6i', fcntl.ioctl(f, ior(0x40 + code, 24), bytes(24)))[0]
    except OSError:
        return None


def pressed(f):
    try:
        bits = fcntl.ioctl(f, ior(0x18, 96), bytes(96))
    except OSError:
        return []
    return [k for c, k in KEYS.items() if bits[c // 8] >> (c % 8) & 1]


def sources():
    found = {}
    for path in glob.glob('/dev/input/event*') + glob.glob('/dev/muinput/*-source'):
        try:
            f = open(path, 'rb', buffering=0)
        except OSError:
            continue
        kind = PADS.get(name(f))
        if kind and kind not in found:
            found[kind] = f
        else:
            f.close()
    return found


def main(log, seconds=300, step=10):
    start = time.monotonic()
    first = True
    while time.monotonic() - start < seconds:
        pads = sources()
        low, high, keys = {}, {}, set()
        end = time.monotonic() + step
        while time.monotonic() < end:
            for kind, f in pads.items():
                if kind != 'volume':
                    for code, label in AXES.items():
                        v = axis(f, code)
                        if v is not None:
                            k = (kind, label)
                            low[k] = min(low.get(k, v), v)
                            high[k] = max(high.get(k, v), v)
                keys.update(kind + ':' + k for k in pressed(f))
            time.sleep(0.03)
        moved = any(high[k] != low[k] for k in low)
        if first or moved or keys:
            text = ' '.join('%s.%s=%d..%d' % (*k, low[k], high[k]) for k in low)
            with open('/proc/uptime') as u, open(log, 'a') as out:
                out.write('%s %s keys=%s\n' % (u.read().split()[0], text, ','.join(sorted(keys)) or '-'))
        first = False
        for f in pads.values():
            f.close()


main(sys.argv[1], *map(int, sys.argv[2:]))
