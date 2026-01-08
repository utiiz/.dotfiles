#!/bin/bash

# Ensure required tools and variables
PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

# Config
GITLAB_API="https://gitlab.example.com/api/v4"
GITLAB_USER="0"

# Source token from secure file
if [ -f "$HOME/.gitlab_token" ]; then
  source "$HOME/.gitlab_token"
else
  echo "Error: GitLab token file not found at $HOME/.gitlab_token" | tee -a "$LOG_FILE"
  exit 1
fi

# Extract item name from ENV (provided by SketchyBar)
ITEM_NAME="$NAME"  # e.g., gitlab_day_0

echo "Processing item: $ITEM_NAME"

[ -z "${ITEM_NAME}" ] && exit 0

# Get the day index from item name (0 = 6 days ago, 6 = today)
INDEX="${ITEM_NAME##*_}"

# Compute the date for that index (macOS date)
TARGET_DATE=$(date -j -v-"$((6 - INDEX))"d "+%Y-%m-%d")
AFTER_DATE=$(date -j -v-"$((6 - INDEX + 1))"d "+%Y-%m-%d")

if [ $((6 - INDEX - 1)) -lt 0 ]; then
  BEFORE_DATE=$(date -j -v+1d "+%Y-%m-%d")
else
  BEFORE_DATE=$(date -j -v-"$((6 - INDEX - 1))"d "+%Y-%m-%d")
fi

# Fetch commits just for this day
count=$(
  curl --silent --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
    "$GITLAB_API/users/$GITLAB_USER/events?after=$AFTER_DATE&before=$BEFORE_DATE&per_page=1000" \
  | jq -r '.[].created_at' \
  | grep -c "^$TARGET_DATE"
)

count=$(echo "$count" | tr -d '[:space:]')
if ! [[ "$count" =~ ^[0-9]+$ ]]; then
  echo "Invalid count: '$count', defaulting to 0"
  count=0
fi

# Map count to color
color_for_count() {
  local c=$1
  if (( c == 0 )); then echo "0x44ececef"
  elif (( c <= 9 )); then echo "0xffd2dcff"
  elif (( c <= 19 )); then echo "0xff7992f5"
  elif (( c <= 29 )); then echo "0xff4e65cd"
  else echo "0xff303470"
  fi
}

COLOR=$(color_for_count $count)
echo "Count for $TARGET_DATE: $count"
echo "Color for count: $COLOR"

# Set icon color
sketchybar --set "$ITEM_NAME" icon.color="$COLOR"
