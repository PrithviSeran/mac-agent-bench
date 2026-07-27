#!/bin/bash
DIR="$HOME/Library/Containers/com.apple.Stickies/Data/Library/Stickies"
# quit to flush the note store to disk before grepping
osascript -e 'tell application "Stickies" to quit' >/dev/null 2>&1; sleep 2
pkill -x Stickies >/dev/null 2>&1
if grep -rq "HunchBench sticky 42" "$DIR" 2>/dev/null; then echo PASS; exit 0; fi
echo "FAIL: no sticky note containing 'HunchBench sticky 42'"
exit 1
