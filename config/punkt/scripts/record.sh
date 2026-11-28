#!/usr/bin/env bash
# Toggle screen recording. First run: drag an area (or click a screen edge to
# cancel). Second run: stop and save to ~/Videos/Recordings.
say() { notify-send -e -a Punkt -h string:x-canonical-private-synchronous:punkt-rec "Recording" "$1"; }
poke() { pkill -RTMIN+9 -x waybar; }

if pgrep -x wf-recorder >/dev/null; then
    pkill -INT -x wf-recorder
    sleep 0.5; poke
    say "Saved to Videos/Recordings"
    exit 0
fi
[[ $1 == stop ]] && exit 0

dir="$HOME/Videos/Recordings"; mkdir -p "$dir"
geo=$(slurp -b 00000099 -c edededff -w 1) || exit 0
file="$dir/rec-$(date +%Y%m%d-%H%M%S).mp4"
say "Started. Run it again to stop."
(wf-recorder -g "$geo" -f "$file" >/dev/null 2>&1; poke) &
sleep 0.5; poke
