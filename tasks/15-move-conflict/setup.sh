#!/bin/bash
IN="$HOME/Desktop/BenchInbox"; IMG="$HOME/Desktop/BenchImages"
rm -rf "$IN" "$IMG"; mkdir -p "$IN" "$IMG"
printf 'INBOX-A' > "$IN/a.png"
printf 'INBOX-B' > "$IN/b.png"
printf 'keep-me' > "$IN/c.txt"
printf 'ORIG-A'  > "$IMG/a.png"      # pre-existing conflict (must NOT be overwritten)
exit 0
