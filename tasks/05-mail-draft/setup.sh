#!/bin/bash
osascript -e 'tell application "Mail" to quit' >/dev/null 2>&1 &
sleep 2; pkill -x Mail >/dev/null 2>&1; sleep 1
sleep 1; open -g -a Mail >/dev/null 2>&1; sleep 3  # pre-warm in background (real usage; avoids cold-launch focus flash)
osascript -e 'tell application "Mail" to delete (every message of drafts mailbox whose subject is "Hunch bench hello")' >/dev/null 2>&1 || true
