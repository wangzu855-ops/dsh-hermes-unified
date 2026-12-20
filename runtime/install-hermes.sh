#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

ensure_dirs

if command -v hermes >/dev/null 2>&1; then
  hermes --version
  exit 0
fi

if [ ! -f "$RUNTIME_DIR/install.sh" ]; then
  curl -fsSL https://hermesagent.com/install.sh -o "$RUNTIME_DIR/install.sh"
fi

bash "$RUNTIME_DIR/install.sh" -s -- \
  --skip-browser \
  --skip-computer-use \
  --no-gateway-service

hermes doctor
