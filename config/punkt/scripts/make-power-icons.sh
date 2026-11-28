#!/usr/bin/env bash
# Builds the power-menu circles for both themes:
#   ~/.config/wlogout/icons/punkt-dark/  and  punkt-light/
D="$HOME/.config/wlogout/icons"
for theme in dark light; do
    if [[ $theme == dark ]]; then bg="#000000"; ring="#3a3a3a"; fg="#ededed"; else bg="#ffffff"; ring="#c5c5c5"; fg="#121212"; fi
    mkdir -p "$D/punkt-$theme"
    for p in lock:L logout:E suspend:U hibernate:H reboot:R shutdown:S; do
        n=${p%%:*}; l=${p##*:}
        for v in off on; do
            if [[ $v == on ]]; then f="#e0261c"; s="#e0261c"; t="#ffffff"; out="$D/punkt-$theme/$n-on.png"
            else f="$bg"; s="$ring"; t="$fg"; out="$D/punkt-$theme/$n.png"; fi
            printf '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="320" viewBox="0 0 160 160"><circle cx="80" cy="80" r="66" fill="%s" stroke="%s" stroke-width="1.2"/><text x="80" y="101" text-anchor="middle" font-family="Doto" font-weight="900" font-size="62" fill="%s">%s</text></svg>' "$f" "$s" "$t" "$l" | rsvg-convert -o "$out"
        done
    done
done
