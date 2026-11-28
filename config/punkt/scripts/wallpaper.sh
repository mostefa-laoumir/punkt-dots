#!/usr/bin/env bash
# wallpaper.sh [rings|grid|arc|plain]  -- set a Punkt wallpaper on every monitor at
# its own resolution. With no argument, shows a menu (which also offers your
# own pictures through the original selector).
D="$HOME/Pictures/wallpapers/punkt/current"   # "current" points at the dark or light set
name="$1"
D2="$HOME/.config/punkt/scripts"
if [[ -z $name ]]; then
    pkill -x rofi && exit 0
    name=$(printf 'Live clock\nRings\nGrid\nArc\nMy own pictures\n' | rofi -dmenu -i -p WALL | tr 'A-Z' 'a-z')
    [[ -z $name ]] && exit 0
    [[ $name == "live clock" ]] && exec "$D2/desk.sh" on
    "$D2/desk.sh" off          # a still wallpaper replaces the live clock
    [[ $name == "my own pictures" ]] && exec "$HOME/.config/hypr/UserScripts/WallpaperSelect.sh"
fi
pgrep -x swww-daemon >/dev/null || { swww-daemon --format xrgb & sleep 0.5; }
hyprctl monitors -j | python3 -c '
import json, sys
for m in json.load(sys.stdin):
    w, h = m["width"], m["height"]
    if m.get("transform", 0) % 2: w, h = h, w
    print(m["name"], "2560x1080" if w / h > 2 else "1920x1080")' |
while read -r out size; do
    swww img -o "$out" "$D/punkt-$name-$size.png" --transition-type fade --transition-duration 0.6
done
echo "$name" > "$HOME/.config/punkt/wallpaper"
