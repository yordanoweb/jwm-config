#!/usr/bin/env bash
# Jump to the previously focused window, on any desktop.
#   focus.sh watch   record focus changes (started by autostart.sh)
#   focus.sh prev    activate the previously focused window

dir=${XDG_RUNTIME_DIR:-/tmp}
hist="$dir/jwm-focus-history"

case $1 in
watch)
    exec 9>"$dir/jwm-focus.lock"
    flock -n 9 || exit 0
    : > "$hist"
    xprop -spy -root _NET_ACTIVE_WINDOW | while read -r line; do
        # Record only focus that lasts, to skip windows merely passed through
        while read -r -t 0.3 next; do line=$next; done
        id=${line##* }
        [[ $id == 0x* ]] && ((id != 0)) || continue
        { echo $((id)); grep -vx $((id)) "$hist" | head -n 19; } > "$hist.tmp"
        mv "$hist.tmp" "$hist"
    done
    ;;
prev)
    cur=$(xdotool getactivewindow 2>/dev/null)
    windows=$(wmctrl -l)
    while read -r id; do
        ((id == ${cur:-0})) && continue
        desk=$(awk -v w="$(printf '0x%08x' "$id")" '$1 == w {print $2}' <<<"$windows")
        [[ -n $desk ]] || continue        # closed window
        ((desk >= 0)) && wmctrl -s "$desk"
        wmctrl -i -a "$(printf '0x%08x' "$id")"
        exit
    done < "$hist"
    ;;
esac
