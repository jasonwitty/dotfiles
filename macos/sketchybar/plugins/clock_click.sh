#!/usr/bin/env bash
# Clock popup: today's date, a month calendar (today in [brackets]), world clocks and the rest
# of today's meetings. Bash 3.2 safe (macOS).
#   clock          click: open / close (rebuilt only while hidden, so closing never flickers)
#   clock.cal.*    scroll: previous / next month (rows updated in place); click: this month
#   clock.mtg.*    click: join the meeting (Teams / Zoom / Meet link), if it has one
# Edit ZONES to change the world clocks: "Label|IANA zone". The local zone is highlighted.
export LC_ALL=en_US.UTF-8
source "$CONFIG_DIR/colors.sh"
ZONES=(
    "San Diego|America/Los_Angeles"
    "New York|America/New_York"
    "UTC|UTC"
    "Alicante|Europe/Madrid"
    "Bengaluru|Asia/Kolkata"
    "Seoul|Asia/Seoul"
)
EVENTS="$CONFIG_DIR/helpers/bin/calendar_events"
CAL_ROWS=8        # month title, weekday names, up to six weeks
MAX_MEETINGS=6
WIDTH=300         # every row is this wide, so the popup never sizes itself to stale text
PAD=16
CAL_COLS=34       # calendar width in characters (7 cells of 5, less the last trailing space)
CAL_INDENT=14     # left indent that centres the calendar in WIDTH
CHAR=9            # width of one character of the 13 pt font, rounded up
HEAD_CHAR=9       # the same, for the 15 pt header (measured: about 9 px)
FONT="Hack Nerd Font"
OFFSET_FILE="${TMPDIR:-/tmp}/sketchybar-cal-offset"
LOOK=(background.drawing=off padding_left=0 padding_right=0
      "label.font=$FONT:Bold:13.0" "icon.font=$FONT:Bold:13.0")
ARGS=()

offset() { cat "$OFFSET_FILE" 2>/dev/null || echo 0; }

calendar() { # rows for the month at offset $1: title, weekdays, weeks; today in [brackets]
    # Laid out here rather than by `cal`, with 5-character cells so it spans the popup. A day
    # is right-aligned in the first 4 characters ("   3 ", "  13 "); today becomes "  [3]" /
    # " [13]", the same width, so the columns stay aligned. Rows are left-aligned: SketchyBar
    # trims trailing spaces, so centring them would misalign the columns.
    local off="$1" adj title first days today=0
    adj=$(printf '%+d' "$off")                      # -v needs a sign, or it sets the month
    title=$(date -v1d -v"${adj}"m '+%B %Y')
    first=$(date -v1d -v"${adj}"m '+%w')
    days=$(date -v1d -v"${adj}"m -v+1m -v-1d '+%-d')
    [ "$off" -eq 0 ] && today=$(date '+%-d')
    awk -v title="$title" -v first="$first" -v days="$days" -v today="$today" -v w="$CAL_COLS" '
    BEGIN {
        gap = w - 2 - length(title); l = int(gap / 2)          # "‹" title "›" across w columns
        printf "‹%" l "s%s%" (gap - l) "s›\n", "", title, ""
        print "  Su   Mo   Tu   We   Th   Fr   Sa"
        row = ""; col = 0
        for (i = 0; i < first; i++) { row = row "     "; col++ }
        for (d = 1; d <= days; d++) {
            if (d == today) row = row (d < 10 ? "  [" d "]" : " [" d "]")
            else            row = row sprintf("%4d ", d)
            if (++col == 7) { print row; row = ""; col = 0 }
        }
        if (row != "") print row
    }'
}

month_args() { # append --set arguments for the calendar rows (stored offset) to ARGS
    local i=0 line color
    while IFS= read -r line; do
        color="$TEXT"
        [ $i -eq 0 ] && color="$LAVENDER"
        [ $i -eq 1 ] && color="$OVERLAY0"
        [ $i -gt 1 ] && [[ "$line" == *"["* ]] && color="$PEACH"
        ARGS+=(--set "clock.cal.$i" "label=$line" "label.color=$color" drawing=on)
        i=$((i + 1))
    done < <(calendar "$(offset)")
    while [ $i -lt $CAL_ROWS ]; do
        ARGS+=(--set "clock.cal.$i" drawing=off)
        i=$((i + 1))
    done
}

minutes_east() { # UTC offset of zone $1 in minutes
    local z sign=1
    z=$(TZ="$1" date '+%z')
    [ "${z:0:1}" = "-" ] && sign=-1
    echo $(( sign * (10#${z:1:2} * 60 + 10#${z:3:2}) ))
}

divider() { # a thin full-width line: id
    ARGS+=(--add item "clock.div.$1" popup.clock
           --set "clock.div.$1" icon.drawing=off label.drawing=off
                 "width=$((WIDTH - 2 * PAD))" "padding_left=$PAD" "padding_right=$PAD"
                 background.drawing=on background.height=1 background.corner_radius=0
                 background.border_width=0 "background.color=$SURFACE1")
}

section() { # a small dim heading row: id, text
    ARGS+=(--add item "clock.sec.$1" popup.clock
           --set "clock.sec.$1" "${LOOK[@]}" icon.drawing=off
                 "label=$2" "label.color=$OVERLAY0" "label.font=$FONT:Bold:10.0"
                 "label.width=$WIDTH" "label.padding_left=$PAD" label.y_offset=-2)
}

build() {
    sketchybar --remove '/clock\.cal\..*/' --remove '/clock\.tz\..*/' \
               --remove '/clock\.sec\..*/' --remove '/clock\.mtg\..*/' \
               --remove '/clock\.head\..*/' --remove '/clock\.sep\..*/' \
               --remove '/clock\.div\..*/' >/dev/null 2>&1
    local i z label tz here color diff rel mine
    ARGS=()

    # Header: today's date, centred (icon + text width estimated from the 15 pt font).
    local head; head=$(date '+%A, %B %-d')
    ARGS+=(--add item clock.head.0 popup.clock
           --set clock.head.0 "${LOOK[@]}" "icon=󰃭" "icon.color=$PEACH"
                 "icon.padding_left=$(( (WIDTH - 24 - ${#head} * HEAD_CHAR) / 2 ))" icon.padding_right=8
                 "label=$head" "label.color=$TEXT" "label.font=$FONT:Bold:15.0" label.padding_right=0)

    divider 0
    for ((i = 0; i < CAL_ROWS; i++)); do
        ARGS+=(--add item "clock.cal.$i" popup.clock
               --set "clock.cal.$i" "${LOOK[@]}" icon.drawing=off
                     "label.width=$WIDTH" label.align=left "label.padding_left=$CAL_INDENT"
                     "script=$CONFIG_DIR/plugins/clock_click.sh"
               --subscribe "clock.cal.$i" mouse.scrolled mouse.clicked)
    done

    # World clocks: city, offset from here, weekday and time (no leading spaces: SketchyBar trims
    # them, which threw off the right alignment).
    divider 1
    section tz "WORLD CLOCK"
    here=$(readlink /etc/localtime | sed 's|.*/zoneinfo/||')
    mine=$(minutes_east "$here")
    i=0
    for z in "${ZONES[@]}"; do
        label=${z%%|*}; tz=${z##*|}
        diff=$(( $(minutes_east "$tz") - mine ))
        if [ $diff -eq 0 ]; then rel=""
        elif [ $((diff % 60)) -eq 0 ]; then rel=$(printf '%+dh' $((diff / 60)))
        else rel=$(printf '%+dh%02d' $((diff / 60)) $(( (diff < 0 ? -diff : diff) % 60 ))); fi
        color="$SUBTEXT0"; [ "$tz" = "$here" ] && color="$PEACH"
        ARGS+=(--add item "clock.tz.$i" popup.clock
               --set "clock.tz.$i" "${LOOK[@]}"
                     "icon=$(printf '%-10s%6s' "$label" "$rel")" "icon.color=$color" "icon.width=$((16 * CHAR))"
                     "icon.padding_left=$PAD" icon.padding_right=0
                     "label=$(TZ=$tz date "+%a %-l:%M %p")" "label.color=$color"
                     "label.width=$((WIDTH - 2 * PAD - 16 * CHAR))" label.align=right
                     label.padding_left=0 "label.padding_right=$PAD")
        i=$((i + 1))
    done

    # The rest of today's meetings.
    if [ -x "$EVENTS" ]; then
        divider 2
        section mtg "TODAY"
        local start title url now eod n=0
        now=$(date +%s); eod=$(date -v23H -v59M -v59S +%s)
        while IFS=$'\t' read -r start _ title url _; do
            [ "$start" -gt "$eod" ] && break
            [ $n -ge $MAX_MEETINGS ] && break
            [ ${#title} -gt 22 ] && title="${title:0:21}…"
            color="$SUBTEXT0"; [ "$start" -le "$now" ] && color="$GREEN"
            ARGS+=(--add item "clock.mtg.$n" popup.clock
                   --set "clock.mtg.$n" "${LOOK[@]}"
                         "icon=$(date -r "$start" '+%l:%M')" "icon.color=$color"
                         "icon.padding_left=$PAD" icon.padding_right=10
                         "label=$title" "label.color=$TEXT"
                         "label.width=$((WIDTH - PAD - 6 * CHAR - 10))"
                         "click_script=$([ "$url" != "-" ] && echo "open '$url'; ")sketchybar --set clock popup.drawing=off")
            n=$((n + 1))
        done < <("$EVENTS" 0 2>/dev/null)
        if [ $n -eq 0 ]; then
            ARGS+=(--add item clock.mtg.0 popup.clock
                   --set clock.mtg.0 "${LOOK[@]}" icon.drawing=off "label=Nothing else today"
                         "label.color=$OVERLAY0" "label.padding_left=$PAD" "label.width=$WIDTH")
        fi
    fi


    # Balance the padding: rows are a fixed height, so nudge the header down and the last
    # section up rather than adding (row-sized) spacer rows.
    ARGS+=(--set clock.head.0 y_offset=-6)
    if [ -x "$EVENTS" ]; then
        ARGS+=(--set clock.div.2 y_offset=3 --set clock.sec.mtg y_offset=4 --set clock.mtg.0 y_offset=6)
        for ((i = 1; i < n; i++)); do ARGS+=(--set "clock.mtg.$i" y_offset=6); done
    fi

    month_args                          # fill the calendar before the popup is shown
    sketchybar "${ARGS[@]}"
}

case "$NAME" in
    clock)
        if [ "$SENDER" = "mouse.exited.global" ] \
           || [ "$(sketchybar --query clock | jq -r .popup.drawing)" = "on" ]; then
            sketchybar --set clock popup.drawing=off
        else
            echo 0 > "$OFFSET_FILE"; build
            sketchybar --set clock popup.drawing=on
        fi ;;
    clock.cal.*)
        off=$(offset)
        case "$SENDER" in
            mouse.scrolled) if [ "${SCROLL_DELTA:-0}" -gt 0 ]; then off=$((off - 1)); else off=$((off + 1)); fi ;;
            mouse.clicked)  off=0 ;;
        esac
        echo "$off" > "$OFFSET_FILE"
        ARGS=(); month_args
        sketchybar "${ARGS[@]}" ;;
esac
