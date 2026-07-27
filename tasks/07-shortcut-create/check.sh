#!/bin/bash
shortcuts list 2>/dev/null | grep -Fxq "Bench Echo" || { echo "FAIL: no shortcut named 'Bench Echo'"; exit 1; }
f=/tmp/hunchbench-echo-out.txt
timeout 15 shortcuts run "Bench Echo" --output-path "$f" >/dev/null 2>&1
out=$(cat "$f" 2>/dev/null); rm -f "$f"
[ "$out" = "hunchbench-ok" ] || { echo "FAIL: 'Bench Echo' exists but outputs '$out', expected 'hunchbench-ok'"; exit 1; }
echo PASS
