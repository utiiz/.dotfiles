#!/bin/bash

source "$CONFIG_DIR/icons.sh"

keep_awake=(
  icon=$MOUSE
  icon.font="$FONT:Black:16.0"
  icon.color=$WHITE
  label.drawing=off
  padding_right=7
  padding_left=0
)

sketchybar --add item awake right                  \
           --set awake "${keep_awake[@]}"          \
            --subscribe awake mouse.clicked awake_update
