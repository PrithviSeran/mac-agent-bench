#!/bin/bash
DIR="$HOME/Library/Containers/com.apple.Stickies/Data/Library/Stickies"
osascript -e 'tell application "Stickies" to quit' >/dev/null 2>&1; sleep 1
pkill -x Stickies >/dev/null 2>&1
[ -d "$DIR" ] || { echo "Stickies container missing - launch Stickies once first"; exit 1; }
grep -rl "HunchBench sticky 42" "$DIR" 2>/dev/null | while read -r f; do
  rm -rf "$(dirname "$f")"
done
exit 0
