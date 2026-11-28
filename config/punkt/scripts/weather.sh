#!/usr/bin/env bash
# Prints "TEMP|CONDITION" for the desktop clock, e.g. "6°|CLEAR SKY".
# Uses the weather script that came with the dots (Open-Meteo); it keeps its
# result in ~/.cache/.weather_cache. Pass "refresh" to fetch new data first.
C="$HOME/.cache/.weather_cache"
if [[ $1 == refresh ]]; then
    timeout 25 "$HOME/.config/hypr/UserScripts/WeatherWrap.sh" >/dev/null 2>&1
fi
[[ -r $C ]] || { echo "|"; exit 0; }
cond=$(sed -n 2p "$C" | LC_ALL=C sed 's/[^ -~]//g; s/^ *//; s/ *$//' | tr 'a-z' 'A-Z')
temp=$(sed -n 3p "$C" | grep -o -E -- '-?[0-9]+°' | head -1)
echo "${temp}|${cond}"
