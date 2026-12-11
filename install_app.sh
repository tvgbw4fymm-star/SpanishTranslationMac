#!/bin/bash
# Installs (or updates) the built app in /Applications.
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$PROJECT_ROOT/dist/西语翻译.app"
DST="/Applications/西语翻译.app"

case "$SRC" in
  "$PROJECT_ROOT"/dist/*.app) ;;
  *) echo "Refusing unexpected source path: $SRC" >&2; exit 1 ;;
esac

if [ ! -d "$SRC" ]; then
  echo "Not built yet: $SRC" >&2
  echo "Run ./build_app.sh first." >&2
  exit 1
fi

echo "==> Quit running copy (if any)"
osascript -e 'tell application "西语翻译" to quit' >/dev/null 2>&1 || true
pkill -x XiYuFanYi 2>/dev/null || true
sleep 1

echo "==> Install to $DST"
rm -rf "$DST"
ditto "$SRC" "$DST"

echo "==> Re-sign at destination"
xattr -cr "$DST" 2>/dev/null || true
xattr -d com.apple.FinderInfo "$DST" 2>/dev/null || true
xattr -d 'com.apple.fileprovider.fpfs#P' "$DST" 2>/dev/null || true
codesign --force --deep --sign - --timestamp=none "$DST"

echo "==> Verify"
codesign --verify --deep --strict "$DST"

LSREG=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
"$LSREG" -f "$DST" >/dev/null 2>&1 || true

echo "==> Done"
echo "    App:  $DST"
echo
echo "Open with:"
echo "    open \"$DST\""
