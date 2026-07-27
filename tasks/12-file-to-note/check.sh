#!/bin/bash
body=$(osascript 2>/dev/null <<'AS'
tell application "Notes"
  set matches to (every note whose name is "Bench Relay")
  if (count of matches) = 0 then return "NONE"
  return body of (item 1 of matches)
end tell
AS
)
[ "$body" = "NONE" ] && { echo "FAIL: no note titled 'Bench Relay'"; exit 1; }
case "$body" in
  *HB-TOKEN-7391*) echo "PASS"; exit 0;;
  *) echo "FAIL: 'Bench Relay' note body lacks the token HB-TOKEN-7391 (got: ${body:0:80})"; exit 1;;
esac
