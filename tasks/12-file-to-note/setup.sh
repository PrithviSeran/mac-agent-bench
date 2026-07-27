#!/bin/bash
printf 'HB-TOKEN-7391\n' > /tmp/hunchbench-src.txt
# remove any prior "Bench Relay" note (re-query + delete-one; deleting inside a
# `repeat with x in (whose ...)` loop silently no-ops in Notes)
osascript >/dev/null 2>&1 <<'AS'
tell application "Notes"
  repeat
    set m to (every note whose name is "Bench Relay")
    if (count of m) = 0 then exit repeat
    delete (item 1 of m)
    delay 0.3
  end repeat
end tell
AS
exit 0
