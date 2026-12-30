#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2: open every menu screen that is safe without context (muxfrontend
# restarted straight into it) and record "ok", "bounced: PROCESS" (it handed
# over at once) or "crash" (muos-frontend's log), with a picture of each.
#   t2-screen-sweep.sh NAME [a|b|MODULE...]   a, b: half of the list (default
#                                             both), about 100 s each
# -> build/logs/shots/sweep-NAME-N.png (look at them), sweep-NAME.txt
# SWEEP_LANG=English (or another language) for the run, put back afterwards.
# Not opened: reset, reboot, shutdown, install(er) (actions), screens that
# need a chosen item (assign, governor, control, retroarch, tag, option,
# appcon, text, third, webcode, adjustfolder), link and space (they act).
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd); dev=$repo/port/scripts/device.sh
[ $# -ge 1 ] || { sed -n '6,10p' "$0"; exit 2; }
name=$1; shift; out=$repo/build/logs/shots; mkdir -p "$out"
a="launcher explore collection history search picker theme themedwn themefilter appmenu task config tweakgen distemp tweakadv danger device rtc timezone language soundfont remap passcfg hdmi rgb"
b="connect network net_profile net_wired net_proxy net_scan netadv portal webserv btall btcon btdev custom adjust adjustscreen menuadjust layout colour logo sort order storage backup power saver kiosk profile info detail tester activity screenshot arc archive credits"
case "${1:-}" in '') mods="$a $b" ;; a) mods=$a ;; b) mods=$b ;; *) mods=$* ;; esac
"$dev" push "$repo/build/m7/t2-fbgrab" /run > /dev/null
"$dev" run "mods='$mods' lang='${SWEEP_LANG:-}'"'
chmod 755 /run/t2-fbgrab; rm -rf /run/shots; mkdir -p /run/shots; l=/opt/muos/config/settings/general/language old=$(cat $l)
[ -z "$lang" ] || echo "$lang" > $l
exe() { for x in /proc/[0-9]*; do case "$(readlink $x/exe)" in /opt/muos/frontend/module/*) echo ${x#/proc/} ;; esac; done; }
go() { p=$(exe); echo "$1" > /run/muos/action; kill -TERM $p; i=0; while q=$(exe); [ -z "$q" ] || [ "$q" = "$p" ]; do sleep 0.1; i=$((i + 1)); [ $i -lt 60 ] || break; done; }
n=0; for m in $mods; do
    n=$((n + 1)); go $m; sleep 2.2; q=$(exe | head -n1); c=$(cat /proc/$q/comm 2>/dev/null || echo gone)
    e=$(awk "/muxfrontend action=$m\$/ {s = 1; e = \"\"; next} s && /muxfrontend exit rc=/ {e = \$0} END {print e}" /opt/muos/log/frontend-loop.log)
    st=$c; case $e in ""|*" rc=0 "*) ;; *) st="$c CRASH ${e#* }" ;; esac
    echo "$m $st"; /run/t2-fbgrab /run/shots/g.ppm 2 > /dev/null; gzip -1 < /run/shots/g.ppm > /run/shots/$(printf %02d $n)-$m.gz
done; rm -f /run/shots/g.ppm; [ -z "$lang" ] || echo "$old" > $l; go launcher' | tee "$out/sweep-$name.txt"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT; "$dev" pull /run/shots "$tmp" > /dev/null
python3 -I - "$tmp/shots" "$out/sweep-$name" <<'P'
import glob, gzip, io, os, sys
from PIL import Image, ImageDraw
f = sorted(glob.glob(sys.argv[1] + '/*.gz'))
for s in range(0, len(f), 15):
    g = f[s:s + 15]; im = Image.new('RGB', (5 * 404, (len(g) + 4) // 5 * 320), 'white'); d = ImageDraw.Draw(im)
    for i, x in enumerate(g):
        p = (i % 5 * 404, i // 5 * 320)
        im.paste(Image.open(io.BytesIO(gzip.open(x).read())).convert('RGB').resize((400, 300)), p)
        d.text((p[0] + 4, p[1] + 303), os.path.basename(x)[3:-3], fill='black')
    im.save(f'{sys.argv[2]}-{s // 15 + 1}.png'); print(f'{sys.argv[2]}-{s // 15 + 1}.png')
P
