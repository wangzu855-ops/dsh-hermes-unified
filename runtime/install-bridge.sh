#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/env.sh"

ensure_dirs
ensure_token

BRIDGE_SOURCE="${BRIDGE_SOURCE:-$APP_HOME/bridge/dsh-hermes-bridge}"
PLUGIN_TARGET="$BRIDGE_DIR/plugin"
if [ ! -d "$BRIDGE_SOURCE" ]; then
  printf 'bridge_source_missing=%s\n' "$BRIDGE_SOURCE" >&2
  exit 1
fi

rm -rf "$PLUGIN_TARGET"
mkdir -p "$PLUGIN_TARGET"

TOKEN="$(bridge_token)"
sed "s/CHANGE_ME/$TOKEN/g" \
  "$BRIDGE_SOURCE/cordis.patch.yml" > "$BRIDGE_DIR/cordis.patch.yml"

cp -R "$BRIDGE_SOURCE/." "$PLUGIN_TARGET/"
cp "$BRIDGE_DIR/cordis.patch.yml" "$PLUGIN_TARGET/cordis.patch.yml"

if command -v dsh >/dev/null 2>&1; then
  dsh plugin --profile web add "$BRIDGE_DIR/plugin"
  printf 'bridge_install_requested\n'
else
  printf 'dsh_command_missing install_manually=%s\n' "$BRIDGE_DIR/plugin" >&2
  exit 1
fi
