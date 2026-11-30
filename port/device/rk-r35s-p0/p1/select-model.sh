#!/bin/sh
# SPDX-License-Identifier: MIT
# MustardOS for R36S/R35S (unofficial port): choose your console model.
# Run it from the card's boot partition on a PC (Linux: sh select-model.sh;
# macOS: double-click select-model.command). It writes model.txt next to
# itself; the console applies it at its next start (it restarts once by
# itself). EXPERIMENTAL: only the R36S-V12 Panel 0 / R35S is tested.
# M22: models.txt's third column names the model's U-Boot control DTB
# (uboot-<sha12>.dtb); it is copied over rk3326-muos-r35s-panel0-uboot.dtb,
# the file U-Boot loads, before model.txt is written (clones need theirs).
cd "$(dirname "$0")" || exit 1
[ -f models.txt ] || { echo "models.txt not found: run this from the card's boot partition."; exit 1; }
echo "MustardOS for R36S/R35S: console model"
echo
if [ -f model.txt ]; then
    echo "Current choice: $(head -n 1 model.txt | tr -d '\r')"
else
    echo "Current choice: none (the console keeps its model)"
fi
for f in model.txt.failed model.txt.unknown; do
    [ -f "$f" ] && echo "Note: $f: the console did not accept '$(head -n 1 "$f" | tr -d '\r')'."
done
echo
i=0
while IFS="$(printf '\t')" read -r id name ub; do
    i=$((i + 1))
    printf '%3d  %s\n' "$i" "$name"
done < models.txt
echo
printf 'Number of your model (Enter = cancel): '
read -r n
case $n in ''|*[!0-9]*) echo "Nothing changed."; exit 0 ;; esac
id=$(sed -n "${n}p" models.txt | cut -f1)
name=$(sed -n "${n}p" models.txt | cut -f2)
[ -n "$id" ] || { echo "No model $n. Nothing changed."; exit 1; }
ub=$(sed -n "${n}p" models.txt | cut -f3 | tr -d '\r')
if [ -n "$ub" ]; then
    uc=rk3326-muos-r35s-panel0-uboot.dtb
    [ -s "$ub" ] || { echo "$ub not found. Nothing changed."; exit 1; }
    if ! cmp -s "$ub" "$uc"; then
        { cp "$ub" "$uc.tmp" && cmp -s "$ub" "$uc.tmp" && mv -f "$uc.tmp" "$uc" && cmp -s "$ub" "$uc"; } ||
            { rm -f "$uc.tmp"; echo "Could not copy $ub. Nothing changed: check the card and run this again."; exit 1; }
    fi
fi
printf '%s\n' "$id" > model.txt.tmp && mv -f model.txt.tmp model.txt
rm -f model.txt.failed model.txt.unknown
sync
echo
echo "Chosen: $name"
echo "Eject the card, put it in slot 1 and power on. The console restarts"
echo "once by itself to apply it. If the screen then stays black or wrong,"
echo "run this again and pick another model or the default. A start that"
echo "freezes before the menu goes back to the previous model by itself:"
echo "hold Power to turn it off, then on again."
echo "On a clone the first start stays black for about 30 seconds and then"
echo "restarts by itself: don't press any button until the picture appears."
