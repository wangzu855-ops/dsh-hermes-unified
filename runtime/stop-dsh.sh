#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

PID_FILE="$BRIDGE_DIR/dsh.pid"
if [ ! -f "$PID_FILE" ]; then
  printf 'dsh_not_running\n'
  exit 0
fi

PID="$(cat "$PID_FILE")"
if kill -0 "$PID" 2>/dev/null; then
  kill "$PID"
  printf 'dsh_stopped pid=%s\n' "$PID"
else
  printf 'dsh_stale_pid\n'
fi
rm -f "$PID_FILE"
