#!/bin/bash
osascript -e 'tell application "System Settings" to quit' >/dev/null 2>&1
v=$(defaults read com.apple.universalaccess reduceMotion 2>/dev/null || echo 0)
if [ "$v" = "1" ]; then
  echo "Reduce Motion is already ON - turn it off manually (System Settings > Accessibility > Display) first"
  exit 1
fi
exit 0
