#!/bin/bash
sketchybar --add item pomodoro_launcher right \
           --set pomodoro_launcher  \
                 label="" \
                 label.font="JetBrainsMono Nerd Font:Bold:15.0" \
                 label.color=$RED                   \
                 padding_left=0                     \
                 padding_right=10                    \
                 click_script="$PLUGIN_DIR/pomodoro_launcher.sh"
