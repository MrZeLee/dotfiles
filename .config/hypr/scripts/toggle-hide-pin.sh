#!/usr/bin/env bash

on=$(hyprctl repl 'hl.get_config("animations.enabled")')
hyprctl -q eval 'hl.config({ animations = { enabled = false } })'
# restore on every exit, including the early `exit 1`s below
trap 'hyprctl -q eval "hl.config({ animations = { enabled = $on } })"' EXIT

# d <window address> <lua dispatcher table fields>: dispatch on that window
d() { hyprctl -q dispatch "$2({ window = 'address:$1', $3 })"; }

# Get Hyprland clients
windows=$(hyprctl clients -j)
if [ -z "$windows" ]; then
  echo "No windows found."
  exit 1
fi

# Get sink inputs from pactl
audio_streams=$(pactl --format json list sink-inputs)
if [ -z "$audio_streams" ]; then
  echo "No audio streams found."
  exit 1
fi

# Get the PipeWire clients from pw-cli
pipewire_clients=$(pw-cli list-objects)
if [ -z "$pipewire_clients" ]; then
  echo "No PipeWire clients found."
  exit 1
fi

count=0

# Iterate over each Hyprland client
while read -r window; do
  # Extract window details
  pid=$(echo "$window" | jq -r '.pid')
  floating=$(echo "$window" | jq -r '.floating')
  pinned=$(echo "$window" | jq -r '.pinned')
  address=$(echo "$window" | jq -r '.address')
  tags=$(echo "$window" | jq -r '.tags')

  # Check if the window is floating or pinned
  if [ "$floating" == "true" ] && [[ "$pinned" == "true" ]]; then
    if [[ ! "$tags" == *"\"hide\""* ]]; then
      # Hide the window
      d "$address" hl.dsp.window.tag "tag = '+hide'"
      d "$address" hl.dsp.window.move "x = 5000, y = 5000, relative = true"
      ((count++))

      # Check if the window's PID matches any audio stream
      object_serial=$(echo "$pipewire_clients" | grep -B4 "pipewire.sec.pid = \"$pid\"" | grep "object.serial = " | awk -F'"' '{print $2}')

      stream=$(echo "$audio_streams" | jq -c --arg window_pid "$pid" '.[] | select(.properties."application.process.id" == $window_pid and .corked == false)')

      if [ -n "$object_serial" ] || [ -n "$stream" ]; then
        if [ -z "$stream" ]; then
          stream=$(echo "$audio_streams" | jq -c --arg object_serial "$object_serial" '.[] | select(.client == $object_serial and .corked == false)')
        fi

        if [ -n "$stream" ]; then
          # Send a space key to the window
          d "$address" hl.dsp.window.tag "tag = '+paused'"
          d "$address" hl.dsp.send_shortcut "mods = '', key = 'space'"
        fi
      fi
    fi
  fi
done < <(echo "$windows" | jq -c '.[]') 

# If no windows were hidden, restore windows with the "hide" tag
if [ "$count" -eq 0 ]; then
  echo "$windows" | jq -c '.[]' | while read -r window; do
    address=$(echo "$window" | jq -r '.address')
    tags=$(echo "$window" | jq -r '.tags')

      # Check if the window has the "hide" tag
      if [[ "$tags" == *"\"hide\""* ]]; then
        # Remove the "hide" tag and move the window back
        d "$address" hl.dsp.window.move "x = -5000, y = -5000, relative = true"
        d "$address" hl.dsp.window.tag "tag = '-hide'"
      fi
      if [[ "$tags" == *"\"paused\""* ]]; then
        d "$address" hl.dsp.send_shortcut "mods = '', key = 'space'"
        d "$address" hl.dsp.window.tag "tag = '-paused'"
      fi
  done
fi
