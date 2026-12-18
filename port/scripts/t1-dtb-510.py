#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""T1 (M21 item 4): the model DTBs against the 5.10 kernel's drivers.

The model DTBs are dArkOSen's 4.4 DTBs plus the port's deltas
(make-dtb-model.sh); 5.10 boots them too. Panel 0 (the R35S, tested on
5.10) is the baseline: a problem it shares is known to be harmless. Per
model this reports, beyond the baseline:
  - enabled nodes whose compatible strings match no 5.10 driver (built
    into the kernel Image or an "of:" alias of a shipped module)
  - "-supply" properties of enabled nodes pointing at a disabled node or
    at a node no 5.10 driver serves (itself or an ancestor)
  - 4.4 rk_keys ("rockchip,key") keys without the /muos-adc-keys node that
    5.10's adc-keys reads (decision 79): the same key codes must be there
  t1-dtb-510.py BASELINE.dtb IMAGE MODULES_DIR MODEL.dtb...
Exit 1 if a model has a finding the baseline does not have. Known
harmless compatibles (HARMLESS) and rk_keys nodes whose keys all sit in
/muos-adc-keys print as notes.
"""
import os
import re
import struct
import sys


HARMLESS = {
    # dArkOSen's R36S-V30: charge-screen settings for U-Boot, which reads
    # them itself; no kernel (4.4 or 5.10) binds the node.
    'rockchip,uboot-charge': 'U-Boot charge-screen settings',
}


def parse_fdt(path):
    """Return {path: {prop: bytes}} for every node of a flattened DT."""
    b = open(path, 'rb').read()
    magic, _, off_struct, off_strings = struct.unpack_from('>4I', b, 0)
    if magic != 0xd00dfeed:
        raise SystemExit(f'{path}: not a DTB')
    nodes, stack, i = {}, [], off_struct
    while True:
        tok = struct.unpack_from('>I', b, i)[0]
        i += 4
        if tok == 1:  # BEGIN_NODE
            end = b.index(b'\0', i)
            name = b[i:end].decode()
            i = (end + 4) & ~3
            stack.append(name)
            p = '/' + '/'.join(s for s in stack if s)
            nodes[p] = {}
        elif tok == 2:  # END_NODE
            stack.pop()
        elif tok == 3:  # PROP
            ln, nameoff = struct.unpack_from('>2I', b, i)
            i += 8
            name = b[off_strings + nameoff:b.index(b'\0', off_strings + nameoff)].decode()
            nodes['/' + '/'.join(s for s in stack if s)][name] = b[i:i + ln]
            i = (i + ln + 3) & ~3
        elif tok == 4:  # NOP
            continue
        elif tok == 9:  # END
            return nodes


def strs(v):
    return [s.decode(errors='replace') for s in v.rstrip(b'\0').split(b'\0') if s]


def enabled(nodes, p):
    while p:
        st = nodes.get(p, {}).get('status')
        if st is not None and strs(st)[:1] not in (['okay'], ['ok']):
            return False
        p = p.rsplit('/', 1)[0]
    return True


def kernel_compats(image, moddir):
    """Compatible strings 5.10 can bind: every printable string of the
    Image (its of_match tables; a superset) plus module "of:" aliases."""
    found = set(re.findall(rb'[\x21-\x7e]{3,80}(?=\0)', open(image, 'rb').read()))
    built = {s.decode() for s in found}
    mods = {}
    for root, _, files in os.walk(moddir):
        for f in files:
            if not f.endswith('.ko'):
                continue
            data = open(os.path.join(root, f), 'rb').read()
            for m in re.finditer(rb'alias=of:N[^\0]*?T[^\0]*?C([^\0]*)', data):
                c = m.group(1).decode(errors='replace')
                c = re.sub(r'C\*?$', '', c)
                mods.setdefault(c, f[:-3])
    return built, mods


def findings(path, built, mods):
    nodes = parse_fdt(path)
    phandles = {}
    for p, props in nodes.items():
        for k in ('phandle', 'linux,phandle'):
            if k in props:
                phandles[struct.unpack('>I', props[k])[0]] = p
    served = {}

    def serves(p):
        if p not in served:
            cs = strs(nodes[p].get('compatible', b''))
            served[p] = any(c in built or c in mods for c in cs)
        return served[p]

    out = set()
    for p, props in nodes.items():
        if not enabled(nodes, p):
            continue
        cs = strs(props.get('compatible', b''))
        if cs and not serves(p) and 'rockchip,key' not in cs:
            note = next((HARMLESS[c] for c in cs if c in HARMLESS), None)
            out.add(f'note: {" / ".join(cs)}: {note}' if note else f'no driver: {" / ".join(cs)}')
        for k, v in props.items():
            if not k.endswith('-supply') or len(v) != 4:
                continue
            t = phandles.get(struct.unpack('>I', v)[0])
            if t is None:
                out.add(f'{k}: dangling phandle')
            elif not enabled(nodes, t):
                out.add(f'{k} -> {t.rsplit("/", 1)[-1]}: disabled')
            else:
                a = t
                while a and not serves(a):
                    a = a.rsplit('/', 1)[0]
                if not a:
                    out.add(f'{k} -> {t.rsplit("/", 1)[-1]}: no driver')
    keys = [p for p, props in nodes.items()
            if 'rockchip,key' in strs(props.get('compatible', b'')) and enabled(nodes, p)]
    if keys:
        def codes(root):
            return sorted(struct.unpack('>I', nodes[q]['linux,code'])[0]
                          for q in nodes if q.startswith(root + '/') and 'linux,code' in nodes[q]
                          and enabled(nodes, q))
        rk = codes(keys[0])
        adc = codes('/muos-adc-keys') if '/muos-adc-keys' in nodes else []
        if not enabled(nodes, '/muos-adc-keys') or '/muos-adc-keys' not in nodes:
            out.add(f'rk_keys {rk}: no /muos-adc-keys')
        elif not set(rk) <= set(adc):
            out.add(f'rk_keys {rk}: /muos-adc-keys has {adc}')
        else:
            out.add(f'note: rk_keys {rk} read by /muos-adc-keys on 5.10')
    model = strs(nodes['/'].get('model', b'?'))[0]
    return model, out, len(keys) > 0


def main(a):
    if len(a) < 4:
        print(__doc__)
        return 2
    built, mods = kernel_compats(a[1], a[2])
    _, base, _ = findings(a[0], built, mods)
    print(f'baseline {a[0]}: {len(base)} known findings')
    for f in sorted(base):
        print(f'  (baseline) {f}')
    bad = 0
    for path in a[3:]:
        model, out, _ = findings(path, built, mods)
        extra = sorted(out - base)
        fail = [f for f in extra if not f.startswith('note: ')]
        print(f'{"FAIL" if fail else "ok  "} {os.path.basename(path)} ({model})')
        for f in extra:
            print(f'     {f}')
        bad += bool(fail)
    print(f'{len(a) - 3 - bad}/{len(a) - 3} models without findings beyond the baseline')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
