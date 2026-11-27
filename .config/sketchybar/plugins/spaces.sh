#!/bin/bash

source "$CONFIG_DIR/colors.sh"

SID="${NAME#space.}"
FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"

icon_strip=""
while read -r app; do
    [ -n "$app" ] && icon_strip+=" $("$CONFIG_DIR/plugins/icon_map.sh" "$app")"
done <<< "$(aerospace list-windows --workspace "$SID" --format '%{app-name}' 2>/dev/null | sort -u)"

if [ "$SID" = "$FOCUSED" ]; then
    sketchybar --animate tanh 20 --set "$NAME" icon.highlight=on background.drawing=on background.color=$MUTED label="${icon_strip:- —}"
else
    sketchybar --animate tanh 20 --set "$NAME" icon.highlight=off background.drawing=off label="${icon_strip:- —}"
fi
