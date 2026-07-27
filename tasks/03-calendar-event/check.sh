#!/bin/bash
open -gj -a Calendar
sleep 1
out=$(osascript <<'EOF'
set tmr to (current date) + 1 * days
tell application "Calendar"
  tell calendar "HunchBench"
    set evs to (every event whose summary is "Bench Sync")
    repeat with e in evs
      set sd to start date of e
      if (year of sd is year of tmr) and (month of sd is month of tmr) and (day of sd is day of tmr) and (hours of sd is 15) and (minutes of sd is 0) then
        return "PASS"
      end if
    end repeat
    if (count of evs) is 0 then return "no event named Bench Sync"
    return "event exists but wrong date/time"
  end tell
end tell
EOF
)
[ "$out" = "PASS" ] && echo PASS || { echo "FAIL: $out"; exit 1; }
