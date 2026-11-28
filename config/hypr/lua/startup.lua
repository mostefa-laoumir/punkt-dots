-- Autostart (ported from configs/Startup_Apps.conf and the exec-once lines elsewhere)

local home        = os.getenv("HOME")
local scripts     = home .. "/.config/hypr/scripts"

hl.on("hyprland.start", function()
    hl.exec_cmd(home .. "/.config/hypr/initial-boot.sh")

    -- USB-C portable monitor (DP-1) freezes on its first frame at startup
    -- (NVIDIA rejects every later commit); ResetDP1.sh watches for that and
    -- recovers it with a DPMS off/on cycle. Log: ~/.cache/hypr/ResetDP1.log
    hl.exec_cmd(home .. "/.config/hypr/UserScripts/ResetDP1.sh")

    -- wallpaper
    hl.exec_cmd("swww-daemon --format xrgb")

    -- session environment
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    hl.exec_cmd(scripts .. "/Dropterminal.sh kitty &")
    hl.exec_cmd(scripts .. "/Polkit.sh")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("swaync")
    hl.exec_cmd(home .. "/.config/punkt/scripts/ws-daemon.py")    -- workspace dots for the bar
    hl.exec_cmd("waybar")
    hl.exec_cmd(home .. "/.config/punkt/scripts/battery-watch.sh") -- 20% / 10% warnings
    hl.exec_cmd(home .. "/.config/punkt/scripts/desk.sh start")     -- live desktop clock, if it was left on
    hl.exec_cmd("qs -c overview") -- Quickshell overview (listed twice in the old config)
    hl.exec_cmd("hypridle")
    hl.exec_cmd(scripts .. "/Hyprsunset.sh init")
    hl.exec_cmd("blueman-applet")

    -- clipboard manager
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- layout-aware keybind init scripts
    hl.exec_cmd(scripts .. "/ChangeLayout.sh init")
    hl.exec_cmd(scripts .. "/KeybindsLayoutInit.sh")
end)

-- Same DP-1 freeze can happen when the monitor is (re)plugged.
hl.on("monitor.added", function()
    hl.exec_cmd(home .. "/.config/hypr/UserScripts/ResetDP1.sh")
end)
