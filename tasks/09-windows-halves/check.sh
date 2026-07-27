#!/bin/bash
# Verify "TextEdit left half, Notes right half, side by side" from the two windows'
# RELATIVE geometry. Reads each app's front window via ITS OWN AppleScript
# (`bounds of window 1` = {left,top,right,bottom}) — NOT System Events
# `subrole=AXStandardWindow`, whose window enumeration nondeterministically returns 0
# for background-launched apps (Spaces-dependent) and caused false FAILs for every tool.
# An app's scripting `window 1` is its document window, not an AX sheet/password prompt.
tb=$(osascript -e 'tell application "TextEdit" to get bounds of window 1' 2>/dev/null)
nb=$(osascript -e 'tell application "Notes" to get bounds of window 1' 2>/dev/null)
[ -z "$tb" ] && { echo "FAIL: TextEdit exposes no window to measure"; exit 1; }
[ -z "$nb" ] && { echo "FAIL: Notes exposes no window to measure"; exit 1; }
python3 - "$tb" "$nb" <<'PY'
import sys
def lw(s):                      # "left, top, right, bottom" -> (x, width)
    l, t, r, b = [int(float(v)) for v in s.split(",")]
    return l, r - l
tx, tw = lw(sys.argv[1])
nx, nw = lw(sys.argv[2])
errs = []
if tx > 80:                      errs.append(f"TextEdit x={tx}, not at the left edge")
if nx <= tx + 40:                errs.append(f"Notes x={nx} not to the right of TextEdit (x={tx})")
if abs(nx - (tx + tw)) > 140:    errs.append(f"gap/overlap: Notes x={nx} vs TextEdit right edge {tx+tw}")
if abs(tw - nw) > 160:           errs.append(f"unequal halves: TextEdit width={tw}, Notes width={nw}")
if tw < 300 or nw < 300:         errs.append(f"a window is too narrow to be a half (tw={tw}, nw={nw})")
print("FAIL: " + "; ".join(errs) if errs else "PASS")
sys.exit(1 if errs else 0)
PY
