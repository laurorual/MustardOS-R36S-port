# SPDX-License-Identifier: MIT
# shellcheck shell=sh disable=SC2154 # run, dir1, dir2 and file are the caller's
# Zipped disc games (issue #25, decision 125), for muos-frontend and muos-disc,
# which set run=/run/muos and say().
# A message on the screen until message_off: muxmessage (it forks) stays while
# its live file is there and shows that file's first line when it changes.
message_on() {
    printf '%s\n' "$1" > "$run/message.live"
    /opt/muos/frontend/module/muxmessage 0 "$1" -l "$run/message.live" > /dev/null 2>&1
    for _ in 1 2 3 4; do sleep 0.5; printf '%s\n' "$1" > "$run/message.live"; done
}
message_off() {
    rm -f "$run/message.live"
    for _ in 1 2 3 4 5 6 7 8 9 10; do pidof muxmessage > /dev/null || return 0; sleep 0.2; done
    killall -q -KILL muxmessage
}
# T TEXT: TEXT in the menu's language (/usr/share/muos-r35s/task-text)
T() {
    t=$(awk -F '\t' -v k="$1" '$1 == k { print $2; exit }' \
        "/usr/share/muos-r35s/task-text/$(cat /opt/muos/config/settings/general/language 2>/dev/null).txt" 2>/dev/null)
    printf '%s' "${t:-$1}"
}
# Issue #25: DavStation and YabaSanshiro open no .zip or .7z (Pickles unpacks
# them itself).
# unpack_disc ARCHIVE: its disc goes to MUOS/cache/disc/SYSTEM/ARCHIVE/ of the
# same card and stays there (.source: what it was made from; its date is the
# last start); $disc = the file to run. Empty: no disc in it, damaged, or no
# room. An archive the player gave up in the menu's question (disc_remove,
# muxshare.c ask_unpack) is replaced by its disc.
unpack_disc() {
    disc=; root=${dir1%/}; root=${root%/*}/MUOS/cache/disc; d2=${dir2#/}
    cache=$root/${d2:+$d2/}$file; info=$run/disc.info
    drop=$(cat "$run/disc_remove" 2>/dev/null); rm -f "$run/disc_remove"
    muarchive disc "$1" "$info" || { say "no disc image in $1"; unpack_failed; return 1; }
    { read -r entry; read -r bytes; read -r others; } < "$info"; rm -f "$info"
    # its .source: the archive and the entry that are unpacked there now
    if [ "$(head -n 2 "$cache/.source" 2>/dev/null)" != "$1
$entry" ]; then
        message_on "$(T 'Unpacking the game')\n\n$(T 'Please wait...')"
        disc_room "$root" "$cache" $((bytes / 1024 + 65536))
    fi
    disc=$(muarchive unpack "$1" "$entry" "$cache")
    message_off
    if [ ! -f "$disc" ]; then
        say "not unpacked: $1 ($entry; $(df -h "${dir1%/}" | awk 'END { print $4 }') free)"
        # the menu asks again when there is no folder
        disc=; rmdir "$cache" 2>/dev/null; unpack_failed; return 1
    fi
    touch "$cache/.source"
    say "unpacked $disc"
    [ "$drop" != "$1" ] || [ "$others" != 0 ] || replace_archive "$1"
    return 0
}
unpack_failed() { message_on "$(T 'This game could not be unpacked. Is there enough free space?')"; sleep 4; message_off; }
# disc_room ROOT KEEP KIB: until KIB are free, the copy not played for the
# longest time goes. Its empty folder stays: the menu asked about that game
# already. A copy whose archive is gone is the only one left of its game: it
# never goes here, the menu asks (muos-disc orphans).
disc_room() {
    mkdir -p "$1" || return 1
    while [ "$(df -Pk "$1" | awk 'END { print $4 }')" -lt "$3" ]; do
        x=$(find "$1" -name .source ! -path "$2/*" -exec ls -1tr {} + | while read -r x; do
            x=${x%/*}; [ ! -e "$(archive_of "$x")" ] || { printf '%s\n' "$x"; break; }
        done)
        [ -n "$x" ] || return 1
        say "room: $x"
        rm -rf "$x"; mkdir "$x"
    done
}
# archive_of COPY: where its archive is, by the place of the copy (a card may
# be in the other slot than when it was made)
archive_of() { printf '%s/ROMS/%s' "${1%%/MUOS/cache/disc/*}" "${1#*/MUOS/cache/disc/}"; }
# replace_archive ARCHIVE: the files of $cache take its place in the games'
# folder. The one to run keeps the archive's name, so pictures, settings and
# the memory card stay with the game; the archive goes last.
replace_archive() {
    to=${1%/*} stem=${1##*/}; stem=${stem%.*}; old=${disc##*/}; old=${old%.*}; ext2=${disc##*.}; moved=$run/disc.moved
    : > "$moved"; main=0
    mkdir -p "$to"
    for pass in look move; do
        # without its .source a half moved copy is made anew (power cut)
        [ $pass = look ] || { [ ! -e "$cache/.source" ] || mv "$cache/.source" "$cache/.moving"; sync; }
        # the one to run last: until then the move can go on after a power cut
        for x in "$cache"/* "$disc"; do
            [ "$x" != "$disc" ] || { main=$((main + 1)); [ $((main % 2)) = 0 ] || continue; }
            n=${x##*/}
            case $ext2 in
                # these name each other by their common name
                [cC][cC][dD] | [mM][dD][sS]) case $n in "$old".*) n=$stem.${n##*.} ;; esac ;;
                *) [ "$x" != "$disc" ] || n=$stem.$ext2 ;;
            esac
            if [ $pass = look ]; then
                [ -f "$x" ] && [ ! -e "$to/$n" ] || { say "the archive stays: $n is in $to"; return 1; }
            elif mv "$x" "$to/$n"; then
                printf '%s\n%s\n' "$to/$n" "$x" >> "$moved"
            else
                say "the archive stays: $n not moved"
                while read -r a && read -r x; do mv "$a" "$x"; done < "$moved"
                mv "$cache/.moving" "$cache/.source"
                return 1
            fi
        done
    done
    disc=$to/$stem.$ext2
    sync
    rm -f "$1"; rm -rf "$cache"; sync
    say "replaced $1 by $disc"
    content=$disc; rename_records "$1" "$disc"; file=${disc##*/}
}
# rename_records OLD NEW: history, collections, the start record and the play
# time of a game whose file has another name ending now
rename_records() {
    for x in $run/storage/info/history $run/storage/info/collection /opt/muos/share/info/content; do
        find "$x/" -name '*.cfg' -exec grep -lF -e "${1##*/}" {} + 2>/dev/null
    done | while read -r x; do
        O=$1 N=$2 awk 'BEGIN { o = ENVIRON["O"]; n = ENVIRON["N"]; p = o; q = n; sub(/.*\//, "", p); sub(/.*\//, "", q) }
            $0 == o { $0 = n } $0 == p { $0 = q } { print }' "$x" > "$run/record.new" && cat "$run/record.new" > "$x"
    done
    rm -f "$run/record.new"
    t=$run/storage/info/track a=$t/$(track_key "$1").json x=$t/$(track_key "$2").json
    [ -f "$a" ] && [ ! -e "$x" ] || return 0
    O=$1 N=$2 K=$(track_name "$1") Q=$(track_name "$2") awk '
        function put(o, n, i) { i = index($0, o); if (i) $0 = substr($0, 1, i - 1) n substr($0, i + length(o)) }
        { put("\"key\":\"" ENVIRON["K"] "\"", "\"key\":\"" ENVIRON["Q"] "\"")
          put("\"path\":\"" ENVIRON["O"] "\"", "\"path\":\"" ENVIRON["N"] "\""); print }' "$a" > "$x" && rm -f "$a"
}
track_name() { printf '%s' "${1#*/ROMS/}" | LC_ALL=C tr 'A-Z' 'a-z'; }
# mutrack's name for a record (activity_key_hash): FNV-1a of SYSTEM/FILE in
# small letters
track_key() {
    h=2166136261
    for b in $(track_name "$1" | od -An -v -tu1); do h=$(((h ^ b) * 16777619 & 4294967295)); done
    printf '%08X' "$h"
}
