hl.monitor({ output = "desc:Chimei Innolux Corporation 0x1521", mode = "1920x1080@144.00Hz", position = "auto-left", scale = 1, transform = 0 })
hl.monitor({ output = "desc:ASUSTek COMPUTER INC ASUS VG279Q1A 0x0000AEB1", mode = "1920x1080@144.01Hz", position = "auto-right", scale = 1, transform = 0 })

hl.workspace_rule({ workspace = "1", monitor = "desc:ASUSTek COMPUTER INC ASUS VG279Q1A 0x0000AEB1", default = true })
hl.workspace_rule({ workspace = "3", monitor = "desc:Chimei Innolux Corporation 0x1521", default = true })

hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

hl.plugin.load(os.getenv("HYPRLAND_CSGO_VULKAN_FIX") .. "/lib/libcsgo-vulkan-fix.so")
if hl.plugin.csgo_vulkan_fix then
    hl.plugin.csgo_vulkan_fix.vkfix_app({ app = "cs2", w = 1440, h = 1080 })
    -- Whether to fix the mouse position. A select few apps might be wonky with this.
    hl.config({ plugin = { csgo_vulkan_fix = { fix_mouse = true } } })
end

-- fix ghostmonitor
-- hyprctl eval 'hl.monitor({ output = "HDMI-A-1", disabled = true })'
-- hyprctl eval 'hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@144.01Hz", position = "auto-right", scale = 1 })'
