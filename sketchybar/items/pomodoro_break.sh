#!/bin/bash
sketchybar --add item break_button right \
           --set break_button label="" \
                 label.font="JetBrainsMono Nerd Font:Bold:15.0" \
                 label.color=$RED                   \
                 drawing=off \
                 click_script="NAME=break_button $PLUGIN_DIR/pomodoro.sh"
