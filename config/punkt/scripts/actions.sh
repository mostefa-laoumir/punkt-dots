#!/usr/bin/env bash
# Actions menu (Super + X, or the :: on the bar). Type what you want to do.
pkill -x rofi && exit 0
H="$HOME/.config/hypr/scripts"; U="$HOME/.config/hypr/UserScripts"; P="$HOME/.config/punkt/scripts"

items=(
"Screenshot an area|SUPER  SHIFT  S|$H/ScreenShot.sh --swappy"
"Screenshot this screen|SUPER  PRINT|$H/ScreenShot.sh --now"
"Record the screen (start / stop)||$P/record.sh"
"Pick a colour||$P/pick-colour.sh"
"Clipboard history|SUPER  ALT  V|$H/ClipManager.sh"
"Wi-Fi networks||$P/wifi.sh"
"Bluetooth devices||$P/bluetooth.sh"
"Sound mixer||pavucontrol"
"Monitor layout||nwg-displays"
"Night light|SUPER  N|$H/Hyprsunset.sh toggle"
"Silent mode||swaync-client -d -sw"
"Keep awake||$P/awake.sh toggle"
"Game mode|SUPER  SHIFT  G|$H/GameMode.sh"
"Light / dark theme|SUPER  T|$P/theme.sh toggle"
"Change wallpaper|SUPER  W|$P/wallpaper.sh"
"Desktop clock (on / off)||$P/desk.sh toggle"
"Emoji|SUPER  ALT  E|$H/RofiEmoji.sh"
"Calculator|SUPER  ALT  C|$U/RofiCalc.sh"
"Control centre|SUPER  SHIFT  N|swaync-client -t -sw"
"Task manager||kitty -e btop"
"Appearance settings||nwg-look"
"Keyboard shortcuts|SUPER  H|$P/keys.sh"
"Lock|CTRL  ALT  L|$H/LockScreen.sh"
"Power menu|CTRL  ALT  P|$H/Wlogout.sh"
)

i=$(for it in "${items[@]}"; do
        IFS='|' read -r label key _ <<<"$it"
        printf '%s\t<span font_family="JetBrainsMono Nerd Font" size="small" alpha="60%%">%s</span>\n' "$label" "$key"
    done | rofi -dmenu -i -markup-rows -p DO -format i -theme-str 'listview { lines: 11; } element-text { tab-stops: [ 370px ]; }')
[[ -z $i || $i -lt 0 ]] && exit 0
cmd="${items[$i]##*|}"
sleep 0.15
setsid bash -c "$cmd" >/dev/null 2>&1 &
