#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

ensure_dirs

if ! command -v hermes >/dev/null 2>&1; then
  printf 'hermes_command_missing\n' >&2
  exit 1
fi

GATEWAY_PID_FILE="$BRIDGE_DIR/hermes-gateway.pid"
WEB_PID_FILE="$BRIDGE_DIR/hermes-web.pid"

if [ ! -f "$GATEWAY_PID_FILE" ] || ! kill -0 "$(cat "$GATEWAY_PID_FILE")" 2>/dev/null; then
  cd "$HERMES_WORKSPACE"
  nohup hermes gateway run >> "$LOG_DIR/hermes-gateway.log" 2>&1 &
  printf '%s\n' "$!" > "$GATEWAY_PID_FILE"
fi

if [ ! -f "$WEB_PID_FILE" ] || ! kill -0 "$(cat "$WEB_PID_FILE")" 2>/dev/null; then
  cd "$HERMES_WORKSPACE"
  nohup hermes webapp --host 127.0.0.1 --port "$HERMES_PORT" --no-open \
    >> "$LOG_DIR/hermes-webapp.log" 2>&1 &
  printf '%s\n' "$!" > "$WEB_PID_FILE"
fi

printf 'hermes_started gateway_pid=%s web_pid=%s port=%s\n' \
  "$(cat "$GATEWAY_PID_FILE")" "$(cat "$WEB_PID_FILE")" "$HERMES_PORT"
