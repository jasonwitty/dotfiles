#!/usr/bin/env bash
# Total CPU across all cores, 0-100. Green, then yellow over 50, red over 80.
source "$CONFIG_DIR/colors.sh"
cores=$(sysctl -n hw.ncpu)
pct=$(ps -A -o %cpu= | awk -v n="$cores" '{s += $1} END {v = s / n; if (v > 100) v = 100; printf "%d", v}')
color="$GREEN"
[ "$pct" -gt 50 ] && color="$YELLOW"
[ "$pct" -gt 80 ] && color="$RED"
sketchybar --set "$NAME" label="${pct}%" icon.color="$color"
