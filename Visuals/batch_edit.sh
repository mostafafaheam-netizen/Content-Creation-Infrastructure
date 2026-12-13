#!/usr/bin/env bash
# تجهيز كل الصور لمقاس الفيديو: قص ذكي + تحويل إلى JPG مضغوط.
#
# الاستخدام:
#   bash Visuals/batch_edit.sh assets/raw/ assets/ready/
#
# المتغيرات: VIDEO_WIDTH=1920 VIDEO_HEIGHT=1080
set -euo pipefail

IN_DIR="${1:-assets/raw}"
OUT_DIR="${2:-assets/ready}"
W="${VIDEO_WIDTH:-1920}"
H="${VIDEO_HEIGHT:-1080}"

command -v magick >/dev/null 2>&1 || command -v convert >/dev/null 2>&1 || {
  echo "ImageMagick غير مثبت (magick / convert)" >&2
  exit 1
}

CONVERT="convert"
command -v magick >/dev/null 2>&1 && CONVERT="magick"

[[ -d "$IN_DIR" ]] || { echo "المجلد غير موجود: $IN_DIR" >&2; exit 1; }
mkdir -p "$OUT_DIR"

count=0
for img in "$IN_DIR"/*.{jpg,jpeg,png,webp,JPG,PNG,JPEG}; do
  [[ -f "$img" ]] || continue
  base="$(basename "${img%.*}")"
  "$CONVERT" "$img" \
    -auto-orient \
    -resize "${W}x${H}^" \
    -gravity center \
    -extent "${W}x${H}" \
    -quality 88 \
    "$OUT_DIR/$base.jpg"
  count=$((count + 1))
done

echo "تم تجهيز $count صورة في $OUT_DIR"
