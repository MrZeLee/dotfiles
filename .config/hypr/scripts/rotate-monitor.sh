#!/usr/bin/env bash

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        clockwise|counter-clockwise)
            direction=$1
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [clockwise|counter-clockwise]"
            exit 1
            ;;
    esac
done

# Set default direction if not specified
direction=${direction:-"clockwise"}

# Get the monitor for this workspace
monitor=$(hyprctl activeworkspace -j | jq --raw-output '.monitor')
if [ -z "$monitor" ]; then
    echo "No active Monitor found."
    exit 1
fi

# Get current transform and description for the monitor
current_transform=$(hyprctl monitors -j | jq -r ".[] | select(.name == \"$monitor\") | .transform")
monitor_desc=$(hyprctl monitors -j | jq -r ".[] | select(.name == \"$monitor\") | .description")

# Calculate new transform
if [ "$direction" = "clockwise" ]; then
    # Clockwise rotation (0->1->2->3->0)
    new_transform=$((current_transform - 1))
    if [ $new_transform -lt 0 ]; then
        new_transform=3
    fi
else
    # Counter-clockwise rotation (0->3->2->1->0)
    new_transform=$((current_transform + 1))
    if [ $new_transform -gt 3 ]; then
        new_transform=0
    fi
fi

# hl.monitor merges into the existing rule for that output, so only the
# transform changes. Use the desc: key when the host config defines it that way.
output="$monitor"
if [ -n "$monitor_desc" ] && grep -qsF "\"desc:$monitor_desc\"" "$HOME"/.config/hypr/hyprland/hosts/*.lua; then
    output="desc:$monitor_desc"
fi
hyprctl -q eval "hl.monitor({ output = '$output', transform = $new_transform })"

if (( new_transform % 2 )); then
    # Portrait (90°/270°): wallpaper from the 0.56 folder. The cached
    # landscape choice is left alone so rotating back restores it.
    portrait_dir="$HOME/.config/waypaper/wallpapers/0.56"
    # Prefer the portrait version of the current wallpaper: same name once the
    # "<W>x<H>_" prefix and extension are stripped
    # (manga-samurai.png -> 1215x2160_manga-samurai.png); else a random one.
    name() { basename "$1" | sed -E 's/^[0-9]+x[0-9]+_//; s/\.[^.]*$//'; }
    current=$(name "$(readlink -f "$HOME/.cache/hyprpaper/${monitor_desc}-monitor")")
    wallpaper=""
    for f in "$portrait_dir"/*; do
        [ "$(name "$f")" = "$current" ] && wallpaper=$f && break
    done
    [ -z "$wallpaper" ] && wallpaper=$(find "$portrait_dir" -type f \( -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" \) | shuf -n 1)
    [ -n "$wallpaper" ] && hyprctl hyprpaper wallpaper "$monitor,$wallpaper"
else
    # Landscape: re-apply the monitor's cached wallpaper
    "$HOME/.config/hypr/scripts/restore-wallpaper.sh" >/dev/null
fi
