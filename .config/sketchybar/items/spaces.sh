#!/bin/bash

# AeroSpace workspaces (see ~/.config/aerospace/aerospace.toml exec-on-workspace-change)
sketchybar --add event aerospace_workspace_change

SPACE=(
    icon.padding_left=12
    icon.padding_right=2
    icon.font="$FONT:Bold:12.0"
    icon.color=$SUBTLE
    icon.highlight_color=$LOVE
    label.font="sketchybar-app-font:Regular:12.0"
    label.padding_left=2
    label.padding_right=12
    label.color=$FOAM
    label.drawing=on
    background.height=26
    background.color=$OVERLAY
    background.corner_radius=10
    background.drawing=off
    script="$PLUGIN_DIR/spaces.sh"
)

for sid in $(aerospace list-workspaces --all); do
    sketchybar --add item space.$sid left \
               --set space.$sid "${SPACE[@]}" icon="$sid" click_script="aerospace workspace $sid" \
               --subscribe space.$sid aerospace_workspace_change front_app_switched
done

sketchybar --add bracket spaces '/space\..*/' --set spaces background.color=$OVERLAY background.corner_radius=10 background.height=26

sketchybar --add item separator left --set separator icon="$SPACE_SEPARATOR" icon.font="$FONT:Bold:12.0" background.padding_left=4 background.padding_right=4 label.drawing=off icon.color=$GOLD
