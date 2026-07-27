#!/bin/bash
osascript -e 'tell application "Shortcuts" to quit' >/dev/null 2>&1
if shortcuts list 2>/dev/null | grep -Fxq "Bench Echo"; then
  echo "WARNING: 'Bench Echo' left in Shortcuts - no programmatic delete; remove manually before the next trial"
fi
exit 0
