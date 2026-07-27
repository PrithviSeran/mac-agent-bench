#!/bin/bash
# Background pre-warm Spotify (no focus steal), then leave it paused so a PASS
# requires the agent to actively start the target track.
open -g -a Spotify >/dev/null 2>&1
sleep 3
osascript -e 'tell application "Spotify" to pause' >/dev/null 2>&1
exit 0
