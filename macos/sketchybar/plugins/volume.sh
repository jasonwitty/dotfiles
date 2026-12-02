#!/usr/bin/env bash
# $INFO is the new volume on volume_change; read it ourselves on the first run.
source "$CONFIG_DIR/icons.sh"
vol="${INFO:-}"
if [ "$SENDER" != "volume_change" ] || [ -z "$vol" ]; then
    vol=$(osascript -e 'output volume of (get volume settings)' 2>/dev/null)
fi
case "$vol" in
    ''|missing*) sketchybar --set "$NAME" icon="$ICON_VOL_HIGH" label="--"; exit 0 ;;
esac
if   [ "$vol" -ge 60 ]; then icon="$ICON_VOL_HIGH"
elif [ "$vol" -ge 25 ]; then icon="$ICON_VOL_MID"
elif [ "$vol" -gt 0 ];  then icon="$ICON_VOL_LOW"
else icon="$ICON_VOL_MUTE"; fi
sketchybar --set "$NAME" icon="$icon" label="${vol}%"
