#!/bin/sh
# Opens Aider with the local Qwen3-Coder model on this project.
# Give it the files your task names, for example:
#   tools/local-helper.sh src/shared/Messages.luau
cd "$(dirname "$0")/.." || exit 1
export OLLAMA_API_BASE=http://127.0.0.1:11434
if ! curl -s -m 2 "$OLLAMA_API_BASE/api/tags" >/dev/null; then
  ollama serve >/tmp/ollama-serve.log 2>&1 &
  sleep 3
fi
exec aider "$@"
