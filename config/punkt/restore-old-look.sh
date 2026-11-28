#!/usr/bin/env bash
# Puts back everything as it was before the Punkt theme (2026-11-28).
# Keeps the DP-1 monitor fix. Run it, then log out and back in.
set -e
B="$HOME/.config/rice-backup-20261128"
[[ -d $B ]] || { echo "backup folder $B is missing"; exit 1; }
cd "$HOME/.config"
for d in hypr waybar rofi swaync wlogout kitty fastfetch btop cava gtk-3.0 gtk-4.0 qt5ct qt6ct Kvantum; do
    [[ -e $B/$d ]] || continue
    rm -rf "$d.punkt"; [[ -e $d ]] && mv "$d" "$d.punkt"
    cp -a "$B/$d" "$d"
done
# keep the DP-1 fixes made the same evening
cp -a hypr.punkt/lua/monitor_fixes.lua hypr/lua/ && sed -i 's|^require("monitors")$|require("monitors")\nrequire("lua.monitor_fixes")|' hypr/hyprland.lua
cp -a hypr.punkt/UserScripts/ResetDP1.sh hypr/UserScripts/
cp -a "$B/zshrc" "$HOME/.zshrc"
cp -a "$B/qml_color.json" quickshell/qml_color.json
cp -a "$B/wallust.toml" wallust/wallust.toml
T=/usr/share/sddm/themes/simple_sddm_2
cp -a "$B/sddm/theme.conf" "$T/theme.conf"
cp -a "$B/sddm/Clock.qml" "$B/sddm/Input.qml" "$T/Components/"
gsettings set org.gnome.desktop.interface gtk-theme 'Flat-Remix-GTK-Blue-Dark'
gsettings set org.gnome.desktop.interface font-name 'Adwaita Sans 11'
echo "Old look restored (Punkt copies kept as ~/.config/<name>.punkt). Log out and back in."
