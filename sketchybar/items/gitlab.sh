#!/bin/bash

for i in {0..6}; do
  sketchybar --add item gitlab_day_$i left \
             --set gitlab_day_$i icon="" \
             icon.color="0x44ececef" \
             icon.font="JetBrainsMono Nerd Font:Bold:13.0" \
             icon.padding_left=1 \
             icon.padding_right=1 \
             background.padding_left=0 \
              background.padding_right=0 \
             label.drawing="off" \
             update_freq=6 \
             script="$PLUGIN_DIR/gitlab.sh"
done
