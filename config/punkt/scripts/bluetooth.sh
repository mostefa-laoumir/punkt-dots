#!/usr/bin/env bash
# Bluetooth picker: turn it on/off, connect or disconnect a paired device.
M="$HOME/.config/punkt/scripts/menu.sh"
say() { notify-send -e -a Punkt -h string:x-canonical-private-synchronous:punkt-bt "Bluetooth" "$1"; }
pkill -x rofi && exit 0

if ! bluetoothctl show | grep -q 'Powered: yes'; then
    c=$(printf 'Turn Bluetooth on\nBluetooth settings\n' | "$M" BT)
    case "$c" in
        "Turn Bluetooth on")  rfkill unblock bluetooth; bluetoothctl power on >/dev/null && say "On" ;;
        "Bluetooth settings") blueman-manager & ;;
    esac
    exit 0
fi

macs=(); rows=()
while read -r _ mac name; do
    [[ -z $mac ]] && continue
    state="paired"
    bluetoothctl info "$mac" | grep -q 'Connected: yes' && state="connected"
    macs+=("$mac"); rows+=("$(printf '%s\t%s' "$name" "$state")")
done < <(bluetoothctl devices Paired)
n=${#rows[@]}
rows+=("Pair a new device" "Turn Bluetooth off")

i=$(printf '%s\n' "${rows[@]}" | "$M" BT -format i)
[[ -z $i || $i -lt 0 ]] && exit 0
if (( i == n )); then blueman-manager & exit 0; fi
if (( i == n + 1 )); then bluetoothctl power off >/dev/null && say "Off"; exit 0; fi

mac="${macs[$i]}"; name="${rows[$i]%%$'\t'*}"
if [[ ${rows[$i]} == *connected ]]; then
    bluetoothctl disconnect "$mac" >/dev/null && say "Disconnected $name"
else
    say "Connecting to $name"
    timeout 15 bluetoothctl connect "$mac" >/dev/null && say "Connected to $name" || say "Could not connect to $name"
fi
