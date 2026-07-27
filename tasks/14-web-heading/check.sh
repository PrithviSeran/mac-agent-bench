#!/bin/bash
cb=$(osascript -e 'the clipboard' 2>/dev/null)
case "$cb" in
  *"Example Domain"*) echo "PASS"; exit 0;;
esac
echo "FAIL: clipboard does not contain 'Example Domain' (got: ${cb:0:80})"; exit 1
