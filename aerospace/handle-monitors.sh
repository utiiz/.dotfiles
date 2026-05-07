#!/usr/bin/env bash

MONITORS=$(aerospace list-monitors --json | jq '. | length')

if [ "$MONITORS" -gt 1 ]; then
  # move Browser workspace to secondary
  aerospace move-workspace-to-monitor --workspace Browser 2
else
  # ensure Browser is on the only monitor
  aerospace move-workspace-to-monitor --workspace Browser 1
fi

