#!/bin/bash
D="$HOME/Desktop/BenchDocs"; rm -rf "$D"; mkdir -p "$D"
for f in contract.pdf invoice.pdf image.png memo.txt; do printf 'x' > "$D/$f"; done
osascript >/dev/null 2>&1 <<'AS'
tell application "Reminders"
  if not (exists list "BenchList") then make new list with properties {name:"BenchList"}
  repeat
    set rs to (reminders in list "BenchList")
    if (count of rs) = 0 then exit repeat
    delete (item 1 of rs)
    delay 0.2
  end repeat
end tell
AS
exit 0
