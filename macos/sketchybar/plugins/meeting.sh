#!/usr/bin/env bash
# Bar item: the current or next meeting from the macOS calendar (the Outlook account in
# Internet Accounts), via helpers/bin/calendar_events. Hidden when nothing starts within
# LOOKAHEAD_MIN. Click joins the Teams / Zoom / Meet link when the meeting has one.
export LC_ALL=en_US.UTF-8   # so ${title:0:n} counts characters, not bytes
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"
EVENTS="$CONFIG_DIR/helpers/bin/calendar_events"
LOOKAHEAD_MIN=${LOOKAHEAD_MIN:-180}   # minutes ahead to show a meeting
MAX_TITLE=28

if [ "$SENDER" = "mouse.clicked" ]; then
    url=$(cat "${TMPDIR:-/tmp}/sketchybar-meeting-url" 2>/dev/null)
    [ -n "$url" ] && [ "$url" != "-" ] && open "$url"
    exit 0
fi

[ -x "$EVENTS" ] || { sketchybar --set "$NAME" drawing=off; exit 0; }
now=$(date +%s)
line=$("$EVENTS" $((LOOKAHEAD_MIN / 60 + 1)) 2>/dev/null | awk -F'\t' -v now="$now" -v la="$LOOKAHEAD_MIN" \
    '$1 - now <= la * 60 { print; exit }')
if [ -z "$line" ]; then
    sketchybar --set "$NAME" drawing=off
    exit 0
fi

IFS=$'\t' read -r start end title url _ <<<"$line"
printf '%s' "$url" > "${TMPDIR:-/tmp}/sketchybar-meeting-url"
[ ${#title} -gt $MAX_TITLE ] && title="${title:0:$((MAX_TITLE - 1))}…"
mins=$(( (start - now + 59) / 60 ))
if [ "$start" -le "$now" ]; then
    text="$title · until $(date -r "$end" '+%-I:%M')"; color="$GREEN"
elif [ $mins -le 5 ]; then
    text="$title in ${mins}m"; color="$RED"
elif [ $mins -lt 60 ]; then
    text="$title in ${mins}m"; color="$PEACH"
else
    text="$title at $(date -r "$start" '+%-I:%M %p')"; color="$LAVENDER"
fi
sketchybar --set "$NAME" drawing=on icon="$ICON_CAL" icon.color="$color" label="$text"
