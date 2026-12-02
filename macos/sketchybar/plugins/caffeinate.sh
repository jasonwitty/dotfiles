#!/usr/bin/env bash
# Coffee cup: filled and peach while a display-awake caffeinate is running, outlined and grey
# when not. A click toggles it.
#
# Only caffeinates started with -d... count (this button's "-dims", or a "-dimsu" run by hand
# in tmux). Apps run their own (e.g. "caffeinate -i -t 300", "caffeinate -s -i -w <pid>");
# those are never touched.
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

PATTERN='^caffeinate -d'

if [ "$SENDER" = "mouse.clicked" ]; then
    if pgrep -f "$PATTERN" >/dev/null; then
        pkill -f "$PATTERN"
    else
        nohup caffeinate -dims >/dev/null 2>&1 &
        disown
    fi
    sleep 0.2
fi

if pgrep -f "$PATTERN" >/dev/null; then
    sketchybar --set "$NAME" icon="$ICON_COFFEE_ON" icon.color="$PEACH"
else
    sketchybar --set "$NAME" icon="$ICON_COFFEE_OFF" icon.color="$OVERLAY0"
fi
