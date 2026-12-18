hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@165.00Hz", position = "auto-left", scale = 1, transform = 3 })
hl.monitor({ output = "eDP-1", mode = "3024x1890@60.00000Hz", position = "auto-down", scale = 1.35 })
hl.monitor({ output = "desc:AOC 24B3HA2 AUFR19A004065", mode = "1920x1080@100.00Hz", position = "auto-up", scale = 1 })

-- Lid closed (only stays awake when docked): drop the internal screen
hl.bind("switch:on:Apple SMC power/lid events", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/lid.sh on"), { locked = true })
hl.bind("switch:off:Apple SMC power/lid events", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/lid.sh off"), { locked = true })

hl.config({
    decoration = { shadow = { enabled = false }, blur = { enabled = false } },
    animations = { enabled = false },
})

if hl.plugin.hyprcapture then
    hl.bind("XF86LaunchA", function() hl.plugin.hyprcapture.open() end)
    hl.bind("SHIFT + XF86LaunchA", function() hl.plugin.hyprcapture.open("fullscreen") end)
end

hl.bind("SHIFT + XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -d 'kbd_backlight' s 10%+"), { locked = true, repeating = true })
hl.bind("SHIFT + XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d 'kbd_backlight' s 10%-"), { locked = true, repeating = true })

return {
    scroll = {
        up = "ydotool mousemove --wheel -- 5 0",
        down = "ydotool mousemove --wheel -- -5 0",
        left = "ydotool mousemove --wheel -- 0 5",
        right = "ydotool mousemove --wheel -- 0 -5",
    },
}
