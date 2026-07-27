#!/bin/bash
osascript -e 'tell application "Notes" to delete (every note whose name is "Bench Grocery")' >/dev/null 2>&1 || true
