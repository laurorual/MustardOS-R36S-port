#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# M20 (decision 63): the commit date of every bundled core's pin, so Core
# Management never offers an upstream build older than the image's own
# (muxcore patch 0015 compares the remote "built" date with it).
#
#   core-pin-dates.py > port/packaging/core-pin-dates.txt
#
# Reads the rows of build-cores.sh (name url rev sha256 sofile licence)
# plus the cores built by their own scripts (EXTRA below) and asks the
# GitHub API for each commit's committer date (token from
# ~/.config/muos-port/github-token when present). Output: "SOFILE DATE"
# sorted, DATE as YYYY-MM-DD. Network; run when a pin changes.
import json
import os
import re
import sys
import urllib.request

repo = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EXTRA = [  # sofile, github url, commit (build-scummvm.sh)
    ("scummvm_libretro.so", "https://github.com/scummvm/scummvm", "7d2709da5136866589f7602f5f5a7b17de03420e"),
]
row = re.compile(r"^(\S+) (https://github\.com/\S+) ([0-9a-f]{40}) [0-9a-f]{64} (\S+\.so) ")
pins = {}
with open(os.path.join(repo, "port/scripts/build-cores.sh")) as f:
    for line in f:
        m = row.match(line)
        if m:
            pins[os.path.basename(m.group(4))] = (m.group(2), m.group(3))
for so, url, rev in EXTRA:
    pins[so] = (url, rev)

tok = None
p = os.path.expanduser("~/.config/muos-port/github-token")
if os.path.exists(p):
    tok = open(p).read().strip()

out = []
for so, (url, rev) in sorted(pins.items()):
    slug = url.removeprefix("https://github.com/").removesuffix(".git")
    req = urllib.request.Request(f"https://api.github.com/repos/{slug}/commits/{rev}")
    req.add_header("Accept", "application/vnd.github+json")
    if tok:
        req.add_header("Authorization", f"Bearer {tok}")
    with urllib.request.urlopen(req, timeout=30) as r:
        date = json.load(r)["commit"]["committer"]["date"][:10]
    out.append(f"{so} {date}")
print("# core-pin-dates.py: commit date of each bundled core's pin")
print("\n".join(out))
