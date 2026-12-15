#!/usr/bin/env bash
set -euo pipefail
APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
RUNTIME_DIR="$APP_DIR/native/app/resources/targets/linux-x64/runtime"
TARGET_DIR="$APP_DIR/native/app/resources/targets/linux-x64"
[[ -x "$RUNTIME_DIR/electron" ]] || { echo 'Electron runtime missing; rebuild.' >&2; exit 1; }
[[ -x "$TARGET_DIR/daimon-bundle/bin/daimon" && -x "$TARGET_DIR/daimon-bundle/bin/kimi-daimon" ]] || { echo 'Work helpers missing; rebuild.' >&2; exit 1; }
[[ -x "$TARGET_DIR/runtime/node" ]] || ln -s "$(command -v node)" "$TARGET_DIR/runtime/node"
if [[ ! -u "$RUNTIME_DIR/chrome-sandbox" ]]; then
  echo "Electron sandbox needs: sudo chown root:root '$RUNTIME_DIR/chrome-sandbox' && sudo chmod 4755 '$RUNTIME_DIR/chrome-sandbox'" >&2
  exit 1
fi
export DAIMON_BUNDLE_NODE_BIN="$TARGET_DIR/runtime/node"
unset ELECTRON_RUN_AS_NODE
cd "$APP_DIR"
exec "$RUNTIME_DIR/electron" "$APP_DIR/native/app" "$@" >>"$APP_DIR/kimi-native.log" 2>&1
