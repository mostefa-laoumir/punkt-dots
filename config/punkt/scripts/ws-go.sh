#!/usr/bin/env bash
# ws-go.sh N | next | prev  -- switch workspace (Hyprland 0.57 Lua dispatch).
# A workspace number must be passed as a number, not a string.
case "$1" in
    next) t="'e+1'" ;;
    prev) t="'e-1'" ;;
    *)    t="$(( $1 ))" ;;
esac
hyprctl eval "hl.dispatch(hl.dsp.focus({ workspace = $t }))" >/dev/null
