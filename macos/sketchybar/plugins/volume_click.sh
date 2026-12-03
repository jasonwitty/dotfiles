#!/usr/bin/env bash
# Audio controls. Called as the click_script / script of the volume items:
#   volume         left click: popup (volume slider, mute, outputs); right click: mute;
#                  scroll: volume ±5
#   volume.slider  release: set the volume
#   volume.mute    click: mute / unmute
#   volume.device.* click: switch output
# Volume changes play the macOS volume "ding", as the volume keys do.
source "$CONFIG_DIR/colors.sh"
DING=/System/Library/LoginPlugins/BezelServices.loginPlugin/Contents/Resources/volume.aiff
SAS=$(command -v SwitchAudioSource || echo /opt/homebrew/bin/SwitchAudioSource)

ding()    { [ -f "$DING" ] && afplay "$DING" & }
refresh() { sketchybar --trigger volume_change; }
set_vol() { osascript -e "set volume output volume $1 without output muted"; ding; refresh; }

devices() { # rebuild the output list, current one highlighted
    sketchybar --remove '/volume\.device\..*/' >/dev/null 2>&1
    if [ ! -x "$SAS" ]; then
        sketchybar --add item volume.device.0 popup.volume \
                   --set volume.device.0 background.drawing=off icon="󰋼" label="brewi switchaudio-osx for outputs" \
                         icon.color="$OVERLAY0" label.color="$OVERLAY0"
        return
    fi
    local current i=0
    current=$("$SAS" -c -t output)
    while IFS= read -r dev; do
        [ -n "$dev" ] || continue
        local on=""; [ "$dev" = "$current" ] && on=1
        sketchybar --add item "volume.device.$i" popup.volume \
                   --set "volume.device.$i" background.drawing=off \
                         icon="$([ -n "$on" ] && echo 󰄬 || echo 󰓃)" \
                         icon.color="$([ -n "$on" ] && echo "$GREEN" || echo "$OVERLAY0")" \
                         label="$dev" label.color="$([ -n "$on" ] && echo "$TEXT" || echo "$SUBTEXT0")" \
                         click_script="$SAS -t output -s \"$dev\" >/dev/null; NAME=volume SENDER=refresh_devices $CONFIG_DIR/plugins/volume_click.sh"
        i=$((i + 1))
    done < <("$SAS" -a -t output)
}

case "$NAME" in
    volume)
        case "$SENDER" in
            mouse.scrolled)
                cur=$(osascript -e 'output volume of (get volume settings)')
                step=$([ "${SCROLL_DELTA:-0}" -gt 0 ] && echo 5 || echo -5)
                new=$((cur + step)); [ $new -lt 0 ] && new=0; [ $new -gt 100 ] && new=100
                set_vol "$new" ;;
            refresh_devices) devices; ding ;;
            mouse.exited.global) sketchybar --set volume popup.drawing=off ;;
            *)
                if [ "${BUTTON:-left}" = "right" ]; then
                    osascript -e 'set volume output muted (not output muted of (get volume settings))'
                    refresh
                elif [ "$(sketchybar --query volume | jq -r .popup.drawing)" = "on" ]; then
                    sketchybar --set volume popup.drawing=off   # close at once, no rebuild
                else
                    devices; refresh                            # rebuild while hidden, then show
                    sketchybar --set volume popup.drawing=on
                fi ;;
        esac ;;
    volume.slider) set_vol "${PERCENTAGE:-50}" ;;
    volume.mute)
        osascript -e 'set volume output muted (not output muted of (get volume settings))'
        refresh ;;
esac
