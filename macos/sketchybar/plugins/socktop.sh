#!/usr/bin/env bash
# CPU / memory click: toggle socktop in a small floating Ghostty window (AeroSpace floats it
# by its title, see aerospace.toml). Reuses a running socktop agent on AGENT_PORT, otherwise
# `--demo` starts one for the window (and stops it when the window closes).
SOCKTOP="$HOME/.cargo/bin/socktop"
AGENT_PORT=3231
TITLE=socktop

# Already open: close it. Each socktop window is its own Ghostty process (open -na) started
# with --title=socktop, so stop that process (aerospace close does not close Ghostty windows).
if pkill -f "Ghostty.app/Contents/MacOS/ghostty --title=$TITLE( |\$)"; then
    exit 0
fi

if nc -z 127.0.0.1 "$AGENT_PORT" 2>/dev/null; then
    cmd=("$SOCKTOP" "ws://127.0.0.1:$AGENT_PORT/ws")
else
    cmd=("$SOCKTOP" --demo)
fi
# Centred on the screen in use. 120x36 cells comes out about 980x620 pt at the usual font.
COLS=120; ROWS=36; W=980; H=620
read -r sw sh < <(osascript -l JavaScript -e 'ObjC.import("AppKit"); var f = $.NSScreen.mainScreen.frame; f.size.width + " " + f.size.height')
open -na Ghostty.app --args --title="$TITLE" --window-width=$COLS --window-height=$ROWS \
    --window-position-x=$(( (${sw:-2560} - W) / 2 )) --window-position-y=$(( (${sh:-1440} - H) / 2 )) \
    --background-opacity=1 --window-save-state=never --confirm-close-surface=false \
    -e "${cmd[@]}"
