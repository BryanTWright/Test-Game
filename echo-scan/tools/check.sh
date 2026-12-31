#!/bin/sh
# Tests the logic, compiles every script and rebuilds the place file.
cd "$(dirname "$0")/.." || exit 1
set -e
luau tests/maze_test.luau
luau tests/layout_test.luau
luau tests/stamina_test.luau
luau tests/roles_test.luau
luau tests/discoveries_test.luau
luau tests/stages_test.luau
luau tests/shop_test.luau
luau tests/hiding_test.luau
luau tests/distress_test.luau
luau tests/vault_test.luau
luau tests/crack_test.luau
luau tests/dotgrid_test.luau
luau tests/noise_test.luau
luau tests/wallart_test.luau
luau tests/props_test.luau
luau tests/shroud_test.luau
luau tests/messages_test.luau
# A bag task's test runs once its module exists.
for t in tests/bag/*_test.luau; do
  name=$(basename "$t" _test.luau)
  module="src/shared/$(echo "$name" | awk '{ print toupper(substr($0,1,1)) substr($0,2) }').luau"
  if [ -f "$module" ]; then luau "$t"; else echo "not built yet: $module"; fi
done
for f in src/*/*.luau; do luau-compile --null "$f" >/dev/null || { echo "FAILED: $f"; exit 1; }; done
if luau-analyze src/*/*.luau 2>&1 | grep -E "FunctionUnused|LocalShadow"; then
  echo "FAILED: see the warning above (is a function defined after it is used?)"; exit 1
fi
# Lines an edit must never lose: without them the screen text stops updating.
for line in 'top.Text = Messages.status(' 'hint.Text = Messages.hint('; do
  grep -qF "$line" src/client/Client.client.luau || { echo "FAILED: Client.client.luau lost: $line"; exit 1; }
done
python3 tools/build.py
