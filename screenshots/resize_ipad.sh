#!/bin/bash
# Redimensiona screenshots a les mides d'iPad requerides per App Store
# Ús: posa els screenshots originals a Screenshots/ i executa aquest script

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_DIR="$SCRIPT_DIR/resized"

mkdir -p "$OUTPUT_DIR"

SIZES=(
    "ipad_13_2064x2752   2064 2752"
    "ipad_12.9_2048x2732 2048 2732"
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
echo "✅ Done! iPad screenshots saved to: $OUTPUT_DIR"
