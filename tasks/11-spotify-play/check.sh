#!/bin/bash
# PASS iff Spotify is playing a track whose name contains "Bohemian Rhapsody"
# (case-insensitive, absorbs remaster suffixes) by an artist containing "Queen".
sp() { osascript -e "tell application \"Spotify\" to get $1" 2>&1; }
if [ "$(osascript -e 'tell application "Spotify" to running' 2>&1)" != "true" ]; then
  echo "FAIL: Spotify not running"; exit 1
fi
STATE=$(sp "player state as string" | tr '[:upper:]' '[:lower:]')
NAME=$(sp "name of current track" | tr '[:upper:]' '[:lower:]')
ARTIST=$(sp "artist of current track" | tr '[:upper:]' '[:lower:]')
case "$STATE$NAME$ARTIST" in
  *error*|*"execution error"*) echo "FAIL: Spotify not scriptable/signed out (state='$STATE')"; exit 1;;
esac
if [ "$STATE" = "playing" ] && \
   printf '%s' "$NAME" | grep -q "bohemian rhapsody" && \
   printf '%s' "$ARTIST" | grep -q "queen"; then
  echo "PASS"; exit 0
fi
echo "FAIL: state='$STATE' name='$NAME' artist='$ARTIST' (want playing / Bohemian Rhapsody / Queen)"
exit 1
