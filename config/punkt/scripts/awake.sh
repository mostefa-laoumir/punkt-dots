#!/usr/bin/env bash
# Keep awake: stops the screen from dimming/locking by pausing hypridle.
# awake.sh toggle | status
case "$1" in
    toggle)
        if pgrep -x hypridle >/dev/null; then
            pkill -x hypridle
            notify-send -e -a Punkt -h string:x-canonical-private-synchronous:punkt-awake "Keep awake" "On. The screen will not sleep."
        else
            setsid hypridle >/dev/null 2>&1 &
            notify-send -e -a Punkt -h string:x-canonical-private-synchronous:punkt-awake "Keep awake" "Off."
        fi ;;
    status) pgrep -x hypridle >/dev/null && echo false || echo true ;;
esac
