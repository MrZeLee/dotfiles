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

# Function to restart wallpaper daemon
restart_wallpaper() {
    swww kill &> /dev/null
    swww-daemon &> /dev/null &!
}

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

# Restart wallpaper daemon
restart_wallpaper
