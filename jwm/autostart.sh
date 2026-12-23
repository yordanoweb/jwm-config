#!/bin/bash

function run {
  if ! pgrep $1 ;
  then
    $@&
  fi
}

#change your keyboard if you need it
#setxkbmap -layout be

#Some ways to set your wallpaper besides variety or nitrogen
#feh --bg-scale ~/.config/bspwm/wall.png &
#feh --bg-scale /usr/share/backgrounds/arcolinux/escape-to-italy-1920x1200.jpg &
#feh --randomize --bg-fill ~/Képek/*
#feh --randomize --bg-fill ~/Dropbox/Apps/Desktoppr/*

# Start with US International (AltGr); keep alternate_xkb_layout state in sync
setxkbmap -layout us -variant altgr-intl
echo "us-altgr-intl" > "${XDG_RUNTIME_DIR:-/tmp}/keyboard-layout.state"

# Defaults shared with the other window managers
"$HOME/bin/environment.sh"

# GTK theme, icons, font and cursor from the Openbox theme
"$HOME/.config/jwm/gtk-theme.sh" &

# Focus history for Super+Tab
"$HOME/.config/jwm/focus.sh" watch &

run "xsetroot -cursor_name left_ptr"
run "lookapp --hidden"
run "sxhkd -c ~/.config/jwm/sxhkd/sxhkdrc "
run "nm-applet"
run "pamac-tray" 
run "xfce4-power-manager"
run "compton --config $HOME/.config/jwm/compton.conf"
/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 &
/usr/lib/xfce4/notifyd/xfce4-notifyd &
#run caffeine &
#run vivaldi-stable &
#run firefox &
#run thunar &
#run dropbox &
#run insync start &
#run discord &
#run spotify &
#run atom &
