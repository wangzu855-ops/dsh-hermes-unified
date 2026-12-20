#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

mkdir -p dist
tar -czf dist/runtime.tar.gz runtime bridge hermes-tools
sha256sum dist/runtime.tar.gz > dist/runtime.sha256

echo "created dist/runtime.tar.gz"
echo "created dist/runtime.sha256"
