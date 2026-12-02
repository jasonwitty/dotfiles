#!/usr/bin/env bash
# Hack Nerd Font glyphs (generated from codepoints; edit the hex, not the glyph).
export ICON_APPLE=""
export ICON_CPU="󰓅"
export ICON_MEM="󰍛"
export ICON_WIFI="󰖩"
export ICON_WIFI_OFF="󰖪"
export ICON_ETHERNET="󰈀"
export ICON_VOL_HIGH="󰕾"
export ICON_VOL_MID="󰖀"
export ICON_VOL_LOW="󰕿"
export ICON_VOL_MUTE="󰝟"
export ICON_CLOCK=""
export ICON_CAL=""
export ICON_COFFEE_ON=""
export ICON_COFFEE_OFF=""
export ICON_BATTERY_CHARGING="󰂄"
export ICON_BATTERY_100="󰁹"
export ICON_BATTERY_75="󰂀"
export ICON_BATTERY_50="󰁾"
export ICON_BATTERY_25="󰁻"
export ICON_BATTERY_10="󰁺"

# App name -> glyph, for the workspace pills. Unknown apps get a generic window.
app_icon() {
    case "$1" in
        Ghostty|Terminal|iTerm2|Alacritty|WezTerm) echo "" ;;
        "Google Chrome"|Chromium|Arc|Brave*|"Microsoft Edge") echo "" ;;
        Safari) echo "󰀹" ;;
        Firefox*) echo "" ;;
        Slack) echo "󰒱" ;;
        "Microsoft Teams"*|Teams) echo "󰊻" ;;
        "Microsoft Outlook"|Mail) echo "󰇮" ;;
        zoom.us) echo "󰕧" ;;
        Code|"Visual Studio Code"|Cursor) echo "󰨞" ;;
        Neovide) echo "" ;;
        Finder) echo "󰀶" ;;
        Spotify|Music) echo "" ;;
        Docker*) echo "" ;;
        Claude) echo "󰚩" ;;
        Notes|Obsidian) echo "" ;;
        "System Settings") echo "" ;;
        Messages) echo "" ;;
        Calendar) echo "" ;;
        Preview) echo "" ;;
        *) echo "" ;;
    esac
}
