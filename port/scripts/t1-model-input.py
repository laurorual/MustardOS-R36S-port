#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""T1 (M25): every model's buttons through the new muinput.

Takes the key codes of the pad and of the volume keys from each model's
device tree and sends them through muinput's own mapping functions
(portable.c, compiled for the host), with the profile the console picks on
each kernel. Every button of the system's pad must come from exactly one
key, both volume keys must arrive and no key may be lost.
  t1-model-input.py FRONTEND_SRC MODEL.dtb...
Exit 1 on a finding. A model without a Fn key is a note (R36H: Settings has
a stand-in for it).
"""
import importlib.util
import os
import struct
import subprocess
import sys
import tempfile

here = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location('dtb510', os.path.join(here, 't1-dtb-510.py'))
dtb510 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(dtb510)

HARNESS = r'''
#include "input/devices/evdev/portable.c"
int main(int argc, char **argv) {
    const struct portable_profile *p = find_profile(argv[1]);
    if (!p) return 2;
    printf("aux %s\n", p->auxiliary_name ? p->auxiliary_name : "-");
    for (int i = 2; i < argc; i++) {
        unsigned short c = (unsigned short) atoi(argv[i]);
        if (map_dpad_key(c) < ABS_CNT) printf("%d dpad%d\n", c, c);
        else printf("%d key%d\n", c, map_key(p, c));
    }
    return 0;
}
'''
PAD = {304: 'B', 305: 'A', 307: 'X/Y', 308: 'Y/X', 310: 'L1', 311: 'R1', 312: 'L2', 313: 'R2', 314: 'Select',
       315: 'Start', 316: 'Fn', 317: 'L3', 318: 'R3'}
DPAD = {544: 'up', 545: 'down', 546: 'left', 547: 'right'}


def codes(nodes, parent):
    """linux,code of the key nodes at and below PARENT."""
    out = []
    for path, props in nodes.items():
        if path.startswith(parent + '/'):
            for name in ('linux,code', 'linux,codes'):
                if name in props:
                    out += struct.unpack(f'>{len(props[name]) // 4}I', props[name])
    return out


def compat(props):
    return props.get('compatible', b'').decode(errors='replace').split('\0')


def enabled(props):
    return props.get('status', b'okay\0') in (b'okay\0', b'ok\0')


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    src, bad = sys.argv[1], 0
    with tempfile.TemporaryDirectory() as tmp:
        c, exe = os.path.join(tmp, 'h.c'), os.path.join(tmp, 'h')
        with open(c, 'w') as f:
            f.write(HARNESS)
        subprocess.run(['gcc', '-w', '-O1', '-D_GNU_SOURCE', '-ffunction-sections', '-Wl,--gc-sections',
                        '-Wl,--unresolved-symbols=ignore-all', '-I', src, '-I', os.path.join(src, 'input'),
                        c, '-o', exe], check=True)

        def run(profile, keys):
            r = subprocess.run([exe, profile] + [str(k) for k in keys], capture_output=True, text=True, check=True)
            lines = r.stdout.split('\n')
            return lines[0][4:], dict(x.split() for x in lines[1:] if x)

        for path in sys.argv[2:]:
            nodes, name, found, notes = dtb510.parse_fdt(path), os.path.basename(path)[:-4], [], []
            pads = [p for p, v in nodes.items() if any('joypad' in x for x in compat(v)) and enabled(v)]
            clone = any('rockchip,key' in compat(v) and enabled(v) for v in nodes.values())
            if len(pads) != 1:
                found.append(f'{len(pads)} joypad nodes')
            pad = codes(nodes, pads[0]) if pads else []
            vols = {'rk-r35s-p0': []}
            if clone:
                vols = {'rk-r35s-clone': [], 'rk-r35s-clone510': []}
            for p, v in nodes.items():
                if clone and 'rockchip,key' in compat(v):
                    vols['rk-r35s-clone'] += codes(nodes, p)
                elif clone and p == '/muos-adc-keys':
                    vols['rk-r35s-clone510'] += codes(nodes, p)
                elif not clone and any('odroidgo3-keys' in x or x == 'gpio-keys' for x in compat(v)):
                    vols['rk-r35s-p0'] += codes(nodes, p)
            for profile, vol in vols.items():
                _, got = run(profile, pad + [k for k in vol if k in (114, 115)])
                keys = [v[3:] for k, v in got.items() if v.startswith('key') and int(k) not in (114, 115)]
                for want, label in PAD.items():
                    n = keys.count(str(want))
                    if n == 0 and label == 'Fn':
                        notes.append('no Fn key')
                    elif n != 1:
                        found.append(f'{profile}: {label} from {n} keys')
                for want, label in DPAD.items():
                    if want not in pad:
                        found.append(f'{profile}: d-pad {label} missing')
                extra = [k for k, v in got.items() if v.startswith('key') and int(v[3:]) not in PAD and
                         int(k) not in (114, 115)]
                if extra:
                    found.append(f'{profile}: keys {" ".join(extra)} go nowhere')
                for k in (114, 115):
                    if got.get(str(k)) != f'key{k}':
                        found.append(f'{profile}: volume key {k} missing')
            print(f'{"FAIL" if found else "ok  "} {name} ({len(pad)} keys{", clone" if clone else ""})'
                  + ''.join(f'\n     {x}' for x in dict.fromkeys(found)) + ''.join(f'; {x}' for x in dict.fromkeys(notes)))
            bad += bool(found)
    print(f'{len(sys.argv) - 2} models, {bad} with findings')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
