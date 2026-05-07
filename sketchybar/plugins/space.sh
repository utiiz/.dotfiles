#!/bin/bash
source "$CONFIG_DIR/colors.sh"

case "$NAME" in
  Dev)           COLOR="$YELLOW" ;;
  Browser)       COLOR="$ORANGE" ;;
  Communication) COLOR="$RED" ;;
  Music)         COLOR="$GREEN" ;;
  Test)          COLOR="$BLUE" ;;
  Infra)         COLOR="$MAGENTA" ;;
  *)             COLOR="$GREY" ;;
esac

FOCUSED="${INFO:-$(aerospace list-workspaces --focused)}"

default=(
    icon.background.height=10
    icon.background.corner_radius=10
    icon.padding_right=5
    icon.padding_left=5
    icon.background.color="$GREY"
)

focused=(
    icon.background.drawing=true
    icon.background.height=10
    icon.background.corner_radius=10
    icon.padding_right=15
    icon.padding_left=15
    icon.background.color="${COLOR}"
)

if [[ "$FOCUSED" == "$NAME" ]]
then
    sketchybar --animate linear 5 \
               --set "$NAME" "${focused[@]}"
else
    sketchybar --animate linear 5 \
               --set "$NAME" "${default[@]}"
fi
