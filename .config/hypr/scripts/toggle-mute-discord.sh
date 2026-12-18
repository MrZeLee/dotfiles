#!/usr/bin/env bash

# Check if Discord is already focused
current_window_address=$(hyprctl activewindow -j | jq -r '.address')

discord_address=$(hyprctl clients -j | jq -r '[.[] | select(.initialClass == "vesktop" and .initialTitle != "Discord Popout")][0] | .address')

if [[ "$current_window_address" != "$discord_address" ]]; then
  hyprctl -q dispatch "hl.dsp.focus({ window = 'address:$discord_address' })"
  hyprctl -q dispatch "hl.dsp.send_shortcut({ mods = 'CTRL SHIFT', key = 'M', window = 'address:$discord_address' })"
  hyprctl -q dispatch 'hl.dsp.focus({ last = true })'
else
  hyprctl -q dispatch "hl.dsp.send_shortcut({ mods = 'CTRL SHIFT', key = 'M', window = 'address:$discord_address' })"
fi
