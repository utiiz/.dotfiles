#!/bin/bash
sketchybar --add item work_button right\
           --set work_button label="" \
                 label.font="JetBrainsMono Nerd Font:Bold:15.0" \
                 label.color=$RED                   \
                 drawing=off \
                 click_script="NAME=work_button $PLUGIN_DIR/pomodoro.sh"
