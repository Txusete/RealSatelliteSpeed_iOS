#!/bin/bash
# Redimensiona screenshots a les mides d'iPhone requerides per App Store
# Ús: posa els screenshots originals a Screenshots/ i executa aquest script

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_DIR="$SCRIPT_DIR/resized"

mkdir -p "$OUTPUT_DIR"

SIZES=(
    "iphone_6.9_1320x2868  1320 2868"
    "iphone_6.7_1284x2778  1284 2778"
    "iphone_6.5_1242x2688  1242 2688"
)

for INPUT_FILE in "$SCRIPT_DIR"/*.png; do
    [ -f "$INPUT_FILE" ] || continue
    FILENAME=$(basename "$INPUT_FILE" .png)

    echo "📸 Processing: $FILENAME.png"

    for SIZE_ENTRY in "${SIZES[@]}"; do
        NAME=$(echo "$SIZE_ENTRY" | awk '{print $1}')
        WIDTH=$(echo "$SIZE_ENTRY" | awk '{print $2}')
        HEIGHT=$(echo "$SIZE_ENTRY" | awk '{print $3}')

        OUTPUT_FILE="$OUTPUT_DIR/${FILENAME}_${NAME}.png"
        sips -z "$HEIGHT" "$WIDTH" "$INPUT_FILE" --out "$OUTPUT_FILE" > /dev/null 2>&1
        echo "   ✅ ${NAME} → ${WIDTH}×${HEIGHT}px"
    done
done

echo ""
echo "✅ Done! iPhone screenshots saved to: $OUTPUT_DIR"
