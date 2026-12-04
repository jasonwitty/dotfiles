#!/usr/bin/env bash
# Battery popup: charge status and the energy mode (Low Power / Automatic / High Power).
#   battery        click: open / close
#   battery.mode.* click: switch mode (sudo pmset, allowed by macos/sudoers/sketchybar-powermode)
source "$CONFIG_DIR/colors.sh"
FONT="Hack Nerd Font"
WIDTH=230
PAD=16
MODES=("1|󰌪|Low Power" "0|󰾅|Automatic" "2|󱐋|High Power")   # pmset powermode value|icon|name
LOOK=(background.drawing=off padding_left=0 padding_right=0
      "label.font=$FONT:Bold:13.0" "icon.font=$FONT:Bold:15.0")

current_mode() { pmset -g | awk '$1 == "powermode" { print $2 }'; }

build() {
    sketchybar --remove '/battery\.mode\..*/' --remove '/battery\.status\..*/' \
               --remove '/battery\.div\..*/' >/dev/null 2>&1
    local info status time source_ i m val icon name args=()
    info=$(pmset -g batt)
    status=$(sed -n 's/.*; \([a-z ]*\);.*/\1/p' <<<"$info" | head -1)              # charged / charging / discharging
    time=$(grep -Eo '[0-9]+:[0-9]+ remaining' <<<"$info" | head -1)
    [ "$time" = "0:00 remaining" ] && time=""
    source_=$(grep -q "AC Power" <<<"$info" && echo "on power adapter" || echo "on battery")

    args+=(--add item battery.status.0 popup.battery
           --set battery.status.0 "${LOOK[@]}" icon.drawing=off
                 "label=$(grep -Eo '[0-9]+%' <<<"$info" | head -1) · ${status:-unknown}${time:+ · $time}"
                 "label.color=$TEXT" "label.padding_left=$PAD" "label.width=$WIDTH"
           --add item battery.status.1 popup.battery
           --set battery.status.1 "${LOOK[@]}" icon.drawing=off
                 "label=$source_" "label.color=$OVERLAY0" "label.font=$FONT:Bold:11.0"
                 "label.padding_left=$PAD" "label.width=$WIDTH" y_offset=4
           --add item battery.div.0 popup.battery
           --set battery.div.0 icon.drawing=off label.drawing=off
                 "width=$((WIDTH - 2 * PAD))" "padding_left=$PAD" "padding_right=$PAD"
                 background.drawing=on background.height=1 background.corner_radius=0
                 background.border_width=0 "background.color=$SURFACE1")
    i=0
    for m in "${MODES[@]}"; do
        IFS='|' read -r val icon name <<<"$m"
        args+=(--add item "battery.mode.$i" popup.battery
               --set "battery.mode.$i" "${LOOK[@]}"
                     "icon=$icon"
                     "icon.padding_left=$PAD" icon.padding_right=6 icon.width=28
                     "label.width=$((WIDTH - PAD - 34))"
                     "click_script=NAME=battery SENDER=set_mode POWERMODE=$val $CONFIG_DIR/plugins/battery_click.sh")
        i=$((i + 1))
    done
    sketchybar "${args[@]}"
    marks
}

marks() { # tick the current mode, in place (no rebuild, so no flicker)
    local cur i=0 m val icon name args=()
    cur=$(current_mode)
    for m in "${MODES[@]}"; do
        IFS='|' read -r val icon name <<<"$m"
        if [ "$val" = "$cur" ]; then
            args+=(--set "battery.mode.$i" "icon.color=$PEACH" "label=$name  󰄬" "label.color=$TEXT")
        else
            args+=(--set "battery.mode.$i" "icon.color=$OVERLAY0" "label=$name" "label.color=$SUBTEXT0")
        fi
        i=$((i + 1))
    done
    sketchybar "${args[@]}"
}

case "$SENDER" in
    set_mode)
        if sudo -n /usr/bin/pmset -a powermode "${POWERMODE:-0}" 2>/dev/null; then
            marks                                   # move the tick
            SENDER=refresh "$CONFIG_DIR/plugins/battery.sh"   # and the bar icon
        else
            sketchybar --set battery.status.1 label="needs: macos/sudoers/sketchybar-powermode" \
                       label.color="$RED"
        fi ;;
    mouse.exited.global)
        sketchybar --set battery popup.drawing=off ;;
    *)
        if [ "$(sketchybar --query battery | jq -r .popup.drawing)" = "on" ]; then
            sketchybar --set battery popup.drawing=off
        else
            build
            sketchybar --set battery popup.drawing=on
        fi ;;
esac
