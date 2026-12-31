#!/bin/sh
# Tests the logic, compiles every script and rebuilds the place file.
cd "$(dirname "$0")/.." || exit 1
set -e
luau tests/drive_test.luau
luau tests/conditions_test.luau
luau tests/tour_test.luau
luau tests/course_test.luau
luau tests/bot_test.luau | tail -1
# A local model task test runs as soon as the file it tests exists.
for t in tests/stage*/*_test.luau; do
  name=$(basename "$t" _test.luau)
  first=$(printf '%s' "$name" | cut -c1 | tr a-z A-Z)$(printf '%s' "$name" | cut -c2-)
  if [ -f "src/shared/$first.luau" ]; then luau "$t"; else echo "not built yet: $first"; fi
done
for f in src/*/*.luau; do luau-compile --null "$f" >/dev/null || { echo "FAILED: $f"; exit 1; }; done
if luau-analyze src/*/*.luau 2>&1 | grep -E "FunctionUnused|LocalShadow"; then
  echo "FAILED: see the warning above"; exit 1
fi
python3 tools/build.py
