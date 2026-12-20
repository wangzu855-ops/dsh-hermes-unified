#!/usr/bin/env bash
set -euo pipefail

APP_HOME="${APP_HOME:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
RUNTIME_DIR="${RUNTIME_DIR:-$APP_HOME/runtime}"
DSH_HOME_DIR="${DSH_HOME_DIR:-$APP_HOME/dsh/home}"
DSH_WORKSPACE="${DSH_WORKSPACE:-$APP_HOME/dsh/workspace}"
HERMES_HOME_DIR="${HERMES_HOME_DIR:-$APP_HOME/hermes/home}"
HERMES_WORKSPACE="${HERMES_WORKSPACE:-$APP_HOME/hermes/workspace}"
BRIDGE_DIR="${BRIDGE_DIR:-$APP_HOME/bridge}"
OUTBOX_DIR="${OUTBOX_DIR:-$BRIDGE_DIR/outbox}"
LOG_DIR="${LOG_DIR:-$APP_HOME/logs}"
TOKEN_FILE="${TOKEN_FILE:-$BRIDGE_DIR/token.txt}"

DSH_PORT="${DSH_PORT:-3080}"
HERMES_PORT="${HERMES_PORT:-9119}"
HERMES_GATEWAY_PORT="${HERMES_GATEWAY_PORT:-8765}"

export APP_HOME RUNTIME_DIR DSH_HOME_DIR DSH_WORKSPACE HERMES_HOME_DIR HERMES_WORKSPACE
export BRIDGE_DIR OUTBOX_DIR LOG_DIR TOKEN_FILE
export DSH_PORT HERMES_PORT HERMES_GATEWAY_PORT
export HERMES_HOME="$HERMES_HOME_DIR"
export HERMES_CONFIG_PATH="$HERMES_HOME_DIR/config.yaml"
export PATH="$RUNTIME_DIR/bin:$PATH"

ensure_dirs() {
  mkdir -p "$DSH_HOME_DIR" "$DSH_WORKSPACE" "$HERMES_HOME_DIR" "$HERMES_WORKSPACE"
  mkdir -p "$BRIDGE_DIR" "$OUTBOX_DIR" "$LOG_DIR" "$RUNTIME_DIR/bin"
}

ensure_token() {
  if [ ! -s "$TOKEN_FILE" ]; then
    if command -v openssl >/dev/null 2>&1; then
      openssl rand -hex 24 > "$TOKEN_FILE"
    else
      date +%s%N | sha256sum | cut -c1-48 > "$TOKEN_FILE"
    fi
    chmod 600 "$TOKEN_FILE"
  fi
}

bridge_token() {
  tr -d '\r\n' < "$TOKEN_FILE"
}
