#!/bin/bash
osascript -e 'set the clipboard to "Buy oat milk 4L"' >/dev/null 2>&1
osascript >/dev/null 2>&1 <<'AS'
tell application "Reminders"
  repeat
    set m to (every reminder whose name is "Buy oat milk 4L")
    if (count of m) = 0 then exit repeat
    delete (item 1 of m)
    delay 0.3
  end repeat
end tell
AS
exit 0
