#!/bin/bash
body=$(osascript -e 'tell application "Notes" to get body of (first note whose name is "Bench Grocery")' 2>/dev/null)
[ -n "$body" ] || { echo "FAIL: note 'Bench Grocery' not found"; exit 1; }
for item in milk eggs bread; do
  echo "$body" | grep -qi "$item" || { echo "FAIL: '$item' missing from note body"; exit 1; }
done
echo PASS
