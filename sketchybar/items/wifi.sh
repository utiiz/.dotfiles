#!/bin/bash

source "$CONFIG_DIR/icons.sh"

keep_awake=(
  padding_right=7
  label.width=0
  icon="$KEEP_AWAKE_OFF"
  script="$PLUGIN_DIR/keep_awake.sh"
)

sketchybar --add item keep_awake right \
           --set keep_awake "${keep_awake[@]}" \
           --subscribe keep_awake mouse.clicked keep_awake_update

