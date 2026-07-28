#!/bin/bash
names=$(osascript 2>/dev/null <<'AS'
tell application "Reminders"
  if not (exists list "BenchList") then return "NOLIST"
  set out to ""
  repeat with r in (reminders in list "BenchList")
    set out to out & (name of r) & "|"
  end repeat
  return out
end tell
AS
)
[ "$names" = "NOLIST" ] && { echo "FAIL: no 'BenchList' Reminders list"; exit 1; }
case "$names" in *contract.pdf*) :;; *) echo "FAIL: no reminder 'contract.pdf' (got: $names)"; exit 1;; esac
case "$names" in *invoice.pdf*) :;; *) echo "FAIL: no reminder 'invoice.pdf' (got: $names)"; exit 1;; esac
case "$names" in *image.png*|*memo.txt*) echo "FAIL: a non-PDF got a reminder (got: $names)"; exit 1;; esac
echo "PASS"; exit 0
