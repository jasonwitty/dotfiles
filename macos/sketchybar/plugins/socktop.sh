#!/usr/bin/env bash
# CPU / memory click: toggle socktop in a small floating Ghostty window (AeroSpace floats it
# by its title, see aerospace.toml). Reuses a running socktop agent on AGENT_PORT, otherwise
# `--demo` starts one for the window (and stops it when the window closes).
SOCKTOP="$HOME/.cargo/bin/socktop"
AGENT_PORT=3231
TITLE=socktop
# Debug: logs each step to LOG when SOCKTOP_DEBUG is set, e.g. in sketchybarrc:
#   click_script="SOCKTOP_DEBUG=1 $PLUGINS/socktop.sh"
LOG=/dev/null
dbg() { :; }
if [ -n "${SOCKTOP_DEBUG:-}" ]; then
    LOG="$HOME/Library/Logs/sb-socktop.log"
    dbg() { echo "$(perl -MTime::HiRes=time -MPOSIX=strftime -e 'my $t = time; printf "%s.%03d", strftime("%T", localtime $t), ($t - int $t) * 1000') [$$] $*" >> "$LOG"; }
    dbg "start SENDER=${SENDER:-} NAME=${NAME:-} popups: vol=$(sketchybar --query volume | jq -r .popup.drawing) bat=$(sketchybar --query battery | jq -r .popup.drawing) clk=$(sketchybar --query clock | jq -r .popup.drawing)"
fi

# Already open: close it. Each socktop window is its own Ghostty process (open -na) started
# with --title=socktop, so stop that process (aerospace close does not close Ghostty windows).
if pkill -f "Ghostty.app/Contents/MacOS/ghostty --title=$TITLE( |\$)"; then
    dbg "closed existing"
    exit 0
fi

if nc -z 127.0.0.1 "$AGENT_PORT" 2>/dev/null; then
    cmd=("$SOCKTOP" "ws://127.0.0.1:$AGENT_PORT/ws")
else
    cmd=("$SOCKTOP" --demo)
fi
# Centred on the screen in use. 120x36 cells comes out at 988x636 pt at the usual font.
COLS=120; ROWS=36; W=988; H=636
read -r sw sh < <(osascript -l JavaScript -e 'ObjC.import("AppKit"); var f = $.NSScreen.mainScreen.frame; f.size.width + " " + f.size.height')
open -na Ghostty.app --args --title="$TITLE" --window-width=$COLS --window-height=$ROWS \
    --window-position-x=$(( (${sw:-2560} - W) / 2 )) --window-position-y=$(( (${sh:-1440} - H) / 2 )) \
    --background-opacity=1 --window-save-state=never --confirm-close-surface=false \
    -e "${cmd[@]}"

# AeroSpace sometimes sees the window before Ghostty has set its title, so the float rule
# misses it: it gets tiled (huge), or tiled then floated (stuck at the tile's top-left). Wait
# for the window, then float it and put it in place ourselves.
x=$(( (${sw:-2560} - W) / 2 )); y=$(( (${sh:-1440} - H) / 2 ))
for _ in $(seq 1 40); do
    id=$(aerospace list-windows --all --format '%{window-id}|%{app-bundle-id}|%{window-title}' 2>/dev/null |
         awk -F'|' -v t="$TITLE" '$2 == "com.mitchellh.ghostty" && $3 == t { print $1; exit }')
    [ -n "$id" ] && break
    sleep 0.1
done
[ -n "${SOCKTOP_DEBUG:-}" ] && dbg "screen=${sw}x${sh} id=${id:-none} layout=$(aerospace list-windows --all --format '%{window-id}|%{window-layout}' | awk -F'|' -v i="$id" '$1 == i { print $2 }')"
[ -n "$id" ] || exit 0
aerospace layout floating --window-id "$id" 2>/dev/null
pid=$(pgrep -n -f "Ghostty.app/Contents/MacOS/ghostty --title=$TITLE( |\$)")
osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to set {position, size} of window 1 to {{$x, $y}, {$W, $H}}" >>"$LOG" 2>&1; dbg "positioned rc=$? pid=$pid at $x,$y"
