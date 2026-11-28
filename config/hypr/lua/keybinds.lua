-- Keybinds (ported from configs/Keybinds.conf, configs/Laptops.conf, UserConfigs/UserKeybinds.conf)

local home        = os.getenv("HOME")
local scripts     = home .. "/.config/hypr/scripts"
local userScripts = home .. "/.config/hypr/UserScripts"

-- Default apps (UserConfigs/01-UserDefaults.conf)
local term  = "kitty"
local files = "thunar"

local M = "SUPER"

local function bind(keys, desc, dispatcher, flags)
    flags = flags or {}
    flags.description = desc
    hl.bind(keys, dispatcher, flags)
end

local function exec(keys, desc, cmd, flags)
    bind(keys, desc, hl.dsp.exec_cmd(cmd), flags)
end

----------------------
---- APPS / MENUS ----
----------------------

exec(M .. " + D",      "app launcher", "pkill rofi || true && rofi -show drun -modi drun,filebrowser,run,window")
exec(M .. " + B",      "open default browser", 'xdg-open "https://"')
exec(M .. " + A",      "desktop overview", scripts .. "/OverviewToggle.sh")
exec(M .. " + Return", "Open terminal", term)
exec(M .. " + E",      "file manager", files)

-- Features / extras
exec(M .. " + T",                 "light / dark theme", os.getenv("HOME") .. "/.config/punkt/scripts/theme.sh toggle") -- was the wallust ThemeChanger.sh
exec(M .. " + H",                 "help / cheat sheet", os.getenv("HOME") .. "/.config/punkt/scripts/keys.sh") -- was scripts/KeyHints.sh
exec(M .. " + X",                 "actions menu", os.getenv("HOME") .. "/.config/punkt/scripts/actions.sh")
exec(M .. " + ALT + R",           "refresh bar and menus", scripts .. "/Refresh.sh")
exec(M .. " + ALT + E",           "emoji menu", scripts .. "/RofiEmoji.sh")
exec(M .. " + S",                 "web search", scripts .. "/RofiSearch.sh")
exec(M .. " + CTRL + S",          "window switcher", "rofi -show window")
exec(M .. " + ALT + O",           "toggle blur", scripts .. "/ChangeBlur.sh")
exec(M .. " + SHIFT + G",         "toggle game mode", scripts .. "/GameMode.sh")
exec(M .. " + ALT + L",           "toggle master/dwindle layout", scripts .. "/ChangeLayout.sh")
exec(M .. " + ALT + V",           "clipboard manager", scripts .. "/ClipManager.sh")
exec(M .. " + CTRL + R",          "rofi theme selector", scripts .. "/RofiThemeSelector.sh")
exec(M .. " + CTRL + SHIFT + R",  "rofi theme selector (modified)", "pkill rofi || true && " .. scripts .. "/RofiThemeSelector-modified.sh")

bind(M .. " + SHIFT + F", "fullscreen",      hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind(M .. " + CTRL + F",  "maximize window", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind(M .. " + space",     "Float current window", hl.dsp.window.float({ action = "toggle" }))
exec(M .. " + ALT + space",  "Float all windows", "hyprctl dispatch workspaceopt allfloat")
exec(M .. " + SHIFT + Return", "DropDown terminal", scripts .. "/Dropterminal.sh " .. term)

-- Desktop zooming / magnifier
local function zoom(factor)
    return function()
        local z = hl.get_config("cursor.zoom_factor") or 1
        if z < 1 then z = 1 end
        hl.config({ cursor = { zoom_factor = z * factor } })
    end
end
bind(M .. " + ALT + mouse_down", "zoom in",  zoom(2.0))
bind(M .. " + ALT + mouse_up",   "zoom out", zoom(0.5))

-- Waybar
exec(M .. " + CTRL + ALT + B", "toggle waybar on/off", "pkill -SIGUSR1 waybar")
exec(M .. " + CTRL + B",       "waybar styles menu", scripts .. "/WaybarStyles.sh")
exec(M .. " + ALT + B",        "waybar layout menu", scripts .. "/WaybarLayout.sh")

-- Night light
exec(M .. " + N", "toggle night light", scripts .. "/Hyprsunset.sh toggle")

-- UserScripts
exec(M .. " + SHIFT + M",    "online music", userScripts .. "/RofiBeats.sh")
exec(M .. " + W",            "select wallpaper", os.getenv("HOME") .. "/.config/punkt/scripts/wallpaper.sh") -- menu: live clock / Punkt wallpapers / own pictures (WallpaperSelect.sh)
exec(M .. " + SHIFT + W",    "wallpaper effects", userScripts .. "/WallpaperEffects.sh")
exec("CTRL + ALT + W",       "random wallpaper", userScripts .. "/WallpaperRandom.sh")
bind(M .. " + CTRL + O",     "toggle active window opacity", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))
exec(M .. " + SHIFT + K",    "search keybinds", scripts .. "/KeyBinds.sh")
exec(M .. " + SHIFT + A",    "animations menu", scripts .. "/Animations.sh")
exec(M .. " + SHIFT + O",    "change oh-my-zsh theme", userScripts .. "/ZshChangeTheme.sh")
exec(M .. " + ALT + C",      "calculator", userScripts .. "/RofiCalc.sh")

-- Keyboard layout switching (locked + non-consuming, as before)
exec("Alt_L + Shift_L", "switch keyboard layout globally",    scripts .. "/KeyboardLayout.sh switch",
    { locked = true, non_consuming = true })
exec("Shift_L + Alt_L", "switch keyboard layout per-window",  scripts .. "/Tak0-Per-Window-Switch.sh",
    { locked = true, non_consuming = true })

-- Move current workspace to another monitor
bind(M .. " + CTRL + F9",  "move workspace to left monitor",  hl.dsp.workspace.move({ monitor = "left" }))
bind(M .. " + CTRL + F10", "move workspace to right monitor", hl.dsp.workspace.move({ monitor = "right" }))
bind(M .. " + CTRL + F11", "move workspace to up monitor",    hl.dsp.workspace.move({ monitor = "up" }))
bind(M .. " + CTRL + F12", "move workspace to down monitor",  hl.dsp.workspace.move({ monitor = "down" }))

----------------
---- SYSTEM ----
----------------

bind("CTRL + ALT + Delete", "exit Hyprland", hl.dsp.exit())
bind(M .. " + Q",           "close active window", hl.dsp.window.close())
exec(M .. " + SHIFT + Q",   "Terminate active process", scripts .. "/KillActiveProcess.sh")
exec("CTRL + ALT + L",      "lock screen", scripts .. "/LockScreen.sh")
exec("CTRL + ALT + P",      "powermenu", scripts .. "/Wlogout.sh")
exec(M .. " + SHIFT + N",   "notification panel", "swaync-client -t -sw")
exec(M .. " + SHIFT + E",   "Quick settings menu", scripts .. "/Kool_Quick_Settings.sh")

-- Layouts
bind(M .. " + CTRL + D",      "remove master",      hl.dsp.layout("removemaster"))
bind(M .. " + I",             "add master",         hl.dsp.layout("addmaster"))
bind(M .. " + CTRL + Return", "swap with master",   hl.dsp.layout("swapwithmaster"))
bind(M .. " + SHIFT + I",     "toggle split (dwindle)", hl.dsp.layout("togglesplit"))
bind(M .. " + P",             "toggle pseudo (dwindle)", hl.dsp.window.pseudo())
exec(M .. " + M",             "set split ratio 0.3", "hyprctl dispatch splitratio 0.3")

-- Cycle windows; if floating bring to top
bind("ALT + Tab", "cycle next window", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)

-- Volume / media / function keys
local volFlags = { locked = true, repeating = true }
exec("XF86AudioRaiseVolume",       "volume up",           scripts .. "/Volume.sh --inc",         volFlags)
exec("XF86AudioLowerVolume",       "volume down",         scripts .. "/Volume.sh --dec",         volFlags)
exec("ALT + XF86AudioRaiseVolume", "volume up precise",   scripts .. "/Volume.sh --inc-precise", { locked = true, repeating = true })
exec("ALT + XF86AudioLowerVolume", "volume down precise", scripts .. "/Volume.sh --dec-precise", { locked = true, repeating = true })
exec("XF86AudioMicMute",           "toggle mic mute",     scripts .. "/Volume.sh --toggle-mic",  { locked = true })
exec("XF86AudioMute",              "toggle mute",         scripts .. "/Volume.sh --toggle",      { locked = true })
exec("XF86Sleep",                  "sleep",               "systemctl suspend",                   { locked = true })
exec("XF86Rfkill",                 "airplane mode",       scripts .. "/AirplaneMode.sh",         { locked = true })

-- (XF86AudioPlayPause is not a real keysym; the old config never actually bound it)
exec("XF86AudioPause",     "pause",          scripts .. "/MediaCtrl.sh --pause", { locked = true })
exec("XF86AudioPlay",      "play",           scripts .. "/MediaCtrl.sh --pause", { locked = true })
exec("XF86AudioNext",      "next track",     scripts .. "/MediaCtrl.sh --nxt",   { locked = true })
exec("XF86AudioPrev",      "previous track", scripts .. "/MediaCtrl.sh --prv",   { locked = true })
exec("XF86AudioStop",      "stop",           scripts .. "/MediaCtrl.sh --stop",  { locked = true })

-- Screenshots
exec(M .. " + Print",                "screenshot now",           scripts .. "/ScreenShot.sh --now")
exec(M .. " + SHIFT + Print",        "screenshot (area)",        scripts .. "/ScreenShot.sh --area")
exec(M .. " + CTRL + Print",         "screenshot in 5s",         scripts .. "/ScreenShot.sh --in5")
exec(M .. " + CTRL + SHIFT + Print", "screenshot in 10s",        scripts .. "/ScreenShot.sh --in10")
exec("ALT + Print",                  "screenshot active window", scripts .. "/ScreenShot.sh --active")
exec(M .. " + SHIFT + S",            "screenshot (swappy)",      scripts .. "/ScreenShot.sh --swappy")

-- Resize windows
bind(M .. " + SHIFT + left",  "resize left (-50)",  hl.dsp.window.resize({ x = -50, y = 0,   relative = true }), { repeating = true })
bind(M .. " + SHIFT + right", "resize right (+50)", hl.dsp.window.resize({ x = 50,  y = 0,   relative = true }), { repeating = true })
bind(M .. " + SHIFT + up",    "resize up (-50)",    hl.dsp.window.resize({ x = 0,   y = -50, relative = true }), { repeating = true })
bind(M .. " + SHIFT + down",  "resize down (+50)",  hl.dsp.window.resize({ x = 0,   y = 50,  relative = true }), { repeating = true })

-- Move windows
bind(M .. " + CTRL + left",  "move window left",  hl.dsp.window.move({ direction = "left" }))
bind(M .. " + CTRL + right", "move window right", hl.dsp.window.move({ direction = "right" }))
bind(M .. " + CTRL + up",    "move window up",    hl.dsp.window.move({ direction = "up" }))
bind(M .. " + CTRL + down",  "move window down",  hl.dsp.window.move({ direction = "down" }))

-- Swap windows
bind(M .. " + ALT + left",  "swap window left",  hl.dsp.window.swap({ direction = "left" }))
bind(M .. " + ALT + right", "swap window right", hl.dsp.window.swap({ direction = "right" }))
bind(M .. " + ALT + up",    "swap window up",    hl.dsp.window.swap({ direction = "up" }))
bind(M .. " + ALT + down",  "swap window down",  hl.dsp.window.swap({ direction = "down" }))

-- Groups
bind(M .. " + G",           "toggle group",           hl.dsp.group.toggle())
bind(M .. " + CTRL + Tab",  "change active in group", hl.dsp.group.next())

-- SUPER + Tab / SHIFT + Tab were bound twice in the old config (group navigation AND
-- workspace m+1 / m-1); hyprlang ran both, so do both here.
bind(M .. " + Tab", "Change Group Forward + next workspace", function()
    hl.dispatch(hl.dsp.group.next())
    hl.dispatch(hl.dsp.focus({ workspace = "m+1" }))
end)
bind(M .. " + SHIFT + Tab", "Change Group Back + previous workspace", function()
    hl.dispatch(hl.dsp.group.prev())
    hl.dispatch(hl.dsp.focus({ workspace = "m-1" }))
end)
bind(M .. " + CTRL + K",    "Move left into group",   hl.dsp.window.move({ into_group = "left" }))
bind(M .. " + CTRL + L",    "Move Right into group",  hl.dsp.window.move({ into_group = "right" }))
bind(M .. " + CTRL + H",    "Move active out of group", hl.dsp.window.move({ out_of_group = true }))

-- Focus
bind(M .. " + left",  "focus left",  hl.dsp.focus({ direction = "left" }))
bind(M .. " + right", "focus right", hl.dsp.focus({ direction = "right" }))
bind(M .. " + up",    "focus up",    hl.dsp.focus({ direction = "up" }))
bind(M .. " + down",  "focus down",  hl.dsp.focus({ direction = "down" }))

-- Special workspace
bind(M .. " + SHIFT + U", "move to special workspace",   hl.dsp.window.move({ workspace = "special:special", follow = true }))
bind(M .. " + U",         "toggle special workspace",    hl.dsp.workspace.toggle_special("special"))

-- Numbered workspaces by keycode (code:10 = 1 ... code:19 = 0) so any layout works
for i = 1, 10 do
    local code = "code:" .. (9 + i)
    bind(M .. " + " .. code,                 "workspace " .. i,                  hl.dsp.focus({ workspace = i }))
    bind(M .. " + SHIFT + " .. code,         "move to workspace " .. i,          hl.dsp.window.move({ workspace = i, follow = true }))
    bind(M .. " + CTRL + " .. code,          "move silently to workspace " .. i, hl.dsp.window.move({ workspace = i, follow = false }))
end

bind(M .. " + SHIFT + bracketleft",  "move to previous workspace", hl.dsp.window.move({ workspace = "-1", follow = true }))
bind(M .. " + SHIFT + bracketright", "move to next workspace",     hl.dsp.window.move({ workspace = "+1", follow = true }))
bind(M .. " + CTRL + bracketleft",   "move silently to previous workspace", hl.dsp.window.move({ workspace = "-1", follow = false }))
bind(M .. " + CTRL + bracketright",  "move silently to next workspace",     hl.dsp.window.move({ workspace = "+1", follow = false }))

-- Scroll through existing workspaces
bind(M .. " + mouse_down", "next workspace",     hl.dsp.focus({ workspace = "e+1" }))
bind(M .. " + mouse_up",   "previous workspace", hl.dsp.focus({ workspace = "e-1" }))
bind(M .. " + period",     "next workspace",     hl.dsp.focus({ workspace = "e+1" }))
bind(M .. " + comma",      "previous workspace", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mouse
hl.bind(M .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "move window" })
hl.bind(M .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "resize window" })

----------------
---- LAPTOP ----
----------------

exec("XF86KbdBrightnessDown", "decrease keyboard brightness", scripts .. "/BrightnessKbd.sh --dec", { repeating = true })
exec("XF86KbdBrightnessUp",   "increase keyboard brightness", scripts .. "/BrightnessKbd.sh --inc", { repeating = true })
exec("XF86Launch1",           "ASUS Armoury crate button",    "rog-control-center")
exec("XF86Launch3",           "Switch keyboard RGB profile",  "asusctl led-mode -n")
exec("XF86Launch4",           "Change fan profile",           "asusctl profile -n")
exec("XF86MonBrightnessDown", "decrease monitor brightness",  scripts .. "/Brightness.sh --dec", { repeating = true })
exec("XF86MonBrightnessUp",   "increase monitor brightness",  scripts .. "/Brightness.sh --inc", { repeating = true })
exec("XF86TouchpadToggle",    "disable touchpad",             scripts .. "/TouchPad.sh")
exec(M .. " + F6",            "screenshot",                   scripts .. "/ScreenShot.sh --now")
exec(M .. " + SHIFT + F6",    "screenshot (area)",            scripts .. "/ScreenShot.sh --area")
exec(M .. " + CTRL + F6",     "screenshot (5 secs delay)",    scripts .. "/ScreenShot.sh --in5")
exec(M .. " + ALT + F6",      "screenshot (10 secs delay)",   scripts .. "/ScreenShot.sh --in10")
exec("ALT + F6",              "screenshot (active window)",   scripts .. "/ScreenShot.sh --active")
