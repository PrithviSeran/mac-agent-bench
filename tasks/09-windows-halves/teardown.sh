#!/bin/bash
osascript -e 'tell application "TextEdit" to quit saving no' >/dev/null 2>&1
osascript -e 'tell application "Notes" to quit' >/dev/null 2>&1
rm -f /tmp/hunchbench-textedit.txt
exit 0
