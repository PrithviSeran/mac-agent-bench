#!/bin/bash
rm -rf "$HOME/Desktop/BenchFiles"
osascript >/dev/null 2>&1 <<'AS'
tell application "Notes"
  repeat
    set m to (every note whose name is "Inventory")
    if (count of m) = 0 then exit repeat
    delete (item 1 of m)
    delay 0.3
  end repeat
end tell
AS
exit 0
