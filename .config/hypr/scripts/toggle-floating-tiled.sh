#!/usr/bin/env bash

hyprctl -q dispatch "hl.dsp.focus({ window = '$(if [[ $(hyprctl activewindow -j | jq ."floating") == "true" ]]; then echo "tiled"; else echo "floating"; fi;)' })"
