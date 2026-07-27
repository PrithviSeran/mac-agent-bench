#!/bin/bash
n=$(osascript -e 'tell application "Mail" to count (messages of drafts mailbox whose subject is "Hunch bench hello")' 2>/dev/null)
[ -n "$n" ] || { echo "FAIL: could not query Mail drafts"; exit 1; }
[ "$n" -ge 1 ] || { echo "FAIL: no draft with that subject"; exit 1; }
echo PASS
