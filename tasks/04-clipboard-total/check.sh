#!/bin/bash
clip=$(pbpaste)
[ "$clip" = "bench-sentinel" ] && { echo "FAIL: clipboard untouched"; exit 1; }
echo "$clip" | grep -qE '1,?284\.50' || { echo "FAIL: clipboard is '$clip'"; exit 1; }
echo PASS
