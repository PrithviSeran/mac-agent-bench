#!/bin/bash
osascript -e 'tell application "Calendar" to quit' >/dev/null 2>&1 &
sleep 2; pkill -x Calendar >/dev/null 2>&1; sleep 1
open -gj -a Calendar
for i in {1..10}; do
  osascript -e 'tell application "Calendar" to count calendars' >/dev/null 2>&1 && break
  sleep 1
done
osascript <<'EOF'
tell application "Calendar"
  if not (exists calendar "HunchBench") then
    make new calendar with properties {name:"HunchBench"}
  end if
  tell calendar "HunchBench"
    delete (every event whose summary is "Bench Sync")
  end tell
end tell
EOF
