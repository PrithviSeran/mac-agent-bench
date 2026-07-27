#!/bin/bash
osascript -e 'tell application "Mail" to delete (every message of drafts mailbox whose subject is "Hunch bench hello")' >/dev/null 2>&1 || true
