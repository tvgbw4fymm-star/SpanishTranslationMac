#!/bin/bash
# Builds a standalone, locally runnable app in dist/. No distribution signing.
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$PROJECT_ROOT/dist/西语翻译.app"

case "$APP" in
  "$PROJECT_ROOT"/dist/*.app) ;;
  *) echo "Refusing to replace unexpected app path: $APP" >&2; exit 1 ;;
esac

echo "==> Swift release build"
cd "$PROJECT_ROOT"
swift build -c release --product XiYuFanYi
BIN_DIR="$(swift build -c release --show-bin-path)"

echo "==> Assemble app bundle"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/Fonts" "$APP/Contents/Resources/Icons"
cp "$BIN_DIR/XiYuFanYi" "$APP/Contents/MacOS/XiYuFanYi"
chmod +x "$APP/Contents/MacOS/XiYuFanYi"
cp "$PROJECT_ROOT/build-support/Info.plist" "$APP/Contents/Info.plist"

if [ -f "$PROJECT_ROOT/build-support/AppIcon.icns" ]; then
  cp "$PROJECT_ROOT/build-support/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
fi

if [ -f "$PROJECT_ROOT/build-support/ATTRIBUTION.md" ]; then
  cp "$PROJECT_ROOT/build-support/ATTRIBUTION.md" "$APP/Contents/Resources/ATTRIBUTION.md"
fi

cp "$PROJECT_ROOT/Resources/Icons/"*.png "$APP/Contents/Resources/Icons/"
cp "$PROJECT_ROOT/Resources/Fonts/LXGWWenKai-Light.ttf" "$APP/Contents/Resources/Fonts/"
cp "$PROJECT_ROOT/Resources/Fonts/LICENSE-LXGWWenKai.txt" "$APP/Contents/Resources/Fonts/"

find "$APP" -name '__pycache__' -type d -prune -exec rm -rf {} + 2>/dev/null || true
xattr -cr "$APP" 2>/dev/null || true

echo "==> Ad-hoc code signature (local QA only)"
sign_app() {
  xattr -cr "$APP" 2>/dev/null || true
  xattr -d com.apple.FinderInfo "$APP" 2>/dev/null || true
  xattr -d 'com.apple.fileprovider.fpfs#P' "$APP" 2>/dev/null || true
  codesign --force --deep --sign - --timestamp=none "$APP"
}
signed=0
for attempt in 1 2 3 4; do
  if sign_app; then
    signed=1
    break
  fi
  echo "    signature attempt $attempt hit file-provider metadata; retrying"
  sleep 0.7
done
if [ "$signed" -ne 1 ]; then
  echo "Could not sign the app after 4 attempts." >&2
  exit 1
fi

echo "==> Done"
echo "    App: $APP"
echo "    Text is kept in memory only; no translation data directory is written."
echo
echo "Open with:"
echo "    open \"$APP\""
