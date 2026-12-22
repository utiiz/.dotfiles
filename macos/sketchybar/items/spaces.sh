#!/bin/bash

# One dot per Spaceman workspace, 1 to 6
sketchybar --add event spaceman_workspace_change

for sid in 1 2 3 4 5 6; do
  space=(
    script="$PLUGIN_DIR/space.sh"
    click_script="spaceman ctl switch $sid"
    icon.background.drawing=on
    icon.background.color="$GREY"
    icon.background.height=10
    icon.background.corner_radius=10
    icon.padding_right=5
    icon.padding_left=5
  )

  sketchybar --add item "space.$sid" center \
             --set "space.$sid" "${space[@]}" \
             --subscribe "space.$sid" spaceman_workspace_change
done

# Spaceman has no event hook: a small watcher turns its state into sketchybar events
pkill -f "$PLUGIN_DIR/spaceman_watch.sh" 2>/dev/null
"$PLUGIN_DIR/spaceman_watch.sh" >/dev/null 2>&1 &
