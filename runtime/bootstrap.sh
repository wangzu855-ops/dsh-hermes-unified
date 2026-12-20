#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

ensure_dirs
ensure_token

printf 'APP_HOME=%s\n' "$APP_HOME"
printf 'DSH_HOME=%s\n' "$DSH_HOME_DIR"
printf 'HERMES_HOME=%s\n' "$HERMES_HOME_DIR"
printf 'BRIDGE_DIR=%s\n' "$BRIDGE_DIR"
printf 'TOKEN_FILE=%s\n' "$TOKEN_FILE"
printf 'bootstrap=ok\n'
