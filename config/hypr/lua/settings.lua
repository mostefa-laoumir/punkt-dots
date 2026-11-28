-- General settings, decorations, animations, gestures
-- (ported from configs/SystemSettings.conf, UserConfigs/UserDecorations.conf,
--  UserConfigs/UserAnimations.conf)

local c = require("lua.colors")
local scripts = os.getenv("HOME") .. "/.config/hypr/scripts"

hl.config({
    general = {
        border_size      = 1,
        gaps_in          = 4,
        gaps_out         = 8,
        resize_on_border = true,
        layout           = "dwindle",
        col = {
            active_border   = c.color12,
            inactive_border = c.color10,
        },
    },

    decoration = {
        rounding         = 14,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        fullscreen_opacity = 1.0,
        dim_inactive     = false,
        dim_strength     = 0.1,
        dim_special      = 0.8,

        shadow = {
            enabled        = false,
            range          = 3,
            render_power   = 1,
            color          = c.color12,
            color_inactive = c.color10,
        },

        blur = {
            enabled           = false,
            size              = 6,
            passes            = 3,
            new_optimizations = true,
            xray              = true,
            ignore_opacity    = true,
            special           = true,
            popups            = true,
        },
    },

    group = {
        col = {
            border_active = c.color15,
        },
        groupbar = {
            col = {
                active = c.color0,
            },
        },
    },

    dwindle = {
        preserve_split       = true,
        special_scale_factor = 0.8,
    },

    master = {
        new_status = "master",
        new_on_top = true,
        mfact      = 0.5,
    },

    input = {
        kb_layout    = "us",
        repeat_rate  = 50,
        repeat_delay = 300,
        sensitivity  = 0,
        numlock_by_default = true,
        left_handed  = false,
        follow_mouse = 1,
        float_switch_override_focus = false,

        touchpad = {
            disable_while_typing    = true,
            natural_scroll          = true,
            clickfinger_behavior    = false,
            middle_button_emulation = false,
            tap_to_click            = true,
            drag_lock               = false,
        },

        touchdevice = {
            enabled = true,
        },

        tablet = {
            transform   = 0,
            left_handed = false,
        },
    },

    gestures = {
        workspace_swipe_distance           = 500,
        workspace_swipe_invert             = true,
        workspace_swipe_min_speed_to_force = 30,
        workspace_swipe_cancel_ratio       = 0.5,
        workspace_swipe_create_new         = true,
        workspace_swipe_forever            = true,
    },

    misc = {
        disable_hyprland_logo      = true,
        disable_splash_rendering   = true,
        vrr                        = 2,
        mouse_move_enables_dpms    = true,
        enable_swallow             = false,
        swallow_regex              = "^(kitty)$",
        focus_on_activate          = false,
        initial_workspace_tracking = 0,
        middle_click_paste         = false,
        enable_anr_dialog          = true,
        anr_missed_pings           = 15,   -- default of 1 is too low
        allow_session_lock_restore = true, -- prevent lockscreen crash on resume from suspend
        on_focus_under_fullscreen  = 1,    -- new focused window takes over fullscreen
    },

    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles   = true,
        pass_mouse_when_bound    = false,
    },

    xwayland = {
        enabled            = true,
        force_zero_scaling = true,
    },

    render = {
        direct_scanout = 0,
    },

    cursor = {
        sync_gsettings_theme     = true,
        no_hardware_cursors      = 1,
        enable_hyprcursor        = true,
        warp_on_change_workspace = 2,
        no_warps                 = true,
    },
})

-- Touchpad device (ASUS laptop)
hl.device({
    name    = "asue1209:00-04f3:319f-touchpad",
    enabled = true,
})

------------------
---- GESTURES ----
------------------

local function zoom(factor)
    return function()
        local z = hl.get_config("cursor.zoom_factor") or 1
        if z < 1 then z = 1 end
        hl.config({ cursor = { zoom_factor = z * factor } })
    end
end

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "up",   action = zoom(1.5) })
hl.gesture({ fingers = 4, direction = "down", action = zoom(1 / 1.5) })
hl.gesture({
    fingers   = 3,
    direction = "up",
    action    = function() hl.exec_cmd(scripts .. "/OverviewToggle.sh") end,
})

----------------------
---- ANIMATIONS ------
----------------------

hl.curve("myBezier",  { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.05} } })
hl.curve("linear",    { type = "bezier", points = { {0.0, 0.0},   {1.0, 1.0}  } })
hl.curve("wind",      { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.05} } })
hl.curve("winIn",     { type = "bezier", points = { {0.1, 1.1},   {0.1, 1.1}  } })
hl.curve("winOut",    { type = "bezier", points = { {0.3, -0.3},  {0, 1}      } })
hl.curve("slow",      { type = "bezier", points = { {0, 0.85},    {0.3, 1}    } })
hl.curve("overshot",  { type = "bezier", points = { {0.7, 0.6},   {0.1, 1.1}  } })
hl.curve("bounce",    { type = "bezier", points = { {1.1, 1.6},   {0.1, 0.85} } })
hl.curve("sligshot",  { type = "bezier", points = { {1, -1},      {0.15, 1.25} } })
-- "nice" (0, 6.9, 0.5, -4.20) dropped: y values must be within [-2, 2] in 0.57 and nothing used it

hl.config({ animations = { enabled = true } })

-- Punkt: short, flat motion. No bounce, no spinning border.
hl.curve("punkt", { type = "bezier", points = { {0.2, 0.9}, {0.1, 1.0} } })

hl.animation({ leaf = "windows",     enabled = true,  speed = 3, bezier = "punkt",  style = "popin" })
hl.animation({ leaf = "windowsIn",   enabled = true,  speed = 3, bezier = "punkt",  style = "popin" })
hl.animation({ leaf = "windowsOut",  enabled = true,  speed = 3, bezier = "punkt",  style = "popin" })
hl.animation({ leaf = "windowsMove", enabled = true,  speed = 3, bezier = "punkt",  style = "slide" })
hl.animation({ leaf = "border",      enabled = true,  speed = 4, bezier = "linear" })
hl.animation({ leaf = "borderangle", enabled = false, speed = 100, bezier = "linear", style = "loop" })
hl.animation({ leaf = "fade",        enabled = true,  speed = 3, bezier = "punkt" })
hl.animation({ leaf = "workspaces",  enabled = true,  speed = 4, bezier = "punkt" })
