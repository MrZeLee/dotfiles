-- hy3 is only available on the config pass after the plugin got loaded
local hy3 = hl.plugin.hy3
if not hy3 then return end

local mainMod = "ALT"

hl.bind(mainMod .. " + SPACE", hy3.toggle_focus_layer())
hl.bind(mainMod .. " + V", hy3.make_group("v"))
hl.bind(mainMod .. " + B", hy3.make_group("h"), { repeating = true })
hl.bind(mainMod .. " + COMMA", hy3.change_group("opposite"))
hl.bind(mainMod .. " + PERIOD", hy3.change_group("toggletab"))
hl.bind(mainMod .. " + SHIFT + PERIOD", hy3.make_group("tab", { ephemeral = true }))

for key, dir in pairs({ H = "l", J = "d", K = "u", L = "r" }) do
    hl.bind(mainMod .. " + " .. key, hy3.move_focus(dir))
    hl.bind(mainMod .. " + SHIFT + " .. key, hy3.move_window(dir))
end

hl.config({
    plugin = {
        hy3 = {
            -- 0 = remove the nested group, 1 = keep it, 2 = keep it only if its parent is a tab group
            node_collapse_policy = 2,
            -- offset from group split direction when only one window is in a group
            group_inset = 5,
            -- if a tab group will automatically be created for the first window spawned in a workspace
            tab_first_window = false,

            tabs = {
                height = 11,
                padding = 2,
                from_top = false,
                radius = 6,
                render_text = false,
                text_center = true,
                text_font = "Sans",
                text_height = 8,
                text_padding = 3,
                colors = {
                    active = "rgba(50a0e0ff)",
                    active_border = "rgba(70b0c0ff)",
                    active_text = "rgba(000000ff)",
                    urgent = "rgba(ff4f4fff)",
                    urgent_border = "rgba(ff8080ff)",
                    urgent_text = "rgba(000000ff)",
                    inactive = "rgba(30303050)",
                    inactive_border = "rgba(50505090)",
                    inactive_text = "rgba(ffffffff)",
                },
                -- blur is only visible when the above colors are not opaque
                blur = true,
                opacity = 1.0,
            },

            autotile = {
                enable = false,
                ephemeral_groups = true,
                -- -1 = never split, 0 = always split, <n> = pixel size to split at
                trigger_width = 0,
                trigger_height = 0,
                workspaces = "all",
            },
        },
    },
})
