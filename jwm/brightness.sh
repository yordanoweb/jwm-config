#!/usr/bin/env bash
# Screen brightness with a notification.  Usage: brightness.sh <up|down>
# Replaces Openbox's ob-brightness, whose xbacklight call fails without the
# Intel X driver.

case $1 in
    up)   step=+10% ;;
    down) step=10%- ;;
    *)    echo "usage: brightness.sh <up|down>" >&2; exit 1 ;;
esac

# -n 1: never dim all the way to a black screen
brightnessctl -q -c backlight --min-value=1 set "$step" || exit
level=$(brightnessctl -m -c backlight | cut -d, -f4)
dunstify -u low -h string:x-dunst-stack-tag:obbacklight \
    -i "/usr/share/archcraft/icons/dunst/brightness-100.png" "Brightness : $level"
