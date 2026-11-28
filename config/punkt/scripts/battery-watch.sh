#!/usr/bin/env bash
# Warns once at 20% and once at 10% while on battery.
exec 9>"$XDG_RUNTIME_DIR/punkt-battery.lock"; flock -n 9 || exit 0
B=/sys/class/power_supply/BAT1
[[ -r $B/capacity ]] || exit 0
warned=100
while sleep 60; do
    cap=$(<"$B/capacity"); st=$(<"$B/status")
    if [[ $st != Discharging ]]; then warned=100; continue; fi
    for t in 10 20; do
        if (( cap <= t && warned > t )); then
            u=normal; (( t == 10 )) && u=critical
            notify-send -a Punkt -u "$u" -h boolean:SWAYNC_BYPASS_DND:true "Battery ${cap}%" "Plug in the charger."
            warned=$t; break
        fi
    done
done
