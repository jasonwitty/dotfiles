#!/usr/bin/env bash
# Icon only, as on Waybar: Ethernet when the default route is wired (the dock), Wi-Fi
# when it's the Wi-Fi interface, crossed out when there's no default route.
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"
iface=$(route -n get default 2>/dev/null | awk '/interface:/ {print $2}')
wifi=$(networksetup -listallhardwareports 2>/dev/null | awk '/Wi-Fi/ {getline; print $2}')
if [ -z "$iface" ]; then
    sketchybar --set "$NAME" icon="$ICON_WIFI_OFF" icon.color="$RED"
elif [ "$iface" = "$wifi" ]; then
    sketchybar --set "$NAME" icon="$ICON_WIFI" icon.color="$TEAL"
else
    sketchybar --set "$NAME" icon="$ICON_ETHERNET" icon.color="$TEAL"
fi
