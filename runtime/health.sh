#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

DSH_CODE="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$DSH_PORT/" || true)"
HERMES_CODE="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$HERMES_PORT/api/status" || true)"
BRIDGE_CODE="$(curl -s -o /dev/null -w '%{http_code}' \
  -H "x-hermes-token: $(bridge_token)" \
  "http://127.0.0.1:$DSH_PORT/hermes/health" || true)"

printf 'dsh=%s\nhermes=%s\nbridge=%s\n' "$DSH_CODE" "$HERMES_CODE" "$BRIDGE_CODE"
