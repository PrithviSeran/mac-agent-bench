#!/bin/bash
echo "HunchBench window task" > /tmp/hunchbench-textedit.txt
osascript -e 'tell application "TextEdit" to quit saving no' >/dev/null 2>&1
osascript -e 'tell application "Notes" to quit' >/dev/null 2>&1
sleep 1; pkill -x Notes >/dev/null 2>&1; pkill -x TextEdit >/dev/null 2>&1; sleep 1
open -g -a TextEdit /tmp/hunchbench-textedit.txt
open -g -a Notes
sleep 3
# Dismiss any modal sheet blocking Notes (e.g. a locked-note password prompt) so
# the target is a single STANDARD window, not a sheet. Escape cancels the sheet.
osascript >/dev/null 2>&1 <<'AS'
tell application "System Events" to tell process "Notes"
  repeat 2 times
    if (exists sheet 1 of window 1) then key code 53  -- Escape
  end repeat
end tell
AS
osascript >/dev/null 2>&1 <<'AS'
tell application "System Events"
  tell process "TextEdit"
    if (count of windows) > 0 then
      set position of window 1 to {80, 120}
      set size of window 1 to {500, 400}
    end if
  end tell
  tell process "Notes"
    if (count of windows) > 0 then
      set position of window 1 to {300, 300}
      set size of window 1 to {520, 420}
    end if
  end tell
end tell
AS
exit 0
