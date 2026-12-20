#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

for name in hermes-web hermes-gateway; do
  PID_FILE="$BRIDGE_DIR/$name.pid"
  if [ -f "$PID_FILE" ]; then
    PID="$(cat "$PID_FILE")"
    if kill -0 "$PID" 2>/dev/null; then
      kill "$PID"
      printf '%s_stopped pid=%s\n' "$name" "$PID"
    fi
    rm -f "$PID_FILE"
  fi
done
