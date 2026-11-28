#!/usr/bin/env bash
# Calendar under the clock. Big month, today in red, step through months.
pkill -x rofi && exit 0
off=0
while :; do
    txt=$(python3 - "$off" <<'PY'
import calendar, datetime, sys
off = int(sys.argv[1])
today = datetime.date.today()
m = today.month - 1 + off
y, m = today.year + m // 12, m % 12 + 1
cal = calendar.Calendar(calendar.MONDAY)
dim = "#8b8b8b"
out = [f"<span font_family='Doto' weight='900' size='34pt'>{calendar.month_name[m].upper()}</span>",
       f"<span color='{dim}' size='10pt' letter_spacing='3000'>{y}</span>",
       "",
       f"<span color='{dim}'>" + "".join(f" {d} " for d in ("MO", "TU", "WE", "TH", "FR", "SA", "SU")) + "</span>"]
weeks = cal.monthdayscalendar(y, m)
while len(weeks) < 6:
    weeks.append([0] * 7)
for w in weeks:
    row = ""
    for i, d in enumerate(w):
        cell = f"{d:>3} " if d else "    "
        if d and (y, m, d) == (today.year, today.month, today.day):
            cell = f"<span background='#e0261c' foreground='#000000' weight='bold'>{cell}</span>"
        elif d and i >= 5:
            cell = f"<span color='{dim}'>{cell}</span>"
        row += cell
    out.append(row)
if off == 0:
    left = (datetime.date(today.year, 12, 31) - today).days
    out += ["", f"<span color='{dim}' size='10pt' letter_spacing='2000'>WEEK {today.isocalendar()[1]}   DAY {today.timetuple().tm_yday}   {left} LEFT</span>"]
else:
    out += ["", " "]
print("\n".join(out))
PY
)
    pick=$(printf 'PREV\nTODAY\nNEXT\n' | rofi -dmenu -i -no-custom -p CAL -mesg "$txt" -selected-row 1 -theme-str '
        window { location: north; anchor: north; y-offset: 54px; width: 470px; padding: 30px 34px 26px 34px; }
        mainbox { children: [ "message", "listview" ]; spacing: 22px; }
        message { border: 0px; padding: 0px; }
        textbox { font: "JetBrainsMono Nerd Font Medium 17"; text-color: #ededed; markup: true; }
        listview { lines: 1; columns: 3; spacing: 8px; fixed-columns: true; }
        element { padding: 8px 0px; border: 1px; border-color: #2a2a2a; border-radius: 99px; }
        element-text { font: "JetBrainsMono Nerd Font Medium 9"; horizontal-align: 0.5; }')
    case "$pick" in
        PREV)  off=$((off - 1)) ;;
        NEXT)  off=$((off + 1)) ;;
        TODAY) off=0 ;;
        *)     exit 0 ;;
    esac
done
