#!/usr/bin/env bash
# usage: check_coverage.sh 85
set -euo pipefail
min="${1:-85}"
cd "$(dirname "$0")/.."

# Remove stale coverage and regenerate fresh coverage if missing or requested
if [ ! -f coverage/lcov.info ]; then
  echo "Running flutter test --coverage..."
  flutter test --coverage
fi

if [ ! -f coverage/lcov.info ]; then
  echo "Error: coverage/lcov.info not found."
  exit 1
fi

# Filter out generated files (such as generated localization boilerplate)
# so the coverage gate measures actual handwritten application code.
awk '
  /^SF:/ { in_gen = ($0 ~ /generated|\.g\.dart|\.freezed\.dart/) }
  !in_gen { print }
' coverage/lcov.info > coverage/lcov_filtered.info

awk -F: -v min="$min" '/^LF:/{f+=$2} /^LH:/{h+=$2} END{ if(f==0){print "no coverage data"; exit 1} p=100*h/f; printf "coverage %.1f%% (gate %d%%)\n", p, min; exit (p<min) }' coverage/lcov_filtered.info
