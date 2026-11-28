#!/usr/bin/env bash
# osd.sh LABEL VALUE|OFF  -- small dot-row pill for volume / brightness keys.
label="$1"; v="$2"
if [[ $v == OFF ]]; then
    row="○○○○○○○○○○○○○○○○"; num="OFF"
else
    (( v > 100 )) && f=16 || f=$(( (v * 16 + 50) / 100 ))
    row=""; for ((i = 0; i < 16; i++)); do (( i < f )) && row+="●" || row+="○"; done
    num="$v"
fi
notify-send -e -a punkt-osd -u low -t 1200 \
    -h string:x-canonical-private-synchronous:punkt-osd \
    -h boolean:SWAYNC_BYPASS_DND:true \
    "$label   $row   $num"
