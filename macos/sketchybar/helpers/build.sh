#!/usr/bin/env bash
# Builds the SketchyBar helpers into helpers/bin (not committed). Needs the Xcode command line
# tools (swiftc). Re-run after editing a .swift file.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p bin
swiftc -O calendar_events.swift -o bin/calendar_events \
    -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker Info.plist
codesign --force --sign - --identifier com.dotfiles.sketchybar.calendar-events bin/calendar_events
echo "built bin/calendar_events"
