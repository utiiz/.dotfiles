#!/bin/bash

# Polls Spaceman and triggers an event only when the visible workspaces change
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

last=""
while pgrep -x sketchybar >/dev/null; do
  # One workspace per display, e.g. "1 2". Empty while Spaceman is not running.
  active="$(spaceman ctl status 2>/dev/null | jq -r '.active_workspaces | map(tostring) | join(" ")' 2>/dev/null)"
  if [ "$active" != "$last" ]; then
    sketchybar --trigger spaceman_workspace_change ACTIVE="$active"
    last="$active"
  fi
  sleep 0.3
done
