#!/bin/bash

export PATH="$HOME/.local/share/mise/shims:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

ENV_FILE="$HOME/.config/dotfiles/.env"
[ -f "$ENV_FILE" ] && source "$ENV_FILE"

if [ -z "$GITLAB_URL" ] || [ -z "$GITLAB_USER_ID" ] || [ -z "$GITLAB_TOKEN" ]; then
  sketchybar --set '/gitlab_day_.*/' drawing=off
  exit 0
fi

# Events of the last 7 days, all pages ("after" is exclusive)
AFTER="$(date -v-7d '+%Y-%m-%d')"
DATES=""
PAGE=1
while :; do
  # The token goes through stdin so that it never shows up in `ps`
  BODY="$(printf 'header = "PRIVATE-TOKEN: %s"\n' "$GITLAB_TOKEN" |
    curl --silent --fail --max-time 10 --config - \
      "${GITLAB_URL%/}/api/v4/users/$GITLAB_USER_ID/events?after=$AFTER&per_page=100&page=$PAGE")" || exit 0
  DATES+="$(jq -r '.[].created_at[:10]' <<<"$BODY")"$'\n'
  [ "$(jq length <<<"$BODY")" -eq 100 ] || break
  PAGE=$((PAGE + 1))
done

color_for_count() {
  if (( $1 == 0 )); then echo "0x44ececef"
  elif (( $1 <= 9 )); then echo "0xffd2dcff"
  elif (( $1 <= 19 )); then echo "0xff7992f5"
  elif (( $1 <= 29 )); then echo "0xff4e65cd"
  else echo "0xff303470"
  fi
}

ARGS=()
for i in {0..6}; do
  DAY="$(date -v-$((6 - i))d '+%Y-%m-%d')"
  COUNT="$(grep -c "^$DAY" <<<"$DATES")"
  ARGS+=(--set "gitlab_day_$i" drawing=on icon.color="$(color_for_count "$COUNT")")
done
sketchybar "${ARGS[@]}"
