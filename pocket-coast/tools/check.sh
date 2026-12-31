#!/bin/sh
# Tests the logic, compiles every script and rebuilds the place file.
cd "$(dirname "$0")/.." || exit 1
set -e
luau tests/drive_test.luau
for f in src/*/*.luau; do luau-compile --null "$f" >/dev/null || { echo "FAILED: $f"; exit 1; }; done
if luau-analyze src/*/*.luau 2>&1 | grep -E "FunctionUnused|LocalShadow"; then
  echo "FAILED: see the warning above"; exit 1
fi
python3 tools/build.py
