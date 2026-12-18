#!/usr/bin/env bash

# Lid switch: drop the internal screen and keep the external monitor on the
# workspace it already had (Hyprland would otherwise focus the one moved over
# from eDP-1).
#   lid.sh on   -> lid closed
#   lid.sh off  -> lid opened, re-enable eDP-1 (hl.monitor merges into the
#                  host's existing eDP-1 rule, so mode/position/scale are kept)

case "$1" in
on)
  ws=$(hyprctl monitors -j | jq '[.[] | select(.name != "eDP-1")][0].activeWorkspace.id')
  # no external monitor: leave eDP-1 alone, the system just suspends
  [ "$ws" = null ] && exit 0
  hyprctl -q eval 'hl.monitor({ output = "eDP-1", disabled = true })'
  # the rule is applied on the next compositor tick; wait for eDP-1 to be gone
  for _ in $(seq 20); do
    hyprctl monitors -j | jq -e 'any(.[]; .name == "eDP-1")' >/dev/null || break
    sleep 0.1
  done
  [ "$ws" != null ] && hyprctl -q dispatch "hl.dsp.focus({ workspace = $ws })"
  ;;
off)
  hyprctl -q eval 'hl.monitor({ output = "eDP-1", disabled = false })'
  ;;
esac
