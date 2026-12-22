#!/bin/bash
source "$CONFIG_DIR/colors.sh"

# ACTIVE comes from spaceman_watch.sh; ignore the initial forced run
[ "$SENDER" = "spaceman_workspace_change" ] || exit 0

SID="${NAME#space.}"

# Same colors as yasb on Windows
case "$SID" in
  1) COLOR="$YELLOW" ;;
  2) COLOR="$ORANGE" ;;
  3) COLOR="$RED" ;;
  4) COLOR="$MAGENTA" ;;
  5) COLOR="$BLUE" ;;
  6) COLOR="$GREEN" ;;
esac

if [[ " $ACTIVE " == *" $SID "* ]]; then
  PADDING=15
else
  PADDING=5
  COLOR="$GREY"
fi

sketchybar --animate linear 5 \
           --set "$NAME" icon.padding_left=$PADDING icon.padding_right=$PADDING \
                         icon.background.color="$COLOR"
