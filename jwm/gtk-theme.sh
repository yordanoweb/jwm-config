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
