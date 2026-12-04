#!/usr/bin/env bash
# Hidden on machines without a battery. Click: popup with the energy mode (battery_click.sh).
# The label shows the mode when it is not Automatic: 󰌪 Low Power, 󱐋 High Power.
case "$SENDER" in mouse.*) exec "$CONFIG_DIR/plugins/battery_click.sh" ;; esac
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"
info=$(pmset -g batt)
pct=$(echo "$info" | grep -Eo '[0-9]+%' | head -1 | tr -d '%')
if [ -z "$pct" ]; then
    sketchybar --set "$NAME" drawing=off
    exit 0
fi
if echo "$info" | grep -q "AC Power"; then
    icon="$ICON_BATTERY_CHARGING"; color="$GREEN"
elif [ "$pct" -ge 90 ]; then icon="$ICON_BATTERY_100"; color="$GREEN"
elif [ "$pct" -ge 60 ]; then icon="$ICON_BATTERY_75";  color="$GREEN"
elif [ "$pct" -ge 35 ]; then icon="$ICON_BATTERY_50";  color="$YELLOW"
elif [ "$pct" -ge 15 ]; then icon="$ICON_BATTERY_25";  color="$PEACH"
else icon="$ICON_BATTERY_10"; color="$RED"; fi
case "$(pmset -g | awk '$1 == "powermode" { print $2 }')" in
    1) mode=" 󰌪" ;;
    2) mode=" 󱐋" ;;
    *) mode="" ;;
esac
sketchybar --set battery drawing=on icon="$icon" icon.color="$color" label="${pct}%$mode"
