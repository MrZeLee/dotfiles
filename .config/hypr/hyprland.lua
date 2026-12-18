-- Hyprland >= 0.57 only reads this Lua config (hyprlang .conf support was removed).
-- Reference: https://wiki.hypr.land/configuring/
-- Host-specific bits live in hyprland/hosts/$HYPRLAND_HOST.lua

local terminal = "ghostty"
local menu = 'fuzzel --terminal "' .. terminal .. '"'
local layout = "hy3" -- also picks hyprland/keybinds/<layout>.lua

-- Plugins are loaded after this file is evaluated, then the config is evaluated
-- again; plugin-dependent config is guarded with `if hl.plugin.<name>`.
hl.plugin.load(os.getenv("HYPRLAND_HY3") .. "/lib/libhy3.so")
hl.plugin.load(os.getenv("HYPRLAND_HYPRCAPTURE") .. "/lib/libhyprcapture.so")
-- hyprcapture finds its helper through $HYPRCAPTURE_HELPER (set by nix)

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprland-session.target")
    hl.exec_cmd("gnome-keyring-daemon --start --components=pkcs11,secrets,ssh")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("mako")
    hl.exec_cmd("$HOME/.config/hypr/scripts/monitor-event-listener.sh")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("$HOME/.config/hypr/scripts/restore-wallpaper.sh")
end)

hl.on("hyprland.shutdown", function()
    hl.exec_cmd("systemctl --user stop hyprland-session.target")
end)

-- runs on every config (re)load
hl.exec_cmd('$HOME/.config/hypr/scripts/restart-waybar.sh "set"')

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("NIXOS_OZONE_WL", "1")
hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("GTK_IM_MODULE", "simple")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("GDK_BACKEND", "wayland")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 0,
        col = {
            active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = layout,
    },

    decoration = {
        rounding = 10,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },
        blur = {
            enabled = true,
            size = 3,
            passes = 1,
            vibrancy = 0.1696,
        },
    },

    animations = { enabled = true },

    dwindle = { preserve_split = true },
    master = { new_status = "master" },

    cursor = { no_hardware_cursors = true },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        initial_workspace_tracking = 1,
        focus_on_activate = true,
        mouse_move_focuses_monitor = false,
        -- 2 = fullscreen only: VRR on the desktop makes the panel flicker on the
        -- frame-rate swings a workspace-switch animation causes
        vrr = 2,
    },

    -- unscale XWayland
    xwayland = { force_zero_scaling = true },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { { 0.23, 1 },    { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear",         { type = "bezier", points = { { 0, 0 },       { 1, 1 } } })
hl.curve("almostLinear",   { type = "bezier", points = { { 0.5, 0.5 },   { 0.75, 1 } } })
hl.curve("quick",          { type = "bezier", points = { { 0.15, 0 },    { 0.1, 1 } } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

---------------
---- INPUT ----
---------------

local function keyboard(name, kb_layout, kb_options)
    hl.device({ name = name, kb_layout = kb_layout, kb_options = kb_options })
end
keyboard("kinesis-corporation-adv360-pro-keyboard", "us_intl_dead_grave_and_dead_tilde_LSGT", "caps:none")
keyboard("liliums-lily58", "us_intl_dead_grave_and_dead_tilde_LSGT", "caps:none")
keyboard("apple-spi-keyboard", "us_intl_dead_grave_and_dead_tilde_escape_to_equal_LSGT", "caps:escape")
keyboard("at-translated-set-2-keyboard", "us_intl_dead_grave_and_dead_tilde_escape_to_equal_LSGT", "caps:escape")

---------------------------------
---- HOST, BINDS, WORKSPACES ----
---------------------------------

-- After LOOK AND FEEL so hosts can override it. A host may return
-- { scroll = { up=, down=, left=, right= } } for the cursor submap.
local _, host = pcall(require, "hyprland.hosts." .. (os.getenv("HYPRLAND_HOST") or ""))
if type(host) ~= "table" then host = {} end -- missing file, or it returned nothing

require("hyprland.workspaces")
require("hyprland.keybinds.default")
require("hyprland.keybinds." .. layout)

-- Cursor submap (similar to the Mouse mode in Sway)
local mainMod = "ALT"
local function submap_cmd(name) return "hyprctl dispatch 'hl.dsp.submap(\"" .. name .. "\")'" end
local scroll = host.scroll or {
    up = "wlrctl pointer scroll 10 0",
    down = "wlrctl pointer scroll -10 0",
    left = "wlrctl pointer scroll 0 -10",
    right = "wlrctl pointer scroll 0 10",
}

local function cursor_mode(on)
    hl.config({ cursor = { inactive_timeout = on and 0 or 3, hide_on_key_press = not on } })
    hl.dispatch(hl.dsp.submap(on and "cursor" or "reset"))
end

hl.bind(mainMod .. " + apostrophe", function() cursor_mode(true) end)

hl.define_submap("cursor", function()
    -- leave the submap while the picker grabs the keyboard, then come back
    local function picker(cmd)
        return hl.dsp.exec_cmd(submap_cmd("reset") .. " && " .. cmd .. " && " .. submap_cmd("cursor"))
    end
    -- Keyboard grid: one key picks a cell (1..0 q..p a..; z../), then hjkl
    hl.bind("c", picker("$HOME/.config/hypr/scripts/kbptr.sh"))
    -- Vim-style: hjkl halves the area, a accepts, s/d/f clicks, ; resets
    hl.bind("v", picker("wl-kbptr -c $HOME/.config/wl-kbptr/config-vim"))
    -- Auto-detect clickable regions with OpenCV
    hl.bind("a", picker("wl-kbptr -c $HOME/.config/wl-kbptr/config-detect"))

    hl.bind("j", hl.dsp.exec_cmd("wlrctl pointer move 0 10"), { repeating = true })
    hl.bind("k", hl.dsp.exec_cmd("wlrctl pointer move 0 -10"), { repeating = true })
    hl.bind("l", hl.dsp.exec_cmd("wlrctl pointer move 10 0"), { repeating = true })
    hl.bind("h", hl.dsp.exec_cmd("wlrctl pointer move -10 0"), { repeating = true })

    hl.bind("s", hl.dsp.exec_cmd("wlrctl pointer click left"))
    hl.bind("d", hl.dsp.exec_cmd("wlrctl pointer click middle"))
    hl.bind("f", hl.dsp.exec_cmd("wlrctl pointer click right"))

    hl.bind("e", hl.dsp.exec_cmd(scroll.up), { repeating = true })
    hl.bind("r", hl.dsp.exec_cmd(scroll.down), { repeating = true })
    hl.bind("t", hl.dsp.exec_cmd(scroll.left), { repeating = true })
    hl.bind("g", hl.dsp.exec_cmd(scroll.right), { repeating = true })

    hl.bind("escape", function() cursor_mode(false) end)
end)

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- nvim-wl-anywhere floating editor
hl.window_rule({
    match = { class = "nvim.wl-anywhere" },
    float = true,
    pin = true,
    stay_focused = true,
    size = { "monitor_w*0.7", "monitor_h*0.7" },
})

-- Ignore maximize requests from apps. You'll probably like this.
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- Fix some dragging issues with XWayland
hl.window_rule({
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
