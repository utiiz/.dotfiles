sketchybar --add item aerospace_cleanup right \
           --set aerospace_cleanup icon="" \
           icon.font="JetBrainsMono Nerd Font:Bold:15.0" \
           icon.color=$BLUE                   \
           click_script="$PLUGIN_DIR/aerospace_cleanup.sh" \
           padding_right=0 \
           update_freq=60 \
           script="$PLUGIN_DIR/aerospace_cleanup.sh"
