# #!/bin/bash
#
# update() {
#   source "$CONFIG_DIR/colors.sh"
#   COLOR=$BACKGROUND_2
#   if [ "$SELECTED" = "true" ]; then
#     COLOR=$GREY
#   fi
#   sketchybar --set $NAME icon.highlight=$SELECTED \
#                          label.highlight=$SELECTED \
#                          background.border_color=$COLOR
# }
#
# set_space_label() {
#   sketchybar --set $NAME icon="$@"
# }
#
# mouse_clicked() {
#   if [ "$BUTTON" = "right" ]; then
#     # yabai -m space --destroy $SID
#     aerosapce destroy-space $SID
#   else
#     if [ "$MODIFIER" = "shift" ]; then
#       SPACE_LABEL="$(osascript -e "return (text returned of (display dialog \"Give a name to space $NAME:\" default answer \"\" with icon note buttons {\"Cancel\", \"Continue\"} default button \"Continue\"))")"
#       if [ $? -eq 0 ]; then
#         if [ "$SPACE_LABEL" = "" ]; then
#           set_space_label "${NAME:6}"
#         else
#           set_space_label "${NAME:6} ($SPACE_LABEL)"
#         fi
#       fi
#     else
#       aerosapce focus-space $SID 2>/dev/null
#     fi
#   fi
# }
#
# case "$SENDER" in
#   "mouse.clicked") mouse_clicked
#   ;;
#   *) update
#   ;;
# esac
#
#!/bin/sh
source "$CONFIG_DIR/colors.sh"

COLORS=("$YELLOW" "$ORANGE" "$RED" "$GREEN" "$BLUE" "$MAGENTA")

if [[ -z "$FOCUSED" ]]
then
    FOCUSED=$(aerospace list-workspaces --focused)
fi

default=(
    icon.background.height=10
    icon.background.corner_radius=10
    icon.padding_right=5
    icon.padding_left=5
    icon.background.color="$GREY"
)

focused=(
    icon.background.drawing=true
    icon.background.height=10
    icon.background.corner_radius=10
    icon.padding_right=15
    icon.padding_left=15
    icon.background.color="${COLORS[$FOCUSED - 1]}" # Use the focused workspace index to select a color
)

if [[ "aerospace.$FOCUSED" == "$NAME" ]]
then
    sketchybar --animate linear 5 \
               --set "$NAME" "${focused[@]}"
else
    sketchybar --animate linear 5 \
               --set "$NAME" "${default[@]}"
fi
