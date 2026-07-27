#!/bin/bash
osascript -e 'tell application "Notes" to quit' >/dev/null 2>&1 &
sleep 2; pkill -x Notes >/dev/null 2>&1; sleep 1
osascript -e 'tell application "Notes" to delete (every note whose name is "Bench Grocery")' >/dev/null 2>&1 || true
