#!/bin/bash
body=$(osascript 2>/dev/null <<'AS'
tell application "Notes"
  set m to (every note whose name is "Grocery")
  if (count of m) = 0 then return "NONE"
  return body of (item 1 of m)
end tell
AS
)
[ "$body" = "NONE" ] && { echo "FAIL: no 'Grocery' note"; exit 1; }
low=$(printf '%s' "$body" | tr 'A-Z' 'a-z')
printf '%s' "$low" | grep -q "soda" && { echo "FAIL: 'soda' line was not removed"; exit 1; }
for d in "milk \[got\]" "cheese \[got\]" "yogurt \[got\]"; do
  printf '%s' "$low" | grep -q "$d" || { echo "FAIL: missing dairy tag ($d)"; exit 1; }
done
printf '%s' "$low" | grep -q "bread" || { echo "FAIL: 'bread' line went missing"; exit 1; }
printf '%s' "$low" | grep -q "apples" || { echo "FAIL: 'apples' line went missing"; exit 1; }
echo "PASS"; exit 0
