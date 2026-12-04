#!/usr/bin/env bash
case "$SENDER" in mouse.*) exec "$CONFIG_DIR/plugins/clock_click.sh" ;; esac
sketchybar --set "$NAME" label="$(date '+%a %b %-d  %I:%M %p')"
