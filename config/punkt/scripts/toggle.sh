#!/usr/bin/env bash
# Control-centre switches.  toggle.sh NAME          -> flip it
#                           toggle.sh NAME status   -> prints true / false
name="$1"; want="${2:-flip}"
tf() { "$@" >/dev/null 2>&1 && echo true || echo false; }

state() {
    case "$name" in
        wifi)     tf test "$(nmcli -t -f WIFI general)" = enabled ;;
        bt)       tf bash -c "bluetoothctl show | grep -q 'Powered: yes'" ;;
        night)    tf pgrep -x hyprsunset ;;
        silent)   swaync-client -D 2>/dev/null || echo false ;;
        awake)    "$HOME/.config/punkt/scripts/awake.sh" status ;;
        mic)      pamixer --default-source --get-mute 2>/dev/null || echo false ;;
        airplane) tf bash -c "! rfkill -n -o SOFT | grep -q unblocked" ;;
        game)     tf test "$(hyprctl getoption animations:enabled | awk 'NR==1{print $2}')" = false ;;
    esac
}

[[ $want == status ]] && { state; exit 0; }
on=$(state)
case "$name" in
    wifi)     [[ $on == true ]] && nmcli radio wifi off || nmcli radio wifi on ;;
    bt)       if [[ $on == true ]]; then bluetoothctl power off; else rfkill unblock bluetooth; sleep 0.3; bluetoothctl power on; fi ;;
    night)    "$HOME/.config/hypr/scripts/Hyprsunset.sh" toggle ;;
    silent)   swaync-client -d -sw ;;
    awake)    "$HOME/.config/punkt/scripts/awake.sh" toggle ;;
    mic)      pamixer --default-source -t ;;
    airplane) [[ $on == true ]] && rfkill unblock all || rfkill block all ;;
    game)     if [[ $on == true ]]; then hyprctl reload
              else hyprctl eval 'hl.config({ animations = { enabled = false }, general = { gaps_in = 0, gaps_out = 0 }, decoration = { rounding = 0 } })'; fi ;;
esac >/dev/null 2>&1
