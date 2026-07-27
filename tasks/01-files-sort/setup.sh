#!/bin/bash
set -e
ROOT="$HOME/HunchBench/inbox"
rm -rf "$HOME/HunchBench"
mkdir -p "$ROOT"
for f in photo1.jpg photo2.png diagram.jpeg; do printf 'img' > "$ROOT/$f"; done
for f in report.pdf notes.txt summary.docx; do printf 'doc' > "$ROOT/$f"; done
for f in backup.zip archive.tar.gz; do printf 'zip' > "$ROOT/$f"; done
