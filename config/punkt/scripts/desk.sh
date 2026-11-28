#!/usr/bin/env bash
# Live desktop clock (rings + time + date + weather) drawn over the wallpaper.
#   desk.sh on | off | toggle | start     ("start" = at login, only if it was on)
STATE="$HOME/.config/punkt/desk-clock"
run()  { pgrep -f '^(/usr/bin/)?qs -c punkt-desk$' >/dev/null || setsid qs -c punkt-desk >/dev/null 2>&1 & }
stop() { pkill -f '^(/usr/bin/)?qs -c punkt-desk$' 2>/dev/null; true; }
case "$1" in
    on)     echo on > "$STATE";  "$HOME/.config/punkt/scripts/wallpaper.sh" plain; run ;;
    off)    echo off > "$STATE"; stop ;;
    toggle) [[ $(cat "$STATE" 2>/dev/null) == on ]] && exec "$0" off || exec "$0" on ;;
    start)  [[ $(cat "$STATE" 2>/dev/null) == on ]] && run ;;
esac
