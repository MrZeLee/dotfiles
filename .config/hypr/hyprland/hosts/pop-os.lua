-- Pop!_OS with Intel Arc GPU
-- Laptop display: BOE NE160QDM-NY2 (2560x1600@120Hz)

hl.monitor({ output = "eDP-1", mode = "2560x1600@119.93Hz", position = "0x0", scale = 1 })
-- Fixed position: with `auto` the monitor gets re-laid out (and blanks) when
-- eDP-1 is disabled by the lid switch below
hl.monitor({ output = "desc:ASUSTek COMPUTER INC ASUS VG279Q1A 0x0000AEB1", mode = "preferred", position = "2560x0", scale = 1 })
hl.monitor({ output = "desc:LG Electronics LG HDR WQHD 0x0008CD21", mode = "3440x1440@49.99Hz", position = "auto-left", scale = 1 })

-- Lid closed: drop the internal screen; reopen: restore it (rule in the script)
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/lid.sh on"), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/lid.sh off"), { locked = true })
hl.bind("mouse:274", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/toggle-hide-pin.sh"))

hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })

-- Intel Arc / Mesa environment variables
hl.env("LIBVA_DRIVER_NAME", "iHD")
hl.env("VDPAU_DRIVER", "va_gl")
-- Enable hardware video acceleration
hl.env("MOZ_ENABLE_WAYLAND", "1")
