#!/bin/bash
osascript -e 'tell application "System Settings" to quit' >/dev/null 2>&1
v=$(defaults read com.apple.universalaccess reduceMotion 2>/dev/null || echo 0)
if [ "$v" = "1" ]; then
  echo "WARNING: Reduce Motion left ON - shell reset is TCC-blocked; turn it off manually before the next trial"
fi
exit 0
