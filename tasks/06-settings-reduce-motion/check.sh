#!/bin/bash
v=$(defaults read com.apple.universalaccess reduceMotion 2>/dev/null || echo 0)
if [ "$v" = "1" ]; then echo PASS; exit 0; fi
echo "FAIL: reduceMotion reads '$v', expected 1"
exit 1
