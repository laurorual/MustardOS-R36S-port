#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M19 (decision 79): the firmware inputs that make 5.10 the default kernel,
# staged under build/m19/stage (reflinks) with their image paths, then
# pinned in port/packaging/firmware-inputs.json:
#   /lib/modules/<krel>                  build-kernel-510.sh build (modules
#                                        + out-of-tree Wi-Fi)
#   /usr/lib/libmali-bifrost-g31-g29p1.so        libmali-next bf621d15,
#                                        unmodified (Arm EULA)
#   /usr/lib32/libmali-bifrost-g31-g24p0-gbm.so  the arm32 driver: libmali
#                                        34f62629 (round 18 T3 5: g29p1's
#                                        arm32 builds abort or deadlock on
#                                        GameMaker ports), unmodified;
#                                        firmware-post-build.sh packs it
#                                        into mali32.sqfs
#   /usr/share/licenses/libmali-g29p1/END_USER_LICENCE_AGREEMENT.txt
#   /opt/muos/share/emulator/ppsspp, flycast  jokubasver's builds (decision
#                                        103: build-ppsspp-jk.sh, build-flycast-jk.sh)
#   /opt/muos/share/emulator/davpsp      DavPSP (build dav, P3) + a
#                                        PPSSPPSDL link (muos-ppsspp --dav)
#   /opt/muos/share/emulator/yabasanshiro-pirry, davstation, davcast, dsperate (P3)
#                                        build-yabasanshiro-pirry.sh,
#                                        build-davstation.sh, build-davcast.sh, build-dsperate.sh
#   /usr/lib/muos-levelbar.so            with the Vulkan layer (build-levelbar.sh)
# The 4.4 stack (its modules, the r13p0 libmali pair) stays pinned as it
# was; firmware-post-build.sh packs it into kernel44.sqfs. The 5.10 Image
# itself goes to p1 and the boot files through firmware-image.sh.
#
#   stage-k510.sh check   stage and compare with the pins (no change)
#   stage-k510.sh pin     stage and (re)pin; then build-image.sh inputs
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
st=$repo/build/m19/stage man=$repo/port/packaging/firmware-inputs.json
fi=$repo/port/scripts/firmware-inputs.py
mali=$repo/build/m19/libmali-next
mali_sha=9a931238 mali32_sha=b49886c1 eula_sha=a78acc73 # sha256 prefixes
mali32=$repo/build/m19/libmali-armhf/libmali-bifrost-g31-g24p0-gbm.so
cmd=${1:-}; case $cmd in check|pin) ;; *) sed -n '3,30p' "$0" >&2; exit 2 ;; esac
(cd "$repo/build/m19/out" && sha256sum -c --quiet SHA256SUMS)
krel=$(cat "$repo/build/m19/out/krel")
pre() { [ "$(sha256sum < "$1" | cut -c1-8)" = "$2" ] || { echo "$1: sha256 is not $2..." >&2; exit 1; }; }
pre "$mali/libmali-bifrost-g31-g29p1.so" $mali_sha
pre "$mali32" $mali32_sha
pre "$mali/END_USER_LICENCE_AGREEMENT.txt" $eula_sha
rm -rf "$st"; mkdir -p "$st/usr/lib" "$st/usr/lib32" "$st/usr/share/licenses/libmali-g29p1" \
    "$st/opt/muos/share/emulator"
tar -C "$st" -xzf "$repo/build/m19/out/modules-$krel.tar.gz"
c() { cp --reflink=auto "$1" "$2"; }
c "$mali/libmali-bifrost-g31-g29p1.so" "$st/usr/lib/"
c "$mali32" "$st/usr/lib32/"
chmod 755 "$st/usr/lib/libmali-bifrost-g31-g29p1.so" "$st/usr/lib32/libmali-bifrost-g31-g24p0-gbm.so"
c "$mali/END_USER_LICENCE_AGREEMENT.txt" "$st/usr/share/licenses/libmali-g29p1/"
cp -a --reflink=auto "$repo/build/m8/ppsspp-jk/tree/opt/muos/share/emulator/ppsspp" "$st/opt/muos/share/emulator/"
cp -a --reflink=auto "$repo/build/m8/flycast-jk/tree/opt/muos/share/emulator/flycast" "$st/opt/muos/share/emulator/"
cp -a --reflink=auto "$repo/build/m8/davpsp/tree/opt/muos/share/emulator/davpsp" "$st/opt/muos/share/emulator/davpsp"
ln -s davpsp "$st/opt/muos/share/emulator/davpsp/PPSSPPSDL"
cp -a --reflink=auto "$repo/build/m8/yabasanshiro-pirry/tree/opt/muos/share/emulator/yabasanshiro-pirry" "$st/opt/muos/share/emulator/"
cp -a --reflink=auto "$repo/build/m8/davstation/tree/opt/muos/share/emulator/davstation" "$st/opt/muos/share/emulator/"
cp -a --reflink=auto "$repo/build/m8/davcast/tree/opt/muos/share/emulator/davcast" "$st/opt/muos/share/emulator/"
cp -a --reflink=auto "$repo/build/m8/dsperate/tree/opt/muos/share/emulator/dsperate" "$st/opt/muos/share/emulator/"
c "$repo/build/m12/levelbar/tree/usr/lib/muos-levelbar.so" "$st/usr/lib/"
if [ "$cmd" = check ]; then
    python3 - "$man" "$st" <<'EOF'
import hashlib, json, os, sys
man, st = sys.argv[1:]
pins = {e['path']: e for e in json.load(open(man))['entries'] if e['type'] == 'file'}
bad = 0
for d, _, names in os.walk(st):
    for n in names:
        p = os.path.join(d, n); dest = '/' + os.path.relpath(p, st)
        if os.path.islink(p):
            continue
        h = hashlib.sha256(open(p, 'rb').read()).hexdigest()
        if pins.get(dest, {}).get('sha256') != h:
            bad += 1; print('differs:', dest)
print('stage-k510: %s' % ('all pinned' if not bad else '%d differ' % bad))
sys.exit(1 if bad else 0)
EOF
    exit
fi
# only one 5.10 release ships: the pins of an earlier name go
python3 - "$man" "$krel" <<'EOF'
import json, sys
man, krel = sys.argv[1:]
m = json.load(open(man)); top = '/lib/modules/'
old = [e for e in m['entries'] if e['path'].startswith(top + '5.10.') and e['path'].split('/')[3] != krel]
if old:
    m['entries'] = [e for e in m['entries'] if e not in old]
    with open(man, 'w') as f:
        json.dump(m, f, indent=1); f.write('\n')
    print('unpinned', len(old), 'entries of', ', '.join(sorted({e['path'].split('/')[3] for e in old})))
EOF
for t in "lib/modules/$krel" opt/muos/share/emulator/ppsspp opt/muos/share/emulator/flycast opt/muos/share/emulator/davpsp opt/muos/share/emulator/yabasanshiro-pirry opt/muos/share/emulator/davstation opt/muos/share/emulator/davcast opt/muos/share/emulator/dsperate; do
    python3 "$fi" pin-tree "$man" "$st" "$t"
done
python3 "$fi" pin-tree "$man" "$st" usr/share/licenses/libmali-g29p1
for f in usr/lib/libmali-bifrost-g31-g29p1.so usr/lib32/libmali-bifrost-g31-g24p0-gbm.so usr/lib/muos-levelbar.so; do
    python3 "$fi" pin-file "$man" "/$f" "$st/$f"
done
