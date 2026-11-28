#!/usr/bin/env bash
# Click any pixel; its hex colour is copied to the clipboard.
c=$(hyprpicker -a -f hex 2>/dev/null) || exit 0
[[ -n $c ]] && notify-send -e -a Punkt "Colour copied" "$c"
