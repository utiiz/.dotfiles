#!/bin/bash

aerospace list-windows --all --json | jq -c '.[]' | while read -r window; do
    id=$(echo "$window" | jq '."window-id"')
    title=$(echo "$window" | jq -r '."window-title"')
    app=$(echo "$window" | jq -r '."app-name"')
    appsToSkip=("System Settings" "Settings" "System Preferences")

    # Skip windows that are in the skip list
    if [[ " ${appsToSkip[@]} " =~ " $app " ]]; then
        continue
    fi

    if [[ -z "$title" || "$title" == "null" ]]; then
        aerospace close --window-id "$id"
    fi
done
