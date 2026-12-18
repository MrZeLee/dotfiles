hl.monitor({ output = "desc:LG Electronics LG HDR WQHD 0x0008CD21", mode = "preferred", position = "auto-left", scale = 1 })
-- vrr = 0: VRR in fullscreen makes CS2 go black/flicker on NVIDIA
hl.monitor({ output = "desc:ASUSTek COMPUTER INC ASUS VG279Q1A 0x0000AEB1", mode = "1920x1080@165.00Hz", position = "auto-right", scale = 1, transform = 0, vrr = 0 })
hl.monitor({ output = "desc:LG Electronics LG TV SSCR2 0x01010101", mode = "1920x1080@119.88Hz", position = "auto", scale = 1 })

hl.workspace_rule({ workspace = "3", monitor = "desc:LG Electronics LG HDR WQHD 0x0008CD21", default = true })
hl.workspace_rule({ workspace = "1", monitor = "desc:ASUSTek COMPUTER INC ASUS VG279Q1A 0x0000AEB1", default = true })

hl.window_rule({ match = { class = "^cs2$" }, monitor = "DP-3" })

-- NVIDIA primária, Intel secundária (links por driver via udev, ver nixos-config). Sem isto o aquamarine escolhe a iGPU Intel (boot_vga) como GPU
-- primária: o headless "stream" do Sunshine é alocado na Intel, o import do dmabuf
-- falha (EGL_BAD_MATCH) e o iris faz abort() -> Hyprland crasha, SDDM reloga, hyprlock.
hl.env("AQ_DRM_DEVICES", "/dev/dri/card-nvidia:/dev/dri/card-intel")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

hl.plugin.load(os.getenv("HYPRLAND_CSGO_VULKAN_FIX") .. "/lib/libcsgo-vulkan-fix.so")
if hl.plugin.csgo_vulkan_fix then
    hl.plugin.csgo_vulkan_fix.vkfix_app({ app = "cs2", w = 1440, h = 1080 })
    -- Whether to fix the mouse position. A select few apps might be wonky with this.
    hl.config({ plugin = { csgo_vulkan_fix = { fix_mouse = true } } })
end

-- SDDM autologins this host (so Wake-on-LAN from S5 lands in a running session
-- Sunshine can serve), which means no password was ever typed -- lock straight
-- away. Unlocking hyprlock is what unlocks the gnome-keyring too.
hl.on("hyprland.start", function()
    hl.exec_cmd("$HOME/.config/hypr/scripts/lock.sh")
end)

return {
    scroll = {
        up = "ydotool mousemove --wheel -- 5 0",
        down = "ydotool mousemove --wheel -- -5 0",
        left = "ydotool mousemove --wheel -- 0 5",
        right = "ydotool mousemove --wheel -- 0 -5",
    },
}
