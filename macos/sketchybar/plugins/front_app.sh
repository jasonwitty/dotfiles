#!/usr/bin/env bash
# Focused app: its glyph and name. $INFO is the app name on front_app_switched.
source "$CONFIG_DIR/icons.sh"
[ "$SENDER" = "front_app_switched" ] || exit 0
sketchybar --set "$NAME" icon="$(app_icon "$INFO")" label="$INFO"
