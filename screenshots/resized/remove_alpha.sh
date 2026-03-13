#!/bin/bash
# Elimina el canal alpha i transparències de tots els PNGs de la carpeta actual
# Aplana la transparència amb fons blanc (PNG → JPEG → PNG)
# Necessari per App Store Connect

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMP="/tmp/screenshot_temp.jpg"

count=0
for f in "$SCRIPT_DIR"/*.png; do
    [ -f "$f" ] || continue

    # PNG → JPEG (aplana transparència a blanc) → PNG (sense alpha)
    sips -s format jpeg "$f" --out "$TEMP" > /dev/null 2>&1
    sips -s format png "$TEMP" --out "$f" > /dev/null 2>&1

    echo "✅ $(basename "$f")"
    ((count++))
done

rm -f "$TEMP"
echo ""
echo "✅ Done! Alpha removed from $count files."
