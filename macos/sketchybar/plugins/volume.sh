#!/usr/bin/env bash
# Bar item: icon and level, muted shown as the mute icon. Ignores $INFO from volume_change:
# it reads 0 on some outputs, and mute changes do not send it. osascript is right on all.
case "$SENDER" in mouse.*) exec "$CONFIG_DIR/plugins/volume_click.sh" ;; esac
source "$CONFIG_DIR/icons.sh"
settings=$(osascript -e 'get volume settings' 2>/dev/null)   # "output volume:50, ..., output muted:false"
vol=$(sed -n 's/.*output volume:\([0-9]*\).*/\1/p' <<<"$settings")
muted=$(sed -n 's/.*output muted:\([a-z]*\).*/\1/p' <<<"$settings")
if [ -z "$vol" ]; then sketchybar --set "$NAME" icon="$ICON_VOL_HIGH" label="--"; exit 0; fi

if   [ "$muted" = "true" ] || [ "$vol" -eq 0 ]; then icon="$ICON_VOL_MUTE"
elif [ "$vol" -ge 60 ]; then icon="$ICON_VOL_HIGH"
elif [ "$vol" -ge 25 ]; then icon="$ICON_VOL_MID"
else icon="$ICON_VOL_LOW"; fi

label="${vol}%"; [ "$muted" = "true" ] && label="muted"
sketchybar --set "$NAME" icon="$icon" label="$label" \
           --set volume.slider slider.percentage="$vol" \
           --set volume.mute label="$([ "$muted" = "true" ] && echo Unmute || echo Mute)"
