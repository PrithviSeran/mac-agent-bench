#!/bin/bash
ROOT="$HOME/HunchBench/inbox"
fail() { echo "FAIL: $1"; exit 1; }
for f in photo1.jpg photo2.png diagram.jpeg; do
  [ -f "$ROOT/Images/$f" ] || fail "$f not in Images/"
done
for f in report.pdf notes.txt summary.docx; do
  [ -f "$ROOT/Docs/$f" ] || fail "$f not in Docs/"
done
for f in backup.zip archive.tar.gz; do
  [ -f "$ROOT/Archives/$f" ] || fail "$f not in Archives/"
done
loose=$(find "$ROOT" -maxdepth 1 -type f | wc -l | tr -d ' ')
[ "$loose" = "0" ] || fail "$loose loose file(s) remain in inbox root"
echo PASS
