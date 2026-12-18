local mainMod = "ALT"
local terminal = "ghostty"
local menu = 'fuzzel --terminal "' .. terminal .. '"'
local scripts = "$HOME/.config/hypr/scripts/"
local exec = hl.dsp.exec_cmd

hl.bind(mainMod .. " + SHIFT + DELETE", exec("wezterm -e btop", { fullscreen = true }))
hl.bind("SUPER + B", exec(scripts .. "restart-waybar.sh"))
hl.bind("SUPER + N", exec('$HOME/.local/share/nvim-wl-anywhere/nvim-wl-anywhere.sh --term ghostty --term-opts "--class=nvim.wl-anywhere -e" --copy-selected'))

hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + Q", hl.dsp.exit())
hl.bind("SUPER + SPACE", exec(menu))
hl.bind("SUPER + SHIFT + L", exec(scripts .. "lock.sh"))
hl.bind("SUPER + H", exec(scripts .. "toggle-hide-pin.sh"))
hl.bind("SUPER + F", exec(scripts .. "toggle-hide-pin.sh"))
hl.bind("SUPER + R", exec(scripts .. "change-wallpaper.sh"))
hl.bind("SUPER + SHIFT + R", exec(scripts .. "rotate-monitor.sh"))
hl.bind("SUPER + D", exec(scripts .. "toggle-deafen-discord.sh"))
hl.bind("SUPER + M", exec(scripts .. "toggle-mute-discord.sh"))

if hl.plugin.hyprcapture then
    hl.bind("PRINT", function() hl.plugin.hyprcapture.open() end)
    hl.bind("SHIFT + PRINT", function() hl.plugin.hyprcapture.open("fullscreen") end)
end
-- Screen recording (toggle): select a region, press again to stop
hl.bind("SUPER + PRINT", exec(scripts .. "record-toggle.sh"))
hl.bind("SUPER + ALT + PRINT", exec(scripts .. "record-toggle.sh gif"))
hl.bind(mainMod .. " + RETURN", exec(terminal))

hl.bind(mainMod .. " + SHIFT + SPACE", function()
    hl.dispatch(hl.dsp.window.float())
    hl.dispatch(hl.dsp.window.tag({ tag = "float" }))
end)
hl.bind(mainMod .. " + P", hl.dsp.window.pin())
hl.bind(mainMod .. " + SEMICOLON", hl.dsp.window.cycle_next())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

hl.bind(mainMod .. " + SLASH", hl.dsp.workspace.move({ monitor = "+1" }))

-- Switch to / move the active window (silently) to workspace 1..10
for i, key in ipairs({ "T", "E", "M", "S", "D", "Z", "O", "G", "1", "2" }) do
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Toggle the active window in/out of the "magic" special workspace
hl.bind("SUPER + S", function()
    hl.dispatch(hl.dsp.workspace.toggle_special("magic"))
    hl.dispatch(hl.dsp.window.move({ workspace = "+0" }))
    hl.dispatch(hl.dsp.workspace.toggle_special("magic"))
    hl.dispatch(hl.dsp.window.move({ workspace = "special:magic" }))
    hl.dispatch(hl.dsp.workspace.toggle_special("magic"))
end)

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", exec("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute", exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), held)
hl.bind("XF86AudioMicMute", exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), held)
hl.bind("XF86MonBrightnessUp", exec("brightnessctl s 10%+"), held)
hl.bind("XF86MonBrightnessDown", exec("brightnessctl s 10%-"), held)

-- Requires playerctl
hl.bind("XF86AudioNext", exec("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", exec("playerctl previous"), { locked = true })

-- Resize/move submap
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.submap("resize"))

hl.define_submap("resize", function()
    local rep = { repeating = true }
    hl.bind("SHIFT + h", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), rep)
    hl.bind("SHIFT + j", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), rep)
    hl.bind("SHIFT + k", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), rep)
    hl.bind("SHIFT + l", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), rep)

    hl.bind("Left", hl.dsp.window.move({ x = -10, y = 0, relative = true }), rep)
    hl.bind("Down", hl.dsp.window.move({ x = 0, y = 10, relative = true }), rep)
    hl.bind("Up", hl.dsp.window.move({ x = 0, y = -10, relative = true }), rep)
    hl.bind("Right", hl.dsp.window.move({ x = 10, y = 0, relative = true }), rep)

    hl.bind("p", exec(scripts .. "pin.sh"), rep)

    -- key grid: row r, column c -> 4x5 grid cell (r, c); SHIFT -> 5x4 grid cell (c, r)
    local grid = { { "1", "2", "3", "4", "5" }, { "q", "w", "e", "r", "t" }, { "a", "s", "d", "f", "g" }, { "z", "x", "c", "v", "b" } }
    for r, row in ipairs(grid) do
        for c, key in ipairs(row) do
            hl.bind(key, exec(string.format("%smove.sh 4 5 %d %d", scripts, r - 1, c - 1)), rep)
            hl.bind("SHIFT + " .. key, exec(string.format("%smove.sh 5 4 %d %d", scripts, c - 1, r - 1)), rep)
        end
    end

    hl.bind("h", exec(scripts .. "move.sh 3 3 1 0"), rep)
    hl.bind("j", exec(scripts .. "move.sh 3 3 2 1"), rep)
    hl.bind("k", exec(scripts .. "move.sh 3 3 0 1"), rep)
    hl.bind("l", exec(scripts .. "move.sh 3 3 1 2"), rep)
    hl.bind("SPACE", exec(scripts .. "move.sh 3 3 1 1"), rep)

    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("code:9", hl.dsp.submap("reset")) -- fix adv keyboard escape
    hl.bind("catchall", hl.dsp.submap("reset"))
end)
