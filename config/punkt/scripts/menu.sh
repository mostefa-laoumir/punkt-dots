#!/usr/bin/env bash
# menu.sh PROMPT [extra rofi args]  -- Punkt dmenu on the focused monitor.
p="$1"; shift
exec rofi -dmenu -i -p "$p" "$@"
