#!/usr/bin/env bash
# Redraws every workspace pill in one pass: shown if it has windows or is focused, labelled
# with its apps' glyphs, the focused one filled blue. Runs on AeroSpace's workspace-change
# trigger and on app/window changes (moving a window changes the glyphs).
export PATH="/opt/homebrew/bin:$PATH"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

focused="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null)}"
windows="$(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null)"

args=()
for ws in 1 2 3 4 5 6 7 8 9 10; do
    glyphs=""
    seen="|"
    while IFS='|' read -r w app; do
        [ "$w" = "$ws" ] || continue
        case "$seen" in *"|$app|"*) continue ;; esac   # one glyph per app
        seen="$seen$app|"
        glyphs="$glyphs$(app_icon "$app") "
    done <<< "$windows"
    glyphs="${glyphs% }"

    if [ "$ws" = "$focused" ]; then
        args+=(--set "ws.$ws" drawing=on
               background.color="$BLUE" background.border_color="$LAVENDER"
               icon.color="$CRUST" label.color="$CRUST" label="${glyphs:- }")
    elif [ -n "$glyphs" ]; then
        args+=(--set "ws.$ws" drawing=on
               background.color="$PILL" background.border_color="$PILL_BORDER"
               icon.color="$TEXT" label.color="$SUBTEXT0" label="$glyphs")
    else
        args+=(--set "ws.$ws" drawing=off)
    fi
done

sketchybar --animate tanh 12 "${args[@]}"
