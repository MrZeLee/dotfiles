local names = { "T", "E", "M", "S", "D", "Z", "O", "G", "1", "2" }
for i, name in ipairs(names) do
    hl.workspace_rule({ workspace = tostring(i), default_name = name })
end

-- Launch an app when its workspace is created empty (old on-created-empty)
local on_created_empty = {
    ["2"] = { "librewolf", { workspace = "2 silent" } },
    -- TODO: make teams only open when I'm working
    ["3"] = { "vesktop", { workspace = "3 silent" } },
    ["4"] = { "terminology --scale=2.0 -e spotify_player", {} },
    ["6"] = { "keepassxc", { workspace = "6 silent" } },
    ["8"] = { "steam", { workspace = "8 silent" } },
}
hl.on("workspace.created", function(ws)
    local app = on_created_empty[ws.addressable_name]
    if ws.is_empty and app then hl.exec_cmd(app[1], app[2]) end
end)

local function rule(match, effects)
    effects.match = match
    hl.window_rule(effects)
end

rule({ initial_class = "^vesktop$" }, { workspace = "3" })
rule({ class = "^org.keepassxc.KeePassXC$" }, { workspace = "6" })

rule({ class = "^(steam)" }, { workspace = "8 silent" })
rule({ class = "gamescope" }, { workspace = "8" })
rule({ initial_class = "cs2" }, { workspace = "8" })
rule({ initial_class = "^(steam_app_)(.*)" }, { workspace = "8" })
rule({ initial_class = "^(steam_app_)(.*)$" }, { immediate = true, fullscreen = true })
-- gamemoderun SDL_AUDIO_DRIVER=pipewire MANGOHUD=1 %command% -vulkan -forcenovsync -window -nojoy -w 1440 -h 1080 -tickrate 128 -trusted -novid +fps_max 200 +cl_forcepreload 1 -refresh 165
rule({ initial_class = "^(steam_app_.*|cs2)$" }, { render_unfocused = true })
rule({ class = "^cs2$" }, { border_size = 0, rounding = 0 })

rule({ class = ".*" }, { opacity = "1 override 0.8 override 1.0 override" })
rule({ tag = "float" }, { opacity = "1 override 1 override 1 override" })
rule({ class = "com.mitchellh.ghostty" }, { opacity = "0.9 override 0.6 override 1.0 override" })
rule({ class = "org.wezfurlong.wezterm" }, { opacity = "0.9 override 0.6 override 1.0 override" })
rule({ class = "kitty" }, { opacity = "0.9 override 0.6 override 1.0 override" })
rule({ tag = "hide" }, { opacity = "0" })

rule({ class = "^org.pulseaudio.pavucontrol$" }, { float = true, pin = true, tag = "+float" })
