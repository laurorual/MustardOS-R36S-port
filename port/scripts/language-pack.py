#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# M25: the menu's languages, merged from three sources, first match wins:
#   1. port/packaging/language/NAME.json: the port's own texts
#   2. the pinned 2612 language pack (lang.muxzip)
#   3. the pinned 2606 pack, for texts that 2612 left in English: the same
#      section and text, then the same section in another letter case, then
#      the one translation the older pack has for that text anywhere
# An override without a file in the 2612 pack is an error.
#   language-pack.py NEW.muxzip OLD.muxzip OUTDIR [EXCLUDED NAME...]
#   language-pack.py --missing NEW.muxzip OLD.muxzip NAME   -> texts still in English
import collections, json, os, sys, zipfile
repo = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
overlay = os.path.join(repo, 'port/packaging/language')

def pack(path):
    out = {}
    with zipfile.ZipFile(path) as z:
        for n in z.namelist():
            if n.startswith('language/') and n.endswith('.json'):
                out[os.path.basename(n)[:-5]] = json.loads(z.read(n))
    return out

def merge(name, new, old):
    done = lambda k, v: v and v != k
    low, anywhere = {}, collections.defaultdict(set)
    for sec, texts in old.items():
        for k, v in texts.items():
            if done(k, v):
                low[sec, k.lower()] = v
                anywhere[k.lower()].add(v)
    filled, missing = 0, []
    english = name.startswith('English')
    for sec, texts in new.items():
        for k, v in texts.items():
            if done(k, v) or english or (sec == 'muxretro' and k in ('Select', 'Start')): # button names
                continue
            t = old.get(sec, {}).get(k)
            if not done(k, t):
                t = low.get((sec, k.lower()))
            if not t and len(anywhere.get(k.lower(), ())) == 1:
                t = next(iter(anywhere[k.lower()]))
            if t and t.count('%') == k.count('%'):
                texts[k] = t; filled += 1
            else:
                missing.append((sec, k))
    path = os.path.join(overlay, name + '.json')
    if os.path.exists(path):
        for sec, texts in json.load(open(path, encoding='utf-8')).items():
            new.setdefault(sec, {}).update(texts)
            missing = [m for m in missing if not (m[0] == sec and m[1] in texts)]
    return filled, missing

a = sys.argv[1:]
if len(a) == 4 and a[0] == '--missing':
    new, old = pack(a[1]), pack(a[2])
    for sec, k in merge(a[3], new[a[3]], old.get(a[3], {}))[1]:
        print(sec, k, sep='\t')
    sys.exit()
if len(a) < 3 or a[0].startswith('-'):
    sys.exit(__doc__ or 'usage: language-pack.py NEW OLD OUTDIR [EXCLUDED...]')
new, old = pack(a[0]), pack(a[1])
os.makedirs(a[2], exist_ok=True)
lost = [n for n in os.listdir(overlay) if n[:-5] not in new]
if lost:
    sys.exit(f'overlay without a language file: {lost}')
total = 0
for name, data in sorted(new.items()):
    if name in a[3:]:
        continue
    total += merge(name, data, old.get(name, {}))[0]
    with open(os.path.join(a[2], name + '.json'), 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2); f.write('\n')
print(f'languages: {len(new) - len(set(a[3:]) & set(new))} files, {total} texts from the 2606 pack')
