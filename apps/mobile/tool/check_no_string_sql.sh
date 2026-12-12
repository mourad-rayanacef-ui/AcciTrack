#!/usr/bin/env bash
# Local SQL must use typed Drift queries or bound variables only.
set -euo pipefail
cd "$(dirname "$0")/.."
if grep -RInE 'customSelect\(.*\$|customStatement\(.*\$|rawQuery|rawInsert|rawUpdate|rawDelete' lib; then
  echo "String-built SQL is forbidden. Use Drift's typed API or Variable placeholders."; exit 1
fi
echo "no-string-sql check passed"
