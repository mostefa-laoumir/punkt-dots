-- Window / layer / workspace rules (ported from configs/WindowRules.conf and workspaces.conf)
-- Rules are evaluated top to bottom, so tag rules come first and the rules matching on tags after.

local function rule(match, effects)
    effects.match = match
    hl.window_rule(effects)
end

---------------
---- TAGS -----
---------------

-- browsers
rule({ class = "^([Ff]irefox|org.mozilla.firefox|[Ff]irefox-esr|[Ff]irefox-bin)$" }, { tag = "+browser" })
rule({ class = "^([Gg]oogle-chrome(-beta|-dev|-unstable)?)$" },                      { tag = "+browser" })
rule({ class = "^(chrome-.+-Default)$" },                                            { tag = "+browser" })
rule({ class = "^([Cc]hromium)$" },                                                  { tag = "+browser" })
rule({ class = "^([Mm]icrosoft-edge(-stable|-beta|-dev|-unstable))$" },              { tag = "+browser" })
rule({ class = "^(Brave-browser(-beta|-dev|-unstable)?)$" },                         { tag = "+browser" })
rule({ class = "^([Tt]horium-browser|[Cc]achy-browser)$" },                          { tag = "+browser" })
rule({ class = "^(zen-alpha|zen)$" },                                                { tag = "+browser" })

-- notifications
rule({ class = "^(swaync-control-center|swaync-notification-window|swaync-client|class)$" }, { tag = "+notif" })

-- KooL windows
rule({ title = "^(KooL Quick Cheat Sheet)$" },  { tag = "+KooL_Cheat" })
rule({ title = "^(KooL Hyprland Settings)$" },  { tag = "+KooL_Settings" })
rule({ class = "^(nwg-displays|nwg-look)$" },   { tag = "+KooL-Settings" })

-- terminals
rule({ class = "^(Alacritty|kitty|kitty-dropterm)$" }, { tag = "+terminal" })

-- email
rule({ class = "^([Tt]hunderbird|org.mozilla.Thunderbird)$" }, { tag = "+email" })
rule({ class = "^(eu.betterbird.Betterbird)$" },               { tag = "+email" })
rule({ class = "^(org.gnome.Evolution)$" },                    { tag = "+email" })

-- projects / editors
rule({ class = "^(codium|codium-url-handler|VSCodium)$" },   { tag = "+projects" })
rule({ class = "^(VSCode|code|code-url-handler)$" },         { tag = "+projects" })
rule({ class = "^(jetbrains-.+)$" },                         { tag = "+projects" })
rule({ class = "^(dev.zed.Zed|antigravity)$" },              { tag = "+projects" })

-- screenshare
rule({ class = "^(com.obsproject.Studio)$" }, { tag = "+screenshare" })

-- instant messaging
rule({ class = "^([Dd]iscord|[Ww]ebCord|[Vv]esktop)$" },                       { tag = "+im" })
rule({ class = "^([Ff]erdium)$" },                                             { tag = "+im" })
rule({ class = "^([Ww]hatsapp-for-linux)$" },                                  { tag = "+im" })
rule({ class = "^(org.telegram.desktop|io.github.tdesktop_x64.TDesktop)$" },   { tag = "+im" })
rule({ class = "^(teams-for-linux)$" },                                        { tag = "+im" })
rule({ class = "^(im.riot.Riot|Element)$" },                                   { tag = "+im" })

-- games
rule({ class = "^(gamescope)$" },          { tag = "+games" })
rule({ class = "^(steam_app_\\d+)$" },     { tag = "+games" })

-- game stores
rule({ class = "^([Ss]team)$" },                        { tag = "+gamestore" })
rule({ title = "^([Ll]utris)$" },                       { tag = "+gamestore" })
rule({ class = "^(com.heroicgameslauncher.hgl)$" },     { tag = "+gamestore" })

-- file managers
rule({ class = "^([Tt]hunar|org.gnome.Nautilus|[Pp]cmanfm-qt)$" }, { tag = "+file-manager" })
rule({ class = "^(app.drey.Warp)$" },                              { tag = "+file-manager" })

-- wallpaper
rule({ class = "^([Ww]aytrogen)$" }, { tag = "+wallpaper" })

-- multimedia
rule({ class = "^([Aa]udacious)$" },  { tag = "+multimedia" })
rule({ class = "^([Mm]pv|vlc)$" },    { tag = "+multimedia_video" })

-- settings-like windows
rule({ title = "^(ROG Control)$" },                                                        { tag = "+settings" })
rule({ class = "^(wihotspot(-gui)?)$" },                                                   { tag = "+settings" })
rule({ class = "^([Bb]aobab|org.gnome.[Bb]aobab)$" },                                      { tag = "+settings" })
rule({ class = "^(gnome-disks|wihotspot(-gui)?)$" },                                       { tag = "+settings" })
rule({ title = "(Kvantum Manager)" },                                                      { tag = "+settings" })
rule({ class = "^(file-roller|org.gnome.FileRoller)$" },                                   { tag = "+settings" })
rule({ class = "^(nm-applet|nm-connection-editor|blueman-manager)$" },                     { tag = "+settings" })
rule({ class = "^(pavucontrol|org.pulseaudio.pavucontrol|com.saivert.pwvucontrol)$" },     { tag = "+settings" })
rule({ class = "^(qt5ct|qt6ct)$" },                                                        { tag = "+settings" })
rule({ class = "(xdg-desktop-portal-gtk)" },                                               { tag = "+settings" })
rule({ class = "^(org.kde.polkit-kde-authentication-agent-1)$" },                          { tag = "+settings" })
rule({ class = "^([Rr]ofi)$" },                                                            { tag = "+settings" })
rule({ class = "^(btrfs-assistant)$" },                                                    { tag = "+settings" })
rule({ class = "^(timeshift-gtk)$" },                                                      { tag = "+settings" })

-- viewers
rule({ class = "^(gnome-system-monitor|org.gnome.SystemMonitor|io.missioncenter.MissionCenter)$" }, { tag = "+viewer" })
rule({ class = "^(evince)$" },                                                                      { tag = "+viewer" })
rule({ class = "^(eog|org.gnome.Loupe)$" },                                                         { tag = "+viewer" })

-----------------------
---- POSITIONING ------
-----------------------

rule({ tag = "multimedia_video" }, { no_blur = true, opacity = "1.0" })
rule({ tag = "multimedia" },       { no_blur = true, opacity = "1.0" })

rule({ tag = "KooL_Cheat" },    { center = true })
rule({ tag = "KooL-Settings" }, { center = true })
rule({ title = "^(ROG Control)$" },  { center = true })
rule({ title = "^(Keybindings)$" },  { center = true })
rule({ class = "^(pavucontrol|org.pulseaudio.pavucontrol|com.saivert.pwvucontrol)$" }, { center = true })
rule({ class = "^([Ff]erdium)$" },   { center = true })

-- keep the screen awake while anything is fullscreen
rule({ fullscreen = true }, { idle_inhibit = "fullscreen" })

----------------
---- FLOAT -----
----------------

rule({ tag = "KooL_Cheat" },    { float = true })
rule({ tag = "wallpaper" },     { float = true, center = true })
rule({ tag = "settings" },      { float = true, center = true })
rule({ tag = "viewer" },        { float = true, center = true })
rule({ tag = "KooL-Settings" }, { float = true, center = true })

rule({ class = "([Zz]oom|onedriver|onedriver-launcher)" },       { float = true })
rule({ class = "(org.gnome.Calculator|qalculate-gtk)" },         { float = true })
rule({ class = "^(mpv|com.github.rafostar.Clapper)$" },          { float = true })
rule({ class = "^([Qq]alculate-gtk)$" },                         { float = true })
rule({ class = "^([Ff]erdium)$" },                               { float = true })
rule({ title = "^(Authentication Required)$" },                  { float = true, center = true })

-- float only the secondary windows of these apps
rule({ class = "(codium|codium-url-handler|VSCodium)", title = "negative:(.*codium.*|.*VSCodium.*)" }, { float = true })
rule({ class = "^(com.heroicgameslauncher.hgl)$", title = "negative:(Heroic Games Launcher)" },        { float = true })
rule({ class = "^([Ss]team)$", title = "negative:^([Ss]team)$" },                                      { float = true })

-- dialogs
rule({ title = "^(Add Folder to Workspace)$" }, { float = true, size = "monitor_w*0.7 monitor_h*0.6", center = true })
rule({ title = "^(Save As)$" },                 { float = true, size = "monitor_w*0.7 monitor_h*0.6", center = true })
rule({ initial_title = "(Open Files)" },        { float = true, size = "monitor_w*0.7 monitor_h*0.6" })
rule({ title = "^(SDDM Background)$" },         { float = true, center = true, size = "monitor_w*0.16 monitor_h*0.12" })
rule({ class = "^(yad)$" },                     { float = true, center = true, size = "monitor_w*0.2 monitor_h*0.2" })
rule({ class = "^(hyprland-donate-screen)$" },  { float = true, center = true })

-------------------
---- OPACITY ------
-- Punkt: every window is solid. With blur off, see-through windows over the desktop clock were hard to read.
-- (Original values are in ~/.config/rice-backup-20261128/hypr/lua/rules.lua.)
-------------------

rule({ tag = "browser" },      { opacity = "1.0 1.0" })
rule({ tag = "projects" },     { opacity = "1.0 1.0" })
rule({ tag = "im" },           { opacity = "1.0 1.0" })
rule({ tag = "multimedia" },   { opacity = "1.0 1.0" })
rule({ tag = "file-manager" }, { opacity = "1.0 1.0" })
rule({ tag = "terminal" },     { opacity = "1.0 1.0" })
rule({ tag = "settings" },     { opacity = "1.0 1.0" })
rule({ tag = "viewer" },       { opacity = "1.0 1.0" })
rule({ tag = "wallpaper" },    { opacity = "1.0 1.0" })

rule({ class = "^(gedit|org.gnome.TextEditor|mousepad)$" }, { opacity = "1.0 1.0" })
rule({ class = "^(deluge)$" },                              { opacity = "1.0 1.0" })
rule({ class = "^(seahorse)$" },                            { opacity = "1.0 1.0" })
rule({ title = "^(Picture-in-Picture)$" },                  { opacity = "1.0 1.0" })

-----------------
---- SIZES ------
-----------------

rule({ tag = "KooL_Cheat" },  { size = "monitor_w*0.65 monitor_h*0.9" })
rule({ tag = "wallpaper" },   { size = "monitor_w*0.7 monitor_h*0.7" })
rule({ tag = "settings" },    { size = "monitor_w*0.7 monitor_h*0.7" })
rule({ class = "^([Ff]erdium)$" }, { size = "monitor_w*0.6 monitor_h*0.7" })

----------------
---- GAMES -----
----------------

rule({ tag = "games" }, { no_blur = true })

-- focus
rule({ class = "^(jetbrains-*)" }, { no_initial_focus = true })
rule({ title = "^(wind.*)$" },     { no_initial_focus = true })

-------------------------
---- NAMED RULES --------
-------------------------

hl.window_rule({
    name   = "Whatsapp-zapzap",
    match  = { class = "^([Ww]hatsapp-for-linux|ZapZap|com.rtosta.zapzap)$" },
    size   = "monitor_w*0.6 monitor_h*0.7",
    center = true,
})

hl.window_rule({
    name              = "Picture-in-Picture",
    match             = { title = "^(Picture-in-Picture)$" },
    float             = true,
    move              = "monitor_w*0.72 monitor_h*0.07",
    opacity           = "0.95 0.75",
    pin               = true,
    keep_aspect_ratio = true,
    size              = "monitor_w*0.3 monitor_h*0.3",
})

hl.window_rule({
    name   = "Thunar-Progress-bar",
    match  = { class = "^(thunar)$", title = "^(File Operation Progress)$" },
    float  = true,
    center = true,
    size   = "monitor_w*0.26 monitor_h*0.18",
})

-----------------------
---- LAYER RULES ------
-----------------------

hl.layer_rule({ match = { namespace = "rofi" },                blur = true })
hl.layer_rule({ match = { namespace = "notifications" },       blur = true })
hl.layer_rule({ match = { namespace = "quickshell:overview" }, blur = true })
hl.layer_rule({ match = { namespace = "quickshell:overview" }, ignore_alpha = 0.5 })

---------------------------
---- WORKSPACE RULES ------
---------------------------

hl.workspace_rule({ workspace = "1", monitor = "HDMI-A-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "eDP-1",    default = true })
hl.workspace_rule({ workspace = "3", monitor = "DP-1",     default = true })
