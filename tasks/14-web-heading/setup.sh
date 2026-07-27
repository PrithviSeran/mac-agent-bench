#!/bin/bash
# park a sentinel on the clipboard so only a real extraction passes
osascript -e 'set the clipboard to "HB-CLEAR-SENTINEL"' >/dev/null 2>&1
exit 0
