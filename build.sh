#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALLER="${1:-}"
ELECTRON_VERSION="43.7.7"
ELECTRON_SHA256="4d0a48398c444258dbcf2f5f83b49ca5bc53583130f354e0c299dad5b22b5271"
JIEBA_URL="https://registry.npmjs.org/@node-rs/jieba-linux-x64-gnu/-/jieba-linux-x64-gnu-2.0.4.tgz"
WORK="$ROOT/build"
OUT="$ROOT/dist/kimi-linux"
die() { printf 'error: %s\n' "$1" >&2; exit 1; }
[[ -n "$INSTALLER" && -f "$INSTALLER" ]] || die "usage: $0 /path/to/kimi_*.exe"
for tool in 7z node curl unzip tar sha256sum; do command -v "$tool" >/dev/null || die "missing required command: $tool"; done
[[ "$(uname -m)" == x86_64 ]] || die 'this builder currently targets x86_64 Linux'
rm -rf "$WORK" "$OUT"
mkdir -p "$WORK" "$OUT/native/app" "$OUT/native/app/resources/targets/linux-x64/runtime"
printf 'Installer SHA-256: '
sha256sum "$INSTALLER"
7z e -so "$INSTALLER" '$PLUGINSDIR/app-64.7z' > "$WORK/app-64.7z"
7z x "$WORK/app-64.7z" -o"$OUT/native/app" -y >/dev/null
node "$ROOT/tools/extract-asar.cjs" "$OUT/native/app/resources/app.asar" "$OUT/native/app/resources"
curl -fL "https://github.com/electron/electron/releases/download/v${ELECTRON_VERSION}/electron-v${ELECTRON_VERSION}-linux-x64.zip" -o "$WORK/electron.zip"
printf '%s  %s\n' "$ELECTRON_SHA256" "$WORK/electron.zip" | sha256sum -c -
unzip -q "$WORK/electron.zip" -d "$WORK/electron"
cp -a "$WORK/electron/." "$OUT/native/app/resources/targets/linux-x64/runtime/"
mkdir -p "$OUT/native/app/resources/targets/linux-x64/daimon-bundle"
tar -xzf "$OUT/native/app/resources/resources/daimon-core.tar.gz" -C "$OUT/native/app/resources/targets/linux-x64/daimon-bundle"
mkdir -p "$OUT/native/app/resources/targets/linux-x64/daimon-bundle/app/daimon/node_modules/@node-rs/jieba-linux-x64-gnu"
curl -fL "$JIEBA_URL" -o "$WORK/jieba.tgz"
tar -xzf "$WORK/jieba.tgz" --strip-components=1 -C "$OUT/native/app/resources/targets/linux-x64/daimon-bundle/app/daimon/node_modules/@node-rs/jieba-linux-x64-gnu"
for helper in daimon kimi-daimon; do
  cp "$ROOT/$helper.template" "$OUT/native/app/resources/targets/linux-x64/daimon-bundle/bin/$helper"
  chmod +x "$OUT/native/app/resources/targets/linux-x64/daimon-bundle/bin/$helper"
done
cp "$ROOT/run-kimi-native.template.sh" "$OUT/run-kimi-native.sh"
cp "$ROOT/kimi-native.desktop" "$OUT/kimi-native.desktop"
sed -i "s#@@INSTALL_ROOT@@#$OUT#g" "$OUT/kimi-native.desktop"
chmod +x "$OUT/run-kimi-native.sh"
printf '\nBuild complete: %s\n' "$OUT"
