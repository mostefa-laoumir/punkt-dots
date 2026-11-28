#!/usr/bin/env bash
# Punkt light / dark switch.     theme.sh light | dark | toggle | status
#
# The light theme is the dark one with every grey inverted (black <-> white,
# #ededed <-> #121212, ...); red stays red. The same rule is applied in place to
# the files listed below, so switching twice gives back exactly the same files.
set -u
C="$HOME/.config"; P="$C/punkt/scripts"; STATE="$C/punkt/theme"
cur=$(cat "$STATE" 2>/dev/null || echo dark)
case "${1:-toggle}" in
    status) echo "$cur"; exit 0 ;;
    toggle) [[ $cur == dark ]] && want=light || want=dark ;;
    light|dark) want="$1" ;;
    *) echo "usage: theme.sh light|dark|toggle|status"; exit 1 ;;
esac
# trust the files over the state file: the launcher theme says what is applied
grep -q 'bg: *#000000' "$C/rofi/themes/punkt.rasi" && cur=dark || cur=light
if [[ $cur == "$want" ]]; then echo "$want" > "$STATE"; exit 0; fi

FILES=(
    "$C/hypr/lua/colors.lua"
    "$C/hypr/hyprlock.conf"
    "$C/waybar/style/Punkt.css"
    "$C/waybar/configs/[TOP] Punkt"
    "$C/rofi/themes/punkt.rasi"
    "$C/swaync/style.css"
    "$C/wlogout/style.css"
    "$C/kitty/punkt.conf"
    "$C/btop/themes/punkt.theme"
    "$C/gtk-3.0/gtk.css"
    "$C/gtk-4.0/gtk.css"
    "$C/qt5ct/colors/Punkt.conf"
    "$C/qt6ct/colors/Punkt.conf"
    "$C/quickshell/punkt-desk/shell.qml"
    "$C/quickshell/qml_color.json"
    "$P/calendar.sh"
    "/usr/share/sddm/themes/simple_sddm_2/theme.conf"
    "/usr/share/sddm/themes/simple_sddm_2/Components/Input.qml"
)
python3 - "${FILES[@]}" <<'PY'
import os, re, sys
def grey(r, g, b): return max(r, g, b) - min(r, g, b) <= 8
def hexflip(m):
    pre, h = m.group(1), m.group(2)
    a, rgb = (h[:2], h[2:]) if len(h) == 8 else ("", h)
    r, g, b = (int(rgb[i:i + 2], 16) for i in (0, 2, 4))
    if not grey(r, g, b): return m.group(0)
    out = "%02x%02x%02x" % (255 - r, 255 - g, 255 - b)
    if rgb.isupper(): out = out.upper()
    return pre + a + out
def decflip(m):
    r, g, b = int(m.group(2)), int(m.group(3)), int(m.group(4))
    if max(r, g, b) > 255 or not grey(r, g, b): return m.group(0)
    return "%s%d%s%d%s%d" % (m.group(1), 255 - r, m.group(5), 255 - g, m.group(6), 255 - b)
HEX = re.compile(r"(#|rgb\()([0-9a-fA-F]{8}|[0-9a-fA-F]{6})(?![0-9a-fA-F])")
DEC = re.compile(r"(rgba?\(\s*)(\d{1,3})(?:(\s*,\s*)(\d{1,3})(\s*,\s*)(\d{1,3}))(?=\s*[,)])")
def dec_wrap(m):   # reorder groups for decflip
    class G:
        def __init__(s, m): s.m = m
        def group(s, i): return [s.m.group(0), s.m.group(1), s.m.group(2), s.m.group(4), s.m.group(6), s.m.group(3), s.m.group(5)][i]
    return decflip(G(m))
for f in sys.argv[1:]:
    if not os.path.isfile(f) or not os.access(f, os.W_OK): continue
    s = open(f).read()
    t = DEC.sub(dec_wrap, HEX.sub(hexflip, s))
    if t != s: open(f, "w").write(t)
PY

if [[ $want == light ]]; then
    wall=light; gif=punkt-logo-light.gif; icons=punkt-light; gtk=adw-gtk3; scheme=prefer-light; icon=Papirus; dark=0; cava="#121212"
else
    wall=.;     gif=punkt-logo-dark.gif;  icons=punkt-dark;  gtk=adw-gtk3-dark; scheme=prefer-dark; icon=Papirus-Dark; dark=1; cava="#ededed"
fi
ln -sfn "$wall"  "$HOME/Pictures/wallpapers/punkt/current"
ln -sfn "$gif"   "$C/fastfetch/punkt-logo.gif"
ln -sfn "$icons" "$C/wlogout/icons/punkt"
sed -i "s|^foreground = '#[0-9a-fA-F]*'|foreground = '$cava'|" "$C/cava/config" 2>/dev/null
sed -i "s|^gtk-theme-name=.*|gtk-theme-name=$gtk|; s|^gtk-application-prefer-dark-theme=.*|gtk-application-prefer-dark-theme=$dark|" "$C/gtk-3.0/settings.ini" 2>/dev/null
[[ -d $HOME/.local/share/icons/$icon ]] && {
    sed -i "s|^gtk-icon-theme-name=.*|gtk-icon-theme-name=$icon|" "$C/gtk-3.0/settings.ini" 2>/dev/null
    sed -i "s|^icon_theme=.*|icon_theme=$icon|" "$C/qt5ct/qt5ct.conf" "$C/qt6ct/qt6ct.conf" 2>/dev/null
    gsettings set org.gnome.desktop.interface icon-theme "$icon"
}
gsettings set org.gnome.desktop.interface color-scheme "$scheme"
gsettings set org.gnome.desktop.interface gtk-theme "$gtk"
cp -f "$HOME/Pictures/wallpapers/punkt/current/punkt-rings-1920x1080.png" /usr/share/sddm/themes/simple_sddm_2/Backgrounds/punkt.png 2>/dev/null
echo "$want" > "$STATE"

# ---- make everything that is running pick it up
hyprctl reload >/dev/null 2>&1
pkill -USR1 -x kitty 2>/dev/null
swaync-client --reload-css >/dev/null 2>&1
pkill -x waybar; (sleep 0.3; setsid waybar >/dev/null 2>&1 &)
if [[ $(cat "$C/punkt/desk-clock" 2>/dev/null) == on ]]; then
    "$P/wallpaper.sh" plain
    pkill -f '^(/usr/bin/)?qs -c punkt-desk$'
    for _ in 1 2 3 4 5 6 7 8 9 10; do pgrep -f '^(/usr/bin/)?qs -c punkt-desk$' >/dev/null || break; sleep 0.2; done
    "$P/desk.sh" start
else
    "$P/wallpaper.sh" "$(cat "$C/punkt/wallpaper" 2>/dev/null || echo rings)"
fi
notify-send -e -a Punkt -h string:x-canonical-private-synchronous:punkt-theme "Theme" "${want^}"
