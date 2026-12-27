#!/usr/bin/env bash
# Apply the GTK appearance of the Openbox theme in JWM.
# Uses xsettingsd: unlike xfsettingsd it leaves the keyboard layout alone.
source "$HOME/.config/openbox/themes/default/theme.bash"

conf="${XDG_RUNTIME_DIR:-/tmp}/jwm-xsettingsd.conf"
cat > "$conf" <<CONF
Net/ThemeName "$gtk_theme"
Net/IconThemeName "$icon_theme"
Gtk/FontName "$gtk_font"
Gtk/CursorThemeName "$cursor_theme"
CONF

pkill -x xsettingsd
pkill -x xfsettingsd
setsid -f xsettingsd -c "$conf" >/dev/null 2>&1

XCURSOR_THEME="$cursor_theme" xsetroot -cursor_name left_ptr

# Battery icons for xfce4-power-manager. GTK paints symbolic SVGs black in the
# tray, so use light PNG copies. Win11 also has no "full and charging" icon,
# which shows up as a forbidden sign.
src="/usr/share/icons/$icon_theme/status/symbolic"
dir="$HOME/.local/share/icons/$icon_theme/status/symbolic"
if [[ -d $src ]]; then
    mkdir -p "$dir"
    rm -f "$dir"/battery-level-*-symbolic.svg
    for svg in "$src"/battery-level-*-symbolic.svg; do
        png="${svg##*/}"
        rsvg-convert -w 36 -h 36 "$svg" -o "$dir/${png%.svg}.png"
    done
    full="$dir/battery-level-100-charging-symbolic.png"
    [[ -e $full ]] || cp "$dir/battery-level-100-charged-symbolic.png" "$full"
fi
