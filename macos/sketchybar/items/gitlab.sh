#!/bin/bash

# Seven squares, oldest to newest. Hidden until ~/.config/dotfiles/.env is filled.
for i in {0..6}; do
  sketchybar --add item gitlab_day_$i left \
             --set gitlab_day_$i icon="$(printf '\xef\x83\x88')" \
             drawing=off \
             icon.color="0x44ececef" \
             icon.font="JetBrainsMono Nerd Font:Bold:13.0" \
             icon.padding_left=1 \
             icon.padding_right=1 \
             background.padding_left=0 \
             background.padding_right=0 \
             label.drawing="off"
done

# One hidden item refreshes the seven squares
sketchybar --add item gitlab_sync left \
           --set gitlab_sync drawing=off updates=on update_freq=180 \
           script="$PLUGIN_DIR/gitlab.sh"
