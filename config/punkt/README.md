# Punkt

Black, white, one red, dot-matrix type. Applied 2026-11-28 on top of the
JaKooLit Hyprland dots.

- Colours: `#000000` `#2a2a2a` `#8b8b8b` `#ededed` `#e0261c`
- Fonts: Doto (clocks, typed text), Space Grotesk (UI), JetBrains Mono (labels, terminal)
- Scripts: `~/.config/punkt/scripts/` (actions menu, Wi-Fi / Bluetooth pickers,
  recording, switches, volume pill, workspace dots, wallpapers)
- Wallpapers: `~/Pictures/wallpapers/punkt/` — `scripts/wallpaper.sh rings|grid|arc`
- Undo everything: `~/.config/punkt/restore-old-look.sh`
  (original files are in `~/.config/rice-backup-20261128/`)

Where each part lives:

| Part | File |
| --- | --- |
| Window borders, gaps, motion | `hypr/lua/settings.lua`, `hypr/lua/colors.lua` |
| Bar | `waybar/configs/[TOP] Punkt`, `waybar/style/Punkt.css` |
| Launcher and menus | `rofi/themes/punkt.rasi`, `rofi/config.rasi` |
| Control centre, notifications | `swaync/config.json`, `swaync/style.css` |
| Power menu | `wlogout/layout`, `wlogout/style.css` |
| Lock screen | `hypr/hyprlock.conf` |
| Login screen | `/usr/share/sddm/themes/simple_sddm_2/theme.conf` |
| Terminal | `kitty/punkt.conf` |
| Prompt | `~/.oh-my-zsh/custom/themes/punkt.zsh-theme` |
| GTK / Qt colours | `gtk-3.0/gtk.css`, `gtk-4.0/gtk.css`, `qt6ct/colors/Punkt.conf` |

## Live desktop clock

`~/.config/quickshell/punkt-desk/shell.qml` draws the rings as a clock (seconds,
minutes, hours of the day) with time, date and weather in the centre, on a layer
above the wallpaper and below windows. `scripts/desk.sh on|off|toggle`; it
starts at login if left on. Weather comes from the dots' own
`hypr/UserScripts/WeatherWrap.sh` (Open-Meteo), refreshed every 15 minutes.

## Terminal logo

`fastfetch/punkt-logo.gif` is built by `scripts/make-logo-gif.py` from the letter
shapes and `NAME` in `scripts/fetch.py`; kitty animates it by itself.

## Light / dark

`scripts/theme.sh light|dark|toggle` (Super + T). Light is the dark theme with
every grey inverted, applied in place to the files listed at the top of that
script, so switching twice restores them exactly. Wallpapers, the terminal logo
and the power-menu icons exist in both versions and are switched by symlink.
