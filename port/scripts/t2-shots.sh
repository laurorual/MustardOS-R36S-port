#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# T2: press keys and look at the screen after each group.
#   t2-shots.sh NAME "KEYS" ["KEYS"...]   -> build/logs/shots/NAME.png
# KEYS are muos-press names, sN waits N s: t2-shots.sh menu "s1" "down a s1"
# The sheet reads left to right, four to a row.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd); dev=$repo/port/scripts/device.sh
[ $# -ge 2 ] || { sed -n '4,6p' "$0"; exit 2; }
name=$1; shift; out=$repo/build/logs/shots; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT; mkdir -p "$out"
"$dev" push "$repo/build/m7/t2-fbgrab" /run > /dev/null
keys=; for g in "$@"; do case $g in *[!a-z0-9:+\ -]*) echo "bad keys: $g" >&2; exit 2 ;; esac; keys="$keys '$g'"; done
"$dev" run "chmod 755 /run/t2-fbgrab; rm -rf /run/shots; mkdir -p /run/shots; i=0
for g in$keys; do for x in \$g; do case \$x in s[0-9]*) sleep \${x#s} ;; *) /usr/libexec/muos-press \$x; sleep 0.4 ;; esac; done
sleep 1; i=\$((i + 1)); /run/t2-fbgrab /run/shots/g.ppm 2 > /dev/null; gzip -1 < /run/shots/g.ppm > /run/shots/\$(printf %02d \$i).gz; done; rm -f /run/shots/g.ppm"
"$dev" pull /run/shots "$tmp" > /dev/null
python3 - "$tmp/shots" "$out/$name.png" <<'P'
import glob, gzip, io, sys
from PIL import Image
f = sorted(glob.glob(sys.argv[1] + '/*.gz')); c = min(4, len(f)); r = (len(f) + c - 1) // c
s = Image.new('RGB', (c * 400, r * 300))
for i, x in enumerate(f):
    s.paste(Image.open(io.BytesIO(gzip.open(x).read())).convert('RGB').resize((398, 298)), (i % c * 400, i // c * 300))
s.save(sys.argv[2])
P
echo "$out/$name.png"
