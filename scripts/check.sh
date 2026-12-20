#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "[1/4] shell syntax"
while IFS= read -r f; do
  bash -n "$f"
done < <(find runtime scripts -type f -name '*.sh' | sort)

echo "[2/4] dsh bridge syntax"
node --check bridge/dsh-hermes-bridge/index.js
node --check bridge/dsh-hermes-bridge/test/bridge.test.js

echo "[3/4] hermes tool syntax"
python3 -m py_compile hermes-tools/dsh_tool.py

echo "[4/4] node tests"
node --test bridge/dsh-hermes-bridge/test/bridge.test.js

echo "OK"
