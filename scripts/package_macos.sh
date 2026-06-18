#!/usr/bin/env bash
#
# 构建 Hydro macOS Release 并打包为 .dmg。
#
# 步骤：
#   1. flutter build macos --release
#   2. 将官方 aria2c 复制进 .app（Contents/MacOS/aria2/aria2c，运行时同级定位）
#   3. （可选）codesign 主程序与 aria2c sidecar；App Sandbox 下 sidecar 必须同签名
#   4. 用 hdiutil 生成 .dmg
#
# 用法：
#   ARIA2_PATH=/usr/local/bin/aria2c \
#   SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
#   VERSION=1.0.0 \
#   ./scripts/package_macos.sh
#
# 变量：
#   ARIA2_PATH     官方 aria2c 路径（从 https://github.com/aria2/aria2/releases 或 brew 获取）。
#                  留空则跳过捆绑，需手动放入 .app/Contents/MacOS/aria2/aria2c。
#   SIGN_IDENTITY  codesign 身份；留空则跳过签名（仅本机测试可用）。
#   VERSION        dmg 文件名版本号（默认 0.1.0）。
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

VERSION="${VERSION:-0.1.0}"
ARIA2_PATH="${ARIA2_PATH:-}"
SIGN_IDENTITY="${SIGN_IDENTITY:-}"
APP_NAME="hydro"

echo "==> flutter build macos --release"
flutter build macos --release

APP_PATH="$REPO_ROOT/build/macos/Build/Products/Release/${APP_NAME}.app"
if [[ ! -d "$APP_PATH" ]]; then
  # 兼容产物名大小写差异
  APP_PATH="$(find "$REPO_ROOT/build/macos/Build/Products/Release" -maxdepth 1 -name '*.app' | head -n1)"
fi
[[ -d "$APP_PATH" ]] || { echo "未找到 .app 产物" >&2; exit 1; }
echo "==> App: $APP_PATH"

ARIA2_DIR="$APP_PATH/Contents/MacOS/aria2"
mkdir -p "$ARIA2_DIR"
if [[ -n "$ARIA2_PATH" ]]; then
  echo "==> 捆绑 aria2c: $ARIA2_PATH"
  cp -f "$ARIA2_PATH" "$ARIA2_DIR/aria2c"
  chmod +x "$ARIA2_DIR/aria2c"
else
  echo "警告：未提供 ARIA2_PATH，跳过 aria2c 捆绑。请手动放入 $ARIA2_DIR/aria2c" >&2
fi

if [[ -n "$SIGN_IDENTITY" ]]; then
  echo "==> codesign（含 sidecar，App Sandbox 要求同签名）"
  if [[ -f "$ARIA2_DIR/aria2c" ]]; then
    codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$ARIA2_DIR/aria2c"
  fi
  codesign --force --deep --options runtime --timestamp \
    --entitlements "$REPO_ROOT/macos/Runner/Release.entitlements" \
    --sign "$SIGN_IDENTITY" "$APP_PATH"
  echo "==> 公证（notarytool）请参考 docs/packaging.md"
else
  echo "警告：未提供 SIGN_IDENTITY，跳过签名（分发前必须签名+公证）" >&2
fi

DMG_OUT="$REPO_ROOT/build/Hydro-${VERSION}.dmg"
STAGING="$(mktemp -d)"
cp -R "$APP_PATH" "$STAGING/"
ln -s /Applications "$STAGING/Applications"
echo "==> 生成 dmg: $DMG_OUT"
rm -f "$DMG_OUT"
hdiutil create -volname "Hydro" -srcfolder "$STAGING" -ov -format UDZO "$DMG_OUT"
rm -rf "$STAGING"

echo "==> 完成：$DMG_OUT"
