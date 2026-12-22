#!/bin/bash

# Move screenshots from the desktop (English and French macOS names)
mkdir -p "$HOME/Pictures/Screenshots"
find "$HOME/Desktop" -maxdepth 1 -type f \( -name 'Screenshot*' -o -name 'Capture d*' \) \
  -exec mv -n {} "$HOME/Pictures/Screenshots/" \;
