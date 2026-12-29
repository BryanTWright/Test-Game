#!/bin/sh
# Tests the logic, compiles every script and rebuilds the place file.
cd "$(dirname "$0")/.." || exit 1
set -e
luau tests/maze_test.luau
luau tests/layout_test.luau
luau tests/stamina_test.luau
for f in src/*/*.luau; do luau-compile --null "$f" >/dev/null || { echo "FAILED: $f"; exit 1; }; done
python3 tools/build.py
