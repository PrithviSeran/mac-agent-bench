#!/bin/bash
osascript -e 'tell application "Calendar" to tell calendar "HunchBench" to delete (every event whose summary is "Bench Sync")' >/dev/null 2>&1 || true
