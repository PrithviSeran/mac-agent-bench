#!/bin/bash
set -e
mkdir -p "$HOME/HunchBench"
cat > "$HOME/HunchBench/invoice.txt" <<'EOF'
ACME Consulting — Invoice #4821
Date: 2026-07-01

  Design review ........ $420.00
  Prototype build ...... $655.00
  Rush fee ............. $209.50

  Grand total .......... $1,284.50
EOF
printf 'bench-sentinel' | pbcopy
