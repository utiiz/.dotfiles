#!/bin/bash

source "$CONFIG_DIR/icons.sh"

SCRIPT_NAME="keep_awake.py"
SCRIPT_PATH="$HOME/lab/keep_awake/$SCRIPT_NAME"

update() {
  PID=$(pgrep -f $SCRIPT_NAME)

  if [ -z "$PID" ]; then
    COLOR="$RED"
  else
    COLOR="$GREEN"
  fi

  sketchybar --set $NAME icon.color="$COLOR"
}

toggle() {
  PID=$(pgrep -f $SCRIPT_NAME)

  if [ -z "$PID" ]; then
    # Start script
    py $SCRIPT_PATH >/dev/null 2>&1 &
  else
    # Kill script
    kill $PID
  fi

  # Trigger update
  sketchybar --trigger awake_update
}

case "$SENDER" in
  "mouse.clicked") toggle ;;
  "awake_update") update ;;
esac

