#!/bin/bash

number_of_monitors=$(aerospace list-monitors --json | jq length)

if [[ $number_of_monitors -eq 1 ]]; then
    apps=("Warp" "Zen" "Google Chrome" "Cypress" "Microsoft Teams" "Spotify" "Beekeeper Studio" "Postman")
    spaces=(1 2 2 2 3 4 5 6)

    # Create a simple mapping of window_id -> workspace
    window_ids=()
    window_workspaces=()

    for ws in {1..8}; do
        windows_json=$(aerospace list-windows --json --workspace "$ws")
        ids=($(echo "$windows_json" | jq '.[] | .["window-id"]'))

        for id in "${ids[@]}"; do
            window_ids+=("$id")
            window_workspaces+=("$ws")
        done
    done

    echo "Window IDs: ${window_ids[@]}"
    echo "Window Workspaces: ${window_workspaces[@]}"

    for i in "${!apps[@]}"; do
        app="${apps[$i]}"
        space="${spaces[$i]}"

        for j in "${!window_ids[@]}"; do
            window_id="${window_ids[$j]}"
            workspace="${window_workspaces[$j]}"

            this_app=$(aerospace list-windows --json --all | jq -c --arg id $window_id '.[] | (select(.["window-id"] == ($id|tonumber))) | .["app-name"]')
            echo "Checking app: $this_app in workspace $workspace"
            
            if [[ "$this_app" == "\"$app\"" ]]; then
                if [[ "$workspace" -ne "$space" ]]; then
                    echo "Moving $app from workspace $workspace to space $space"
                    aerospace move-node-to-workspace --window-id "$window_id" "$space"
                else
                    echo "$app is already in the correct workspace ($space)"
                fi
            fi
        done
    done
else
    apps=("Warp" "Microsoft Teams" "Spotify" "Beekeeper Studio" "Postman")
    spaces=(1 2 3 4 5)

    # Create a simple mapping of window_id -> workspace
    window_ids=()
    window_workspaces=()

    for ws in {1..12}; do
        windows_json=$(aerospace list-windows --json --workspace "$ws")
        ids=($(echo "$windows_json" | jq '.[] | .["window-id"]'))

        for id in "${ids[@]}"; do
            window_ids+=("$id")
            window_workspaces+=("$ws")
        done
    done

    echo "Window IDs: ${window_ids[@]}"
    echo "Window Workspaces: ${window_workspaces[@]}"

    for i in "${!apps[@]}"; do
        app="${apps[$i]}"
        space="${spaces[$i]}"

        for j in "${!window_ids[@]}"; do
            window_id="${window_ids[$j]}"
            workspace="${window_workspaces[$j]}"

            this_app=$(aerospace list-windows --json --all | jq -c --arg id $window_id '.[] | (select(.["window-id"] == ($id|tonumber))) | .["app-name"]')
            echo "Checking app: $this_app in workspace $workspace"
            
            if [[ "$this_app" == "\"$app\"" ]]; then
                if [[ "$workspace" -ne "$space" ]]; then
                    echo "Moving $app from workspace $workspace to space $space"
                    aerospace move-node-to-monitor --window-id "$window_id" 1
                    aerospace move-node-to-workspace --window-id "$window_id" "$space"
                else
                    echo "$app is already in the correct workspace ($space)"
                fi
            fi
        done
    done

   # Move Zen to monitor 2 
    arc_window_id=$(aerospace list-windows --json --all | jq -r '.[] | select(.["app-name"] == "Zen") | .["window-id"]')
    if [[ -n "$arc_window_id" ]]; then
        aerospace move-node-to-monitor --window-id "$arc_window_id" 2
        echo "Moved Zen to monitor 2"
    else
        echo "Zen window not found"
    fi

   # Move Chrome to monitor 2 
    arc_window_id=$(aerospace list-windows --json --all | jq -r '.[] | select(.["app-name"] == "Google Chrome") | .["window-id"]')
    if [[ -n "$arc_window_id" ]]; then
        aerospace move-node-to-monitor --window-id "$arc_window_id" 2
        echo "Moved Chrome to monitor 2"
    else
        echo "Chrome window not found"
    fi

   # Move Cypress to monitor 2 
    arc_window_id=$(aerospace list-windows --json --all | jq -r '.[] | select(.["app-name"] == "Cypress") | .["window-id"]')
    if [[ -n "$arc_window_id" ]]; then
        aerospace move-node-to-monitor --window-id "$arc_window_id" 2
        echo "Moved Cypress to monitor 2"
    else
        echo "Cypress window not found"
    fi
fi
