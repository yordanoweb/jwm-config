#!/usr/bin/env bash
# Window tiling for JWM, replicating the Openbox rc.xml shortcuts.
# Usage: tile.sh <action>          (see the case statement below)
#        tile.sh send <next|prev|N>
#        tile.sh nudge <left|right|up|down>
#        tile.sh resize <left|right|up|down>

# Gaps, matching the Openbox <margins> (no top panel in JWM)
GAP_TOP=10 GAP_BOTTOM=10 GAP_LEFT=10 GAP_RIGHT=10

win=${TILE_WINDOW:-$(xdotool getactivewindow 2>/dev/null)}
[[ -n $win ]] || exit 0
type=$(xprop -id "$win" _NET_WM_WINDOW_TYPE)
[[ $type == *_DOCK* || $type == *_DESKTOP* ]] && exit 0

if [[ $1 == send ]]; then
    read -r cur count < <(wmctrl -d | awk '$2 == "*" {c = $1} END {print c, NR}')
    case $2 in
        next) to=$(((cur + 1) % count)) ;;
        prev) to=$(((cur + count - 1) % count)) ;;
        *)    to=$(($2 - 1)) ;;
    esac
    ((to >= 0 && to < count)) || exit 0
    wmctrl -i -r "$win" -t "$to" && wmctrl -s "$to"
    exit
fi

if [[ $1 == nudge ]]; then
    case $2 in
        left)  dx=-10 dy=0 ;;
        right) dx=10 dy=0 ;;
        up)    dx=0 dy=-10 ;;
        down)  dx=0 dy=10 ;;
        *)     exit 1 ;;
    esac
    eval "$(xdotool getwindowgeometry --shell "$win")"
    read -r fl ft < <(xprop -id "$win" _NET_FRAME_EXTENTS | awk -F'[=,]' '{print $2+0, $4+0}')
    wmctrl -i -r "$win" -e "1,$((X - fl + dx)),$((Y - ft + dy)),$WIDTH,$HEIGHT"
    exit
fi

# Resize by 10px keeping the top-left corner: right/down grow, left/up shrink
if [[ $1 == resize ]]; then
    case $2 in
        left)  dw=-10 dh=0 ;;
        right) dw=10 dh=0 ;;
        up)    dw=0 dh=-10 ;;
        down)  dw=0 dh=10 ;;
        *)     exit 1 ;;
    esac
    eval "$(xdotool getwindowgeometry --shell "$win")"
    read -r fl ft < <(xprop -id "$win" _NET_FRAME_EXTENTS | awk -F'[=,]' '{print $2+0, $4+0}')
    w=$((WIDTH + dw)) h=$((HEIGHT + dh))
    wmctrl -i -r "$win" -e "1,$((X - fl)),$((Y - ft)),$((w > 100 ? w : 100)),$((h > 100 ? h : 100))"
    exit
fi

wmctrl -i -r "$win" -b remove,fullscreen
wmctrl -i -r "$win" -b remove,maximized_vert,maximized_horz
if [[ $1 == max ]]; then
    wmctrl -i -r "$win" -b add,maximized_vert,maximized_horz
    exit
fi
sleep 0.05

eval "$(xdotool getwindowgeometry --shell "$win")"   # X Y WIDTH HEIGHT (client)
read -r fl fr ft fb < <(xprop -id "$win" _NET_FRAME_EXTENTS | awk -F'[=,]' '{print $2+0, $3+0, $4+0, $5+0}')
read -r wx wy ww wh < <(xprop -root _NET_WORKAREA | awk -F'[=,]' '{print $2+0, $3+0, $4+0, $5+0}')

# Usable area: the monitor holding the window's center, clipped to the work area
cx=$((X + WIDTH / 2)) cy=$((Y + HEIGHT / 2)) found=
while read -r mw mh mx my; do
    if [[ -z $found ]] || ((cx >= mx && cx < mx + mw && cy >= my && cy < my + mh)); then
        found=1
        ax=$((mx > wx ? mx : wx))
        ay=$((my > wy ? my : wy))
        ar=$((mx + mw < wx + ww ? mx + mw : wx + ww))
        ab=$((my + mh < wy + wh ? my + mh : wy + wh))
        ((cx >= mx && cx < mx + mw && cy >= my && cy < my + mh)) && break
    fi
done < <(xrandr --listmonitors | sed -nE 's|.* ([0-9]+)/[0-9]+x([0-9]+)/[0-9]+\+([0-9]+)\+([0-9]+).*|\1 \2 \3 \4|p')
ax=$((ax + GAP_LEFT)) ay=$((ay + GAP_TOP))
aw=$((ar - GAP_RIGHT - ax)) ah=$((ab - GAP_BOTTOM - ay))

# Target frame: size in pixels, position as left/center/right and top/center/bottom
w=$((WIDTH + fl + fr)) h=$((HEIGHT + ft + fb))       # default: keep size
pw() { w=$((aw * $1 / 100)); }
ph() { h=$((ah * $1 / 100)); }
case $1 in
    left)         pw 48;  ph 100; px=l py=t ;;
    right)        pw 49;  ph 100; px=r py=t ;;
    big)          pw 99;  ph 98;  px=c py=c ;;
    center)       pw 60;  ph 80;  px=c py=c ;;
    top)          pw 100; ph 50;  px=l py=t ;;
    bottom)       pw 100; ph 50;  px=l py=b ;;
    half-left)    pw 50;  ph 100; px=l py=t ;;
    half-right)   pw 50;  ph 100; px=r py=t ;;
    move-tl)      px=l py=t ;;
    move-tr)      px=r py=t ;;
    move-bl)      px=l py=b ;;
    move-br)      px=r py=b ;;
    tl)           pw 50;  ph 50;  px=l py=t ;;
    tr)           pw 50;  ph 50;  px=r py=t ;;
    bl)           pw 50;  ph 50;  px=l py=b ;;
    br)           pw 50;  ph 50;  px=r py=b ;;
    *)            echo "unknown action: $1" >&2; exit 1 ;;
esac
case $px in l) x=$ax ;; c) x=$((ax + (aw - w) / 2)) ;; r) x=$((ax + aw - w)) ;; esac
case $py in t) y=$ay ;; c) y=$((ay + (ah - h) / 2)) ;; b) y=$((ay + ah - h)) ;; esac

wmctrl -i -r "$win" -e "1,$x,$y,$((w - fl - fr)),$((h - ft - fb))"
