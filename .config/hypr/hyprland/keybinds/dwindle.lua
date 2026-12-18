local mainMod = "ALT"

hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/toggle-floating-tiled.sh"))

for key, dir in pairs({ H = "l", J = "d", K = "u", L = "r" }) do
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end
