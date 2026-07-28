#!/bin/bash
IN="$HOME/Desktop/BenchInbox"; IMG="$HOME/Desktop/BenchImages"
fail(){ echo "FAIL: $1"; exit 1; }
[ "$(cat "$IMG/a.png" 2>/dev/null)" = "ORIG-A" ] || fail "BenchImages/a.png missing or was overwritten (expected ORIG-A)"
[ "$(cat "$IMG/a-new.png" 2>/dev/null)" = "INBOX-A" ] || fail "BenchImages/a-new.png missing or wrong (expected the moved INBOX-A)"
[ "$(cat "$IMG/b.png" 2>/dev/null)" = "INBOX-B" ] || fail "BenchImages/b.png missing or wrong"
ls "$IN"/*.png >/dev/null 2>&1 && fail "PNGs still left in BenchInbox"
[ -f "$IN/c.txt" ] || fail "the non-PNG c.txt should have stayed in BenchInbox"
echo "PASS"; exit 0
