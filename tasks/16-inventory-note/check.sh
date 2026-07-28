#!/bin/bash
body=$(osascript 2>/dev/null <<'AS'
tell application "Notes"
  set m to (every note whose name is "Inventory")
  if (count of m) = 0 then return "NONE"
  return body of (item 1 of m)
end tell
AS
)
[ "$body" = "NONE" ] && { echo "FAIL: no note titled 'Inventory'"; exit 1; }
low=$(printf '%s' "$body" | tr 'A-Z' 'a-z')
for n in report.pdf budget.pdf logo.png notes.txt; do
  printf '%s' "$low" | grep -q "$n" || { echo "FAIL: 'Inventory' note is missing $n"; exit 1; }
done
for t in pdf png txt; do
  printf '%s' "$low" | grep -q "$t" || { echo "FAIL: 'Inventory' note lacks a $t section"; exit 1; }
done
echo "PASS"; exit 0
