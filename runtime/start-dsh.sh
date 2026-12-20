#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

ensure_dirs

if ! command -v dsh >/dev/null 2>&1; then
  printf 'dsh_command_missing\n' >&2
  exit 1
fi

PID_FILE="$BRIDGE_DIR/dsh.pid"
if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  printf 'dsh_already_running pid=%s\n' "$(cat "$PID_FILE")"
  exit 0
fi

cd "$DSH_WORKSPACE"
nohup dsh web --port "$DSH_PORT" >> "$LOG_DIR/dsh-web.log" 2>&1 &
printf '%s\n' "$!" > "$PID_FILE"
printf 'dsh_started pid=%s port=%s\n' "$!" "$DSH_PORT"
