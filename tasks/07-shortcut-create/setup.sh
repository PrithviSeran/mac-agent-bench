#!/bin/bash
osascript -e 'tell application "Shortcuts" to quit' >/dev/null 2>&1
if shortcuts list 2>/dev/null | grep -Fxq "Bench Echo"; then
  echo "leftover 'Bench Echo' shortcut exists - delete it manually in Shortcuts first"
  exit 1
fi
exit 0
