#!/usr/bin/env bash
# Wi-Fi picker: list networks, connect to the one you choose.
M="$HOME/.config/punkt/scripts/menu.sh"
say() { notify-send -e -a Punkt -h string:x-canonical-private-synchronous:punkt-net "Wi-Fi" "$1"; }
pkill -x rofi && exit 0

if [[ $(nmcli -t -f WIFI general) != enabled ]]; then
    c=$(printf 'Turn Wi-Fi on\nNetwork settings\n' | "$M" WIFI)
    case "$c" in
        "Turn Wi-Fi on")    nmcli radio wifi on && say "On" ;;
        "Network settings") nm-connection-editor & ;;
    esac
    exit 0
fi

mapfile -t raw < <(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan auto 2>/dev/null)
ssids=(); rows=()
declare -A seen
for line in "${raw[@]}"; do
    IFS=: read -r inuse signal sec ssid <<<"${line//\\:/$'\x01'}"
    ssid="${ssid//$'\x01'/:}"
    [[ -z $ssid || -n ${seen[$ssid]} ]] && continue
    seen[$ssid]=1
    mark=""; [[ $inuse == "*" ]] && mark="  connected"
    lock="open"; [[ -n $sec && $sec != "--" ]] && lock="locked"
    ssids+=("$ssid")
    rows+=("$(printf '%s\t%s%%  %s%s' "$ssid" "$signal" "$lock" "$mark")")
done
n=${#rows[@]}
rows+=("Turn Wi-Fi off" "Network settings")

i=$(printf '%s\n' "${rows[@]}" | "$M" WIFI -format i)
[[ -z $i || $i -lt 0 ]] && exit 0
if (( i == n )); then nmcli radio wifi off && say "Off"; exit 0; fi
if (( i == n + 1 )); then nm-connection-editor & exit 0; fi

ssid="${ssids[$i]}"
if nmcli -t -f NAME connection show | grep -Fxq -- "$ssid"; then
    out=$(nmcli connection up id "$ssid" 2>&1) && say "Connected to $ssid" || say "Could not connect to $ssid: ${out##*: }"
    exit 0
fi
if [[ ${rows[$i]} == *locked* ]]; then
    pw=$("$M" PASSWORD -password -l 0 < /dev/null)
    [[ -z $pw ]] && exit 0
    out=$(nmcli device wifi connect "$ssid" password "$pw" 2>&1) && say "Connected to $ssid" || say "Could not connect to $ssid: ${out##*: }"
else
    out=$(nmcli device wifi connect "$ssid" 2>&1) && say "Connected to $ssid" || say "Could not connect to $ssid: ${out##*: }"
fi
