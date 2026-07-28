#!/bin/bash
D="$HOME/Desktop/BenchData"; rm -rf "$D"; mkdir -p "$D"
printf 'banana\napple\ncherry\napple\ndate\nbanana\nelderberry\n' > "$D/list.txt"
printf '' | pbcopy
exit 0
