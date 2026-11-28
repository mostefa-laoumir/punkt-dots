#!/usr/bin/env bash
# Shortcut sheet. Type to filter. (Super + H)
pkill -x rofi && exit 0
h() { printf '<span font_family="Doto" weight="900" size="large">%s</span>\n' "$1"; }
k() { printf '%s\t<span font_family="JetBrainsMono Nerd Font" size="small" alpha="65%%">%s</span>\n' "$1" "$2"; }
{
h OPEN
k "Apps"                "SUPER  D"
k "Actions menu"        "SUPER  X"
k "Terminal"            "SUPER  ENTER"
k "Drop-down terminal"  "SUPER  SHIFT  ENTER"
k "Files"               "SUPER  E"
k "Browser"             "SUPER  B"
k "Web search"          "SUPER  S"
h WINDOWS
k "Close"               "SUPER  Q"
k "Float"               "SUPER  SPACE"
k "Fullscreen"          "SUPER  SHIFT  F"
k "Maximise"            "SUPER  CTRL  F"
k "Focus"               "SUPER  ARROWS"
k "Move"                "SUPER  CTRL  ARROWS"
k "Swap"                "SUPER  ALT  ARROWS"
k "Resize"              "SUPER  SHIFT  ARROWS"
k "Drag / resize"       "SUPER  MOUSE"
k "Switch window"       "ALT  TAB"
k "Overview"            "SUPER  A"
h WORKSPACES
k "Next / previous"     "SUPER  .  /  ,"
k "Scroll through"      "SUPER  WHEEL"
k "Send window next"    "SUPER  SHIFT  ]"
k "Scratchpad"          "SUPER  U"
h CAPTURE
k "Area, then edit"     "SUPER  SHIFT  S"
k "Area"                "SUPER  SHIFT  PRINT"
k "Whole screen"        "SUPER  PRINT"
k "Active window"       "ALT  PRINT"
k "Clipboard history"   "SUPER  ALT  V"
k "Emoji"               "SUPER  ALT  E"
k "Calculator"          "SUPER  ALT  C"
h SYSTEM
k "Control centre"      "SUPER  SHIFT  N"
k "Night light"         "SUPER  N"
k "Wallpaper"           "SUPER  W"
k "Light / dark"        "SUPER  T"
k "Lock"                "CTRL  ALT  L"
k "Power menu"          "CTRL  ALT  P"
k "This sheet"          "SUPER  H"
} | rofi -dmenu -i -markup-rows -p KEYS -theme-str 'window { width: 1040px; } listview { columns: 2; lines: 20; spacing: 0px; flow: vertical; } element { padding: 5px 14px; } element-text { tab-stops: [ 230px ]; }' >/dev/null
