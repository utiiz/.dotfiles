sketchybar --add item screenshot right \
           --set screenshot icon="󱨈" \
           icon.font="JetBrainsMono Nerd Font:Bold:15.0" \
           icon.color=$GREEN                   \
           click_script="$PLUGIN_DIR/screenshot.sh" \
           padding_right=0 \
           update_freq=60 \
           script="$PLUGIN_DIR/screenshot.sh"
