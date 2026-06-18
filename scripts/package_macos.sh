#!/usr/bin/env bash
#
# 构建 Hydro macOS Release 并打包为 .dmg。
#
# 步骤：
#   1. flutter build macos --release
#   2. 将 aria2c 复制进 .app（Contents/MacOS/aria2/aria2c，运行时同级定位）
#   3. 用 dylibbundler 把 aria2c 依赖的非系统 .dylib 一并打包进
#      Contents/MacOS/aria2/libs/ 并改写加载路径（自包含，不依赖 Homebrew）
#   4. codesign：提供 SIGN_IDENTITY 时正式签名，否则 ad-hoc 签名（Apple Silicon
#      上被 dylibbundler 改写过的二进制必须重新签名，否则会被直接 kill）
#   5. 用 hdiutil 生成 .dmg
#
# 用法：
#   ARIA2_PATH=/opt/homebrew/bin/aria2c \
#   SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
#   VERSION=1.0.0 \
#   ./scripts/package_macos.sh
#
# 变量：
#   ARIA2_PATH     aria2c 路径（brew 或 https://github.com/aria2/aria2/releases）。
#                  留空则跳过捆绑，需手动放入 .app/Contents/MacOS/aria2/aria2c。
#   SIGN_IDENTITY  codesign 身份；留空则用 ad-hoc 签名（本机测试可用，分发需正式签名+公证）。
#   VERSION        dmg 文件名版本号（默认 0.1.0）。
#
# 依赖：dylibbundler（`brew install dylibbundler`）。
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

  # 把 aria2c 依赖的非系统 .dylib 一并打包进 aria2/libs/ 并改写加载路径，
  # 使其自包含、不依赖目标机的 Homebrew（否则在无 brew 的机器上启动即 abort）。
  if command -v dylibbundler >/dev/null 2>&1; then
    echo "==> dylibbundler 打包 aria2c 动态库依赖"
    dylibbundler --overwrite-files --bundle-deps --create-dir \
      --fix-file "$ARIA2_DIR/aria2c" \
      --dest-dir "$ARIA2_DIR/libs" \
      --install-path "@executable_path/libs/"
  else
    echo "警告：未安装 dylibbundler，aria2c 可能因缺少依赖库无法在目标机启动" >&2
    echo "      安装：brew install dylibbundler" >&2
  fi
else
  echo "警告：未提供 ARIA2_PATH，跳过 aria2c 捆绑。请手动放入 $ARIA2_DIR/aria2c" >&2
fi

# 签名（必须在 dylibbundler 改写二进制之后）：提供身份则正式签名，否则 ad-hoc。
# dylibbundler 改写过的二进制与库会失去原签名，Apple Silicon 上未签名会被直接
# kill，因此即便无证书也要做 ad-hoc 签名。
if [[ -n "$SIGN_IDENTITY" ]]; then
  CODESIGN_ID="$SIGN_IDENTITY"
  RUNTIME_OPTS=(--options runtime --timestamp)
else
  CODESIGN_ID="-"
  RUNTIME_OPTS=()
  echo "警告：未提供 SIGN_IDENTITY，使用 ad-hoc 签名（分发前必须正式签名+公证）" >&2
fi
echo "==> codesign（自内向外：libs → aria2c → .app），身份：$CODESIGN_ID"
# 注：用 ${arr[@]+"${arr[@]}"} 形式展开，兼容 macOS 自带 bash 3.2——其在
# set -u 下把空数组 "${arr[@]}" 视为未绑定变量而报错中止。
if [[ -d "$ARIA2_DIR/libs" ]]; then
  find "$ARIA2_DIR/libs" -name '*.dylib' -print0 |
    while IFS= read -r -d '' lib; do
      codesign --force ${RUNTIME_OPTS[@]+"${RUNTIME_OPTS[@]}"} --sign "$CODESIGN_ID" "$lib"
    done
fi
if [[ -f "$ARIA2_DIR/aria2c" ]]; then
  codesign --force ${RUNTIME_OPTS[@]+"${RUNTIME_OPTS[@]}"} --sign "$CODESIGN_ID" "$ARIA2_DIR/aria2c"
fi
codesign --force ${RUNTIME_OPTS[@]+"${RUNTIME_OPTS[@]}"} \
  --entitlements "$REPO_ROOT/macos/Runner/Release.entitlements" \
  --sign "$CODESIGN_ID" "$APP_PATH"
if [[ -n "$SIGN_IDENTITY" ]]; then
  echo "==> 公证（notarytool）请参考 docs/packaging.md"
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
