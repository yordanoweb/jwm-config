# JWM setup: dependencies and file locations

What `.jwmrc` needs, and where each file goes when reusing this config.

## 1. Files in this repo

| Repo file | Install to | Notes |
|---|---|---|
| `.jwmrc` | `~/.jwmrc` | Can be a symlink to the repo |
| `jwm/` | `~/.config/jwm/` | Currently a **copy**: re-copy after editing the repo |
| `jwm/autostart.sh` | `~/.config/jwm/` | Run by `.jwmrc` at startup |
| `jwm/tile.sh` | `~/.config/jwm/` | Tiling, nudging, send to desktop. Executable |
| `jwm/focus.sh` | `~/.config/jwm/` | Super+Tab previous window. Executable |
| `jwm/brightness.sh` | `~/.config/jwm/` | Brightness keys. Executable |
| `jwm/battery.py` | `~/.config/jwm/` | Battery and used/total memory in the tray. Executable |
| `jwm/jwm-icon-paths` | `~/.config/jwm/` | Generates icon paths. Executable |
| `jwm/gtk-theme.sh` | `~/.config/jwm/` | GTK theme, icons, font, cursor. Executable |
| `jwm/rofi-powermenu` | `~/.config/jwm/` | Super+X. Executable |
| `jwm/compton.conf` | `~/.config/jwm/` | Compositor |
| `jwm/sxhkd/sxhkdrc` | `~/.config/jwm/sxhkd/` | Extra hotkeys |

Install:

```sh
ln -s "$PWD/.jwmrc" ~/.jwmrc
mkdir -p ~/.config/jwm && cp -r jwm/. ~/.config/jwm/
```

## 2. Files NOT in this repo (back these up)

| File | Used by | Purpose |
|---|---|---|
| `~/.local/bin/look-centered` | Menu button, right-click, Super+O, Alt+F1 | Opens the Look launcher centered |
| `~/.config/openbox/scripts/rofi-launcher` | Super+D | App launcher |
| `~/.config/openbox/scripts/ob-volume` | Volume and mic keys | Volume control with notification |
| `~/.config/openbox/themes/default/theme.bash` | `gtk-theme.sh` | Theme, icon, font and cursor names |
| `~/.config/openbox/themes/default/rofi/` | launcher, power menu | `launcher.rasi`, `powermenu.rasi`, `confirm.rasi`, `shared/` |
| `~/bin/environment.sh` | `autostart.sh` | Mouse speed, portals, clipboard, monitors, wallpaper |
| `~/bin/alternate_xkb_layout` | Super+F2 | Toggle US-intl / Brazilian keyboard |
| `~/bin/get_battery_percent.py` | `battery.py` | Prints the battery percentage |
| `~/.screenlayout/my-layout.sh` | `environment.sh` | Monitor layout |
| `~/bin/tmux_wins` | `environment.sh` | Startup terminal session |
| `~/.gtkrc-2.0` | `jwm-icon-paths` | Current icon theme |
| `~/Pictures/wallpapers/bible/*.jpg` | `.jwmrc`, `environment.sh` | Wallpapers |

## 3. Programs (Arch package names)

| Area | Packages |
|---|---|
| Window manager | `jwm` |
| Window control | `wmctrl` `xdotool` `xorg-xprop` `xorg-xrandr` |
| X settings and input | `xorg-xsetroot` `xorg-setxkbmap` `xorg-xinput` `xsettingsd` `numlockx` |
| Desktop services | `picom` (provides `compton`) `sxhkd` `network-manager-applet` `xfce4-power-manager` `xfce4-notifyd` `dunst` (`dunstify`) `parcellite` `xdg-desktop-portal` `xdg-desktop-portal-gtk` `librsvg` |
| Launchers and wallpaper | `rofi` `look-bin` (AUR, `lookapp`) `feh` |
| Apps bound to keys | `ghostty` `thunar` `brave-bin` (AUR) `htop` `tmux` |
| Power menu | `betterlockscreen` (AUR) `pulsemixer` `mpc` |
| Volume and brightness keys | `pulsemixer` `brightnessctl` `dunst` |
| Tray battery and memory text | `python` `tk` `python-psutil` |

## 4. Themes and fonts

| Item | Name |
|---|---|
| GTK theme | Arc-Dark |
| Icon theme | Win11-Dark (`archcraft-icons-win11`) |
| Cursor theme | Qogirr |
| Fonts | Noto Sans, Terminess Nerd Font |

## 5. Edit on a new machine

- `.jwmrc` `<RestartCommand>`: hard-coded `/home/<user>/...` wallpaper paths.
- `~/bin/environment.sh`: hard-coded home paths and mouse/touchpad device names (`xinput list`).
- `~/.screenlayout/my-layout.sh`: regenerate with `arandr`.

## 6. Referenced but missing on the current machine

These fail silently; install them or remove the lines.

| Item | Referenced in |
|---|---|
| `xclock` (`xorg-xclock`) | `.jwmrc` clock click |
| `pamac-tray` | `autostart.sh` |
| `/usr/lib/polkit-gnome/...` (`polkit-gnome`) | `autostart.sh` |

`sxhkdrc` also binds many optional apps (variety, vivaldi, termite, atom, ...). Install only those you use.
