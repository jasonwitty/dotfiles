#!/usr/bin/env bash
# Memory in use as macOS reports it (100 - system-wide free percentage).
source "$CONFIG_DIR/colors.sh"
free=$(memory_pressure 2>/dev/null | awk -F': ' '/free percentage/ {gsub("%", "", $2); print $2}')
used=$(( 100 - ${free:-100} ))
color="$YELLOW"
[ "$used" -gt 85 ] && color="$RED"
sketchybar --set "$NAME" label="${used}%" icon.color="$color"
