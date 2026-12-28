#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# docs/supported-devices.md and docs/supported-devices.pt-BR.md from one
# source: port/packaging/supported-devices.json (statuses, adapters,
# connections) and port/packaging/models.txt (the model selector's list).
#   supported-devices.py write | check   (check: the documents are current)
import json, os, sys

repo = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
src = json.load(open(os.path.join(repo, 'port/packaging/supported-devices.json'), encoding='utf-8'))


def models():
    """(id, selector name, is_clone) in models.txt order, U-Boot DTB lines skipped."""
    out = []
    for line in open(os.path.join(repo, 'port/packaging/models.txt'), encoding='utf-8'):
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        mid = line.split()[0]
        if '@' in mid:
            continue
        if line.split()[1].startswith('+'):  # derived: ID +BASE DT-CHANGE NAME
            name = line.split(maxsplit=3)[3]
            base = line.split()[1][1:]
            clone = any(m[0] == base and m[2] for m in out)
        else:  # ID SHA256 DIR/FILE
            path = line.split(maxsplit=2)[2]
            name = os.path.basename(os.path.dirname(path))
            clone = path.startswith('clone/')
        out.append((mid, name + (' (clone)' if clone else ''), clone))
    return out


T = {
    'en': {
        'title': 'Supported devices',
        'other': ('Português (Brasil): [supported-devices.pt-BR.md](supported-devices.pt-BR.md).', 'supported-devices.pt-BR.md'),
        'intro': ("What to expect on each console and adapter: what we tested, what users reported, "
                  "and what should work but nobody has tried yet. Choose your model as the "
                  "[install guide](install.md#another-model-or-a-clone) shows."),
        'legend': ('Status', 'Meaning'),
        'status': {
            'tested': ('✅ Tested', 'tested by us on our own devices'),
            'works': ('🟢 Works', 'a user reported it working (see the issue)'),
            'partial': ('🟡 Partial', 'works, with a catch (see the note)'),
            'untested': ('⚪ Untested', 'should work (the system has its DTB or driver), nobody reported yet'),
            'unsupported': ('❌ Not supported', 'does not run this system'),
        },
        'models': 'Consoles and models',
        'r36s': 'R36S and related boards',
        'clones': 'Clones',
        'clones_note': 'Clone names end in "(clone)" in the model selector. On v1.3.4.1 with the 5.10 kernel (the default), clones need a fix for the volume buttons, and some for the sticks: it is in the next version, and until then in the issues of the models below.',
        'model_cols': ('Model (as in the selector)', 'Status', 'Notes'),
        'unsupported': 'Not supported',
        'wifi': 'Wi-Fi and Bluetooth adapters',
        'wifi_note': ("Most R36S have no built-in Wi-Fi: use a USB adapter on the USB-C port. "
                      "The chip matters, not the brand; the USB ID (`lsusb` on a PC) tells the chip."),
        'wifi_cols': ('Chip', 'USB ID', 'Product', 'Radios', 'Kernels', 'Status', 'Notes'),
        'radios': {'wifi': 'Wi-Fi', 'wifi+bt': 'Wi-Fi + Bluetooth'},
        'conn': 'Other connections',
        'conn_cols': ('Connection', 'Status', 'Notes'),
        'issue': 'issue',
        'report': ("## Tried another model or adapter?\n\n"
                   "Open an [issue]({repo}/issues) with the model (or the adapter's chip and USB ID), "
                   "the port version and the kernel, and what worked. Your report moves it up this list."),
    },
    'pt': {
        'title': 'Aparelhos suportados',
        'other': ('English: [supported-devices.md](supported-devices.md).', 'supported-devices.md'),
        'intro': ("O que esperar em cada console e adaptador: o que testamos, o que usuários relataram "
                  "e o que deve funcionar mas ninguém testou ainda. Escolha o seu modelo como mostra o "
                  "[guia de instalação](install.pt-BR.md#outro-modelo-ou-um-clone)."),
        'legend': ('Estado', 'Significado'),
        'status': {
            'tested': ('✅ Testado', 'testado por nós nos nossos aparelhos'),
            'works': ('🟢 Funciona', 'um usuário relatou que funciona (veja a issue)'),
            'partial': ('🟡 Parcial', 'funciona, com ressalva (veja a observação)'),
            'untested': ('⚪ Não testado', 'deve funcionar (o sistema tem o DTB ou o driver), ninguém relatou ainda'),
            'unsupported': ('❌ Não suportado', 'não roda este sistema'),
        },
        'models': 'Consoles e modelos',
        'r36s': 'R36S e placas parecidas',
        'clones': 'Clones',
        'clones_note': 'Os nomes de clones terminam em "(clone)" no seletor de modelo. Na v1.3.4.1 com o kernel 5.10 (o padrão), os clones precisam de uma correção para os botões de volume, e alguns para os analógicos: ela vem na próxima versão e, até lá, está nas issues dos modelos abaixo.',
        'model_cols': ('Modelo (como no seletor)', 'Estado', 'Observações'),
        'unsupported': 'Não suportados',
        'wifi': 'Adaptadores Wi-Fi e Bluetooth',
        'wifi_note': ("A maioria dos R36S não tem Wi-Fi interno: use um adaptador USB na porta USB-C. "
                      "O que importa é o chip, não a marca; o ID USB (`lsusb` num PC) mostra o chip."),
        'wifi_cols': ('Chip', 'ID USB', 'Produto', 'Rádios', 'Kernels', 'Estado', 'Observações'),
        'radios': {'wifi': 'Wi-Fi', 'wifi+bt': 'Wi-Fi + Bluetooth'},
        'conn': 'Outras conexões',
        'conn_cols': ('Conexão', 'Estado', 'Observações'),
        'issue': 'issue',
        'report': ("## Testou outro modelo ou adaptador?\n\n"
                   "Abra uma [issue]({repo}/issues) com o modelo (ou o chip e o ID USB do adaptador), "
                   "a versão do port e o kernel, e o que funcionou. O seu relato sobe o item nesta lista."),
    },
}


def loc(v, lang):
    return v[lang] if isinstance(v, dict) else v


def row(cells):
    return '| ' + ' | '.join(c.replace('|', '\\|') for c in cells) + ' |'


def table(cols, rows):
    return [row(cols), '|' + '---|' * len(cols)] + [row(r) for r in rows]


def note(e, lang, t, key=None):
    text = e.get(key or lang, '')
    links = ', '.join(f"[#{n}]({src['repo']}/issues/{n})" for n in e.get('issues', []))
    if links:
        text = (text + ' ' if text else '') + f"({t['issue']} {links})"
    return text


def render(lang):
    t = T[lang]
    st = t['status']
    L = [f"# {t['title']}", '', t['other'][0], '', t['intro'], '']
    L += table(t['legend'], [st[k] for k in ('tested', 'works', 'partial', 'untested', 'unsupported')]) + ['']
    over = src['models']
    allm = models()
    known = {m[0] for m in allm}
    missing = sorted(set(over) - known)
    if missing:
        sys.exit(f'supported-devices.json names models not in models.txt: {missing}')
    order = {'tested': 0, 'works': 1, 'partial': 2, 'untested': 3}

    def rows(clone):
        r = []
        if not clone:
            d = src['default_model']
            r.append((0, '', [f"**{d['name']}**", st[d['status']][0], note(d, lang, t)]))
        for mid, name, c in allm:
            if c != clone:
                continue
            e = over.get(mid, {'status': 'untested'})
            r.append((order[e['status']], name.lower(), [name, st[e['status']][0], note(e, lang, t)]))
        return [x[2] for x in sorted(r, key=lambda x: (x[0], x[1]))]

    L += [f"## {t['models']}", '', f"### {t['r36s']}", '']
    L += table(t['model_cols'], rows(False)) + ['']
    L += [f"### {t['clones']}", '', t['clones_note'], '']
    L += table(t['model_cols'], rows(True)) + ['']
    L += [f"### {t['unsupported']}", '']
    L += [f"- {u[lang]}" for u in src['unsupported']] + ['']
    L += [f"## {t['wifi']}", '', t['wifi_note'], '']
    w = [[loc(e['chip'], lang), f"`{e['id']}`" if e['id'] else '', loc(e['product'], lang),
          t['radios'][e['radios']], e['kernels'], st[e['status']][0], note(e, lang, t)] for e in src['wifi']]
    L += table(t['wifi_cols'], w) + ['']
    L += [f"## {t['conn']}", '']
    c = [[e[lang], st[e['status']][0], note(e, lang, t, 'note_' + lang)] for e in src['connections']]
    L += table(t['conn_cols'], c) + ['']
    L += [t['report'].format(repo=src['repo']), '']
    return '\n'.join(L)


want = {os.path.join(repo, 'docs/supported-devices.md'): render('en'),
        os.path.join(repo, 'docs/supported-devices.pt-BR.md'): render('pt')}
mode = sys.argv[1] if len(sys.argv) > 1 else 'check'
stale = [p for p, text in want.items() if not os.path.exists(p) or open(p, encoding='utf-8').read() != text]
if mode == 'write':
    for p in stale:
        open(p, 'w', encoding='utf-8').write(want[p])
    print(f'wrote {len(stale)} of {len(want)} files')
elif mode == 'check':
    if stale:
        sys.exit('stale (run supported-devices.py write): ' + ', '.join(os.path.relpath(p, repo) for p in stale))
    print(f'ok: {len(want)} files current')
else:
    sys.exit('usage: supported-devices.py write | check')
