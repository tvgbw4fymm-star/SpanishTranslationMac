#!/bin/bash
# Replaces the app icon, then rebuilds and reinstalls the app.
#
# Usage:
#   ./set_icon.sh /path/to/sticker.png            # sticker on the indigo plate
#   ./set_icon.sh /path/to/sticker.png --raw      # transparent sticker only
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="${1:-}"
PLATE="--plate"
if [ "${2:-}" = "--raw" ]; then
  PLATE=""
fi

if [ -z "$SRC" ] || [ ! -f "$SRC" ]; then
  echo "Usage: ./set_icon.sh <png> [--raw]" >&2
  exit 1
fi

echo "==> Compose icon"
cp "$SRC" "$PROJECT_ROOT/build-support/source-icon.png"
python3 "$PROJECT_ROOT/tools/make_icon.py" \
  "$PROJECT_ROOT/build-support/source-icon.png" \
  "$PROJECT_ROOT/build-support/AppIcon-1024.png" \
  $PLATE

echo "==> Build icns"
ICONSET="$PROJECT_ROOT/build-support/AppIcon.iconset"
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z "$s" "$s" "$PROJECT_ROOT/build-support/AppIcon-1024.png" \
    --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  d=$((s * 2))
  sips -z "$d" "$d" "$PROJECT_ROOT/build-support/AppIcon-1024.png" \
    --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$PROJECT_ROOT/build-support/AppIcon.icns"

echo "==> Rebuild and install"
"$PROJECT_ROOT/build_app.sh"
"$PROJECT_ROOT/install_app.sh"

echo "==> Icon replaced with: $SRC"
