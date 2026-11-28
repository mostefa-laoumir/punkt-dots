-- Punkt: fixed palette. (The JaKooLit original read wallust's wallpaper
-- colours from wallust/wallust-hyprland.conf; that copy is in
-- ~/.config/rice-backup-20261128/hypr/lua/colors.lua.)

local colors = {
    background = "rgb(000000)",
    foreground = "rgb(ededed)",
    line       = "rgb(2a2a2a)",
    dim        = "rgb(8b8b8b)",
    red        = "rgb(e0261c)",
}
for i = 0, 15 do
    colors["color" .. i] = "rgb(2a2a2a)"
end
colors.color0  = "rgb(000000)"
colors.color10 = colors.line        -- inactive border
colors.color12 = colors.foreground  -- active border
colors.color15 = colors.foreground

return colors
