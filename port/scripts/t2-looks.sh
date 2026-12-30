#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2: one setting through its values, a picture of a screen for each, and
# the menu's CPU (4 s, 100 % = one core).
#   t2-looks.sh NAME SETTING SCREEN "KEYS" VALUE...
#     t2-looks.sh styles settings/theme/menu_style launcher "right" 1 2 3
# KEYS as t2-shots.sh. The setting is put back at the end; about 7 s a value.
# -> build/logs/shots/looks-NAME.png, to be looked at.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd); dev=$repo/port/scripts/device.sh
[ $# -ge 5 ] || { sed -n '5,8p' "$0"; exit 2; }
name=$1 set=$2 screen=$3 keys=$4; shift 4; out=$repo/build/logs/shots
"$dev" push "$repo/build/m7/t2-fbgrab" /run > /dev/null
"$dev" run "vals='$*' f=/opt/muos/config/$set screen=$screen keys='$keys'"'
chmod 755 /run/t2-fbgrab; rm -rf /run/shots; mkdir -p /run/shots; old=$(cat $f 2>/dev/null)
exe() { for x in /proc/[0-9]*; do case "$(readlink $x/exe)" in /opt/muos/frontend/module/*) echo ${x#/proc/} ;; esac; done; }
go() { p=$(exe); echo "$1" > /run/muos/action; kill -TERM $p; i=0; while q=$(exe); [ -z "$q" ] || [ "$q" = "$p" ]; do sleep 0.1; i=$((i + 1)); [ $i -lt 60 ] || break; done; }
n=0; for v in $vals; do n=$((n + 1)); echo "$v" > $f; go $screen; sleep 1.5
    for x in $keys; do case $x in s[0-9]*) sleep ${x#s} ;; *) /usr/libexec/muos-press $x; sleep 0.3 ;; esac; done
    q=$(exe | head -n1); a=$(awk "{print \$14 + \$15}" /proc/$q/stat); sleep 3; b=$(awk "{print \$14 + \$15}" /proc/$q/stat 2>/dev/null) || b=
    echo "$v $(cat /proc/$q/comm) cpu $([ -n "$b" ] && echo $(((b - a) / 3)))%"
    /run/t2-fbgrab /run/shots/g.ppm 2 > /dev/null; gzip -1 < /run/shots/g.ppm > /run/shots/$(printf %02d $n)-$v.gz
done; rm -f /run/shots/g.ppm; [ -n "$old" ] && echo "$old" > $f || rm -f $f; go launcher'
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT; "$dev" pull /run/shots "$tmp" > /dev/null
python3 -I - "$tmp/shots" "$out/looks-$name.png" <<'P'
import glob, gzip, io, os, sys
from PIL import Image, ImageDraw
f = sorted(glob.glob(sys.argv[1] + '/*.gz')); im = Image.new('RGB', (5 * 404, (len(f) + 4) // 5 * 320), 'white'); d = ImageDraw.Draw(im)
for i, x in enumerate(f):
    p = (i % 5 * 404, i // 5 * 320); im.paste(Image.open(io.BytesIO(gzip.open(x).read())).convert('RGB').resize((400, 300)), p)
    d.text((p[0] + 4, p[1] + 303), os.path.basename(x)[3:-3], fill='black')
im.save(sys.argv[2]); print(sys.argv[2])
P
