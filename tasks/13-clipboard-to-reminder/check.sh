#!/bin/bash
n=$(osascript -e 'tell application "Reminders" to count (every reminder whose name is "Buy oat milk 4L")' 2>/dev/null)
[ -n "$n" ] || { echo "FAIL: could not query Reminders"; exit 1; }
[ "$n" -ge 1 ] && { echo "PASS"; exit 0; }
echo "FAIL: no reminder titled 'Buy oat milk 4L'"; exit 1
