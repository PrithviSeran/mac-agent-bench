#!/bin/bash
rm -rf "$HOME/Desktop/BenchDocs"
osascript >/dev/null 2>&1 <<'AS'
tell application "Reminders"
  if (exists list "BenchList") then
    repeat
      set rs to (reminders in list "BenchList")
      if (count of rs) = 0 then exit repeat
      delete (item 1 of rs)
      delay 0.2
    end repeat
  end if
end tell
AS
exit 0
