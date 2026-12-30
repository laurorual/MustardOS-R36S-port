#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# M8 (decision 23, the user 2026-11-20: the fastest emulator, closed source
# allowed): DraStic r2.5.2.2 (NDS, closed source, free to use; the aarch64
# binary dArkOS ships) staged for the image. m8b shipped it plain (dArkOS
# RG351MP drastic.cfg with muOS-Keys controls); since M8 T3 6 it runs with
# the advanced hook:
#
# M8 (M8 T3 6: the two-screen layout dArkOSen/ROCKNIX users install,
# auto save state): trngaje's advanced_drastic, the LD_PRELOAD hook of
# the same DraStic r2.5.2.2 binary that upstream muOS ships as
# "drastic-trngaje" (layouts with background art, its own menu, auto save
# state on exit and load on start, SIGTERM saves and quits), with
# steward-fu's 640x480 layout art (trngaje/drastic_layout). Clones
# build/advdrastic-src and build/drastic-layout-src at pinned commits:
#   tree  build/m8/advdrastic/tree/opt/muos/share/emulator/drastic/ (the
#         m8b path: the frontend, coredb and migrations look for it)
#         (drastic, libs/ = the dArkOS build of libadvdrastic.so +
#         libjson-c.so.5, resources/ font lang menu pen bg/640x480,
#         system/, game_database.xml, microphone/)
#   cfg   port/device/rk-r35s-p0/rootfs/usr/share/muos-r35s/drastic-trngaje/
#         drastic.cfg = upstream muOS's drastic-trngaje drastic.cfg
#         (MustardOS/internal device/rg35xx-h, 640x480) with the controls
#         its control/drastic.sh derives from the board sdl_map, here the
#         muOS-Keys map (b0 B, b1 A, b2 X, b3 Y, b4/b5 L1/R1, b6/b7 L2/R2,
#         b8 Select, b9 Start, b10 Fn = HOT, b11/b12 L3/R3), touch press on
#         L3, the stylus on the right stick (M8c T3), and dArkOS's performance settings (auto frameskip 1, threaded
#         3D); layout_index 8 ("vh_s0": top screen 480x360 top left, touch
#         screen 160x120 bottom right), auto save state on.
#   pad   libs/muos-drastic-pad.so in that tree (port/utils/
#         muos-drastic-pad.c): the left stick as the d-pad
#   build-drastic.sh stage-adv | pad     (stage-adv does both)
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
case "${1:-}" in
stage-adv)
    adv=$repo/build/advdrastic-src adv_commit=d445a56349cce68f5337d02c9fe890de9d390f3f
    lay=$repo/build/drastic-layout-src lay_commit=e8dc3eb5bb51351bf3e93229e388ae9e5fea9adc
    up=$repo/build/upstream/internal up_commit=550cc58f9cd3449a17f53ca55efcdc6c473b5a89 # MustardOS/internal, share/ checked out
    [ "$(git -C "$adv" rev-parse HEAD)" = "$adv_commit" ] || { echo "advdrastic-src is not at $adv_commit" >&2; exit 1; }
    [ "$(git -C "$lay" rev-parse HEAD)" = "$lay_commit" ] || { echo "drastic-layout-src is not at $lay_commit" >&2; exit 1; }
    git -C "$adv" diff --quiet && git -C "$lay" diff --quiet || { echo "dirty clone" >&2; exit 1; }
    atree=$repo/build/m8/advdrastic/tree adest=opt/muos/share/emulator/drastic
    acfg=$repo/port/device/rk-r35s-p0/rootfs/usr/share/muos-r35s/drastic-trngaje
    rm -rf "$atree"; mkdir -p "$atree/$adest/libs" "$atree/$adest/resources/bg" "$acfg"
    a=$atree/$adest
    [ "$(md5sum < "$adv/drastic_v2522" | cut -d' ' -f1)" = 17550db727f3b59d36b57746ad1944be ] || { echo "drastic_v2522 md5" >&2; exit 1; }
    cp "$adv/drastic_v2522" "$a/drastic"; chmod 755 "$a/drastic"
    cp "$adv/libs/arkos/libadvdrastic.so" "$adv/libs/arkos/libjson-c.so.5" "$a/libs/"
    cp -r "$adv/resources/font" "$adv/resources/lang" "$adv/resources/menu" "$adv/resources/pen" "$a/resources/"
    cp -r "$lay/bg/640x480" "$a/resources/bg/"
    cp -r "$adv/system" "$adv/microphone" "$a/"; cp "$adv/game_database.xml" "$a/"
    find "$a" -type d -exec chmod 755 {} +; find "$a" -type f ! -name drastic -exec chmod 644 {} +
    # muOS-Keys codes (DraStic: 1024 + SDL button)
    git -C "$up" show "$up_commit:device/rg35xx-h/control/drastic-trngaje/drastic.cfg" | tr -d '\r' | awk '
        BEGIN {
            b["A"]=1025; b["B"]=1024; b["X"]=1026; b["Y"]=1027; b["L"]=1028; b["R"]=1029
            b["START"]=1033; b["SELECT"]=1032; b["SWAP_SCREENS"]=1031; b["FAKE_MICROPHONE"]=1035
            b["UI_SELECT"]=1025; b["UI_BACK"]=1026; b["UI_EXIT"]=1024; b["UI_PAGE_UP"]=1028
            b["UI_PAGE_DOWN"]=1029; b["UI_SWITCH"]=1027; b["HOT"]=1034; b["HOT_TOGGLE_DPAD_MOUSE"]=1028
            b["HOT_TOGGLE_BLUR_PIXEL"]=1024; b["HOT_CHANGE_THEME"]=1027; b["HOT_ENTER_MENU"]=1026
            b["HOT_TOGGLE_FAST_FORWARD"]=1029; b["HOT_SAVE_STATE"]=1031; b["HOT_LOAD_STATE"]=1030
            b["HOT_QUIT"]=1033; b["TOUCH_CURSOR_PRESS"]=1036  # R3 (M8d T3)
            # M8c T3 4: stylus on the right stick (a2/a3; DraStic 1152 + axis
            # positive, 1216 + axis negative), the vertical d-pad on the left
            b["TOUCH_CURSOR_RIGHT"]=1154; b["TOUCH_CURSOR_LEFT"]=1218
            b["TOUCH_CURSOR_DOWN"]=1155; b["TOUCH_CURSOR_UP"]=1219
            b["VERTICAL_UP"]=1216; b["VERTICAL_DOWN"]=1152; b["VERTICAL_LEFT"]=1153; b["VERTICAL_RIGHT"]=1217
            v["frameskip_type"]=2; v["frameskip_value"]=1; v["safe_frameskip"]=0; v["threaded_3d"]=1
            v["screen_swap"]=0; v["unzip_roms"]=1
        }
        match($0, /^controls_b\[CONTROL_INDEX_[A-Z0-9_]+\]/) {
            k = substr($0, 26, RLENGTH - 26)
            if (k in b) { print "controls_b[CONTROL_INDEX_" k "] = " b[k]; next }
        }
        { split($0, kv, " = "); if (kv[1] in v) { print kv[1] " = " v[kv[1]]; next } }
        { print }
        END { print "enable_autosavestate = 1"; print "layout_index = 8"; print "theme_index = 0" }' > "$acfg/drastic.cfg"
    grep -q "^controls_b\[CONTROL_INDEX_HOT\] = 1034$" "$acfg/drastic.cfg" || { echo "control mapping failed" >&2; exit 1; }
    cat > "$acfg/settings.json" <<'JSON'
{
  "pen":5,
  "theme":0,
  "mode":8,
  "alpha":2,
  "position":2,
  "border":3,
  "overlay":1,
  "lang":"english",
  "menu_c0":"0xffffff",
  "menu_c1":"0x404040",
  "menu_c2":"0x004000",
  "states":"",
  "menu_bg":0,
  "menu_cursor":1,
  "pixel_filter":1
}
JSON
    "$0" pad; du -sh "$a" ;;
pad)
    a=$repo/build/m8/advdrastic/tree/opt/muos/share/emulator/drastic gfx=$repo/build/phase4/graphics-config
    # the addresses in muos-drastic-pad.c belong to this build of the hook
    echo "ffa77841f7537f4474bb6128d769ecc36bdf2359a96815c0d6d365579b3fef07  $a/libs/libadvdrastic.so" | sha256sum -c --quiet
    podman run --rm --network=none --read-only --cap-drop=all --security-opt=no-new-privileges \
        --userns=keep-id --tmpfs /tmp:rw,nosuid,nodev \
        -v "$gfx/output/host:/work/graphics-config/output/host:ro,z" \
        -v "$repo/port/utils:/src:ro,z" -v "$a/libs:/out:rw,z" "$(cat "$repo/build/phase4/rootfs-container.iid")" sh -euc '
        /work/graphics-config/output/host/bin/aarch64-buildroot-linux-gnu-gcc -mcpu=cortex-a35 -std=c11 -O2 -pipe \
            -Wall -Wextra -Werror -fstack-protector-strong -D_FORTIFY_SOURCE=2 -fno-ident -shared -fPIC \
            /src/muos-drastic-pad.c -o /out/pad.tmp -ldl -Wl,-z,relro,-z,now -s
        chmod 644 /out/pad.tmp; mv /out/pad.tmp /out/muos-drastic-pad.so'
    (cd "$a" && find . -type f | sort | xargs -d '\n' sha256sum) > "$repo/build/m8/advdrastic/SHA256SUMS"
    ls -l "$a/libs/muos-drastic-pad.so" ;;
*) sed -n '3,33p' "$0"; exit 2 ;;
esac
