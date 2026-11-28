#!/usr/bin/env bash
# Prints the bar state of workspace $1 as Waybar JSON (see ws-daemon.py).
read -r -a st < "${XDG_RUNTIME_DIR:-/tmp}/punkt-ws" 2>/dev/null
s="${st[$(( $1 - 1 ))]:-hidden}"
[[ $s == hidden ]] && { echo '{"text":"","class":"hidden"}'; exit 0; }
printf '{"text":"•","class":"%s","tooltip":"Workspace %s"}\n' "$s" "$1"
