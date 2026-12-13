#!/usr/bin/env bash
# فيديو من صور + صوت + ترجمة (FFmpeg فقط).
#
# الاستخدام:
#   bash Video_Automation/make_video.sh <صور/> <صوت> [ترجمة.srt] [ناتج.mp4]
#
# مثال:
#   bash Video_Automation/make_video.sh assets/ready/ output/voice.wav output/subs.srt output/final.mp4
set -euo pipefail

IMAGES_DIR="${1:-assets/ready}"
AUDIO="${2:-output/voice.wav}"
SUBS="${3:-}"
OUT="${4:-output/final.mp4}"

W="${VIDEO_WIDTH:-1920}"
H="${VIDEO_HEIGHT:-1080}"
FPS="${VIDEO_FPS:-30}"
CRF="${VIDEO_CRF:-23}"

command -v ffmpeg >/dev/null 2>&1 || { echo "FFmpeg غير مثبت" >&2; exit 1; }
[[ -d "$IMAGES_DIR" ]] || { echo "مجلد الصور غير موجود: $IMAGES_DIR" >&2; exit 1; }
[[ -f "$AUDIO" ]] || { echo "ملف الصوت غير موجود: $AUDIO" >&2; exit 1; }

command -v ffprobe >/dev/null 2>&1 || { echo "ffprobe غير مثبت (يأتي مع FFmpeg)" >&2; exit 1; }

DURATION=$(ffprobe -v error -show_entries format=duration \
  -of default=noprint_wrappers=1:nokey=1 "$AUDIO")

# 1) جمع الصور في مصفوفة (مرتبة) — يدعم المسافات والمسارات المطلقة
FILES=()
while IFS= read -r f; do
  FILES+=("$f")
done < <(find "$IMAGES_DIR" -maxdepth 1 -type f \
  \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) | sort)

COUNT=${#FILES[@]}
[[ "$COUNT" -gt 0 ]] || { echo "لا توجد صور في $IMAGES_DIR" >&2; exit 1; }

# مدة كل صورة = المدة الكلية ÷ عدد الصور
PER=$(awk -v d="$DURATION" -v c="$COUNT" 'BEGIN{printf "%.3f", d/c}')
echo "الصور: $COUNT | الصوت: ${DURATION}s | مدة الصورة: ${PER}s"

mkdir -p "$(dirname "$OUT")" output/tmp

# 2) ملف قائمة الصور لـ FFmpeg (مسار مطلق لكل صورة)
abs_path() {
  ( cd "$(dirname "$1")" && printf '%s/%s\n' "$(pwd)" "$(basename "$1")" )
}

LIST="output/tmp/images.txt"
: > "$LIST"
for f in "${FILES[@]}"; do
  printf "file '%s'\nduration %s\n" "$(abs_path "$f")" "$PER" >> "$LIST"
done
# آخر صورة تُكرَّر مرة أخيرة بلا مدة (شرط concat demuxer)
printf "file '%s'\n" "$(abs_path "${FILES[$((COUNT - 1))]}")" >> "$LIST"

BASE="output/tmp/base.mp4"
ffmpeg -hide_banner -loglevel error -y \
  -f concat -safe 0 -i "$LIST" \
  -vf "scale=${W}:${H}:force_original_aspect_ratio=increase,crop=${W}:${H},fps=${FPS},format=yuv420p" \
  -c:v libx264 -preset medium -crf "$CRF" "$BASE"

# 3) دمج الصوت + الترجمة إن وُجدت
if [[ -n "$SUBS" && -f "$SUBS" ]]; then
  ESC=$(printf '%s' "$SUBS" | sed "s/'/\\\\'/g")
  # خط عربي محلي إن وُجد — يمنع ظهور مربعات فارغة بدل الحروف
  FONTS_DIR="${SUBS_FONTS_DIR:-assets/fonts}"
  [[ -d "$FONTS_DIR" ]] && FONTS_DIR=$(abs_path "$FONTS_DIR")
  if [[ -d "$FONTS_DIR" ]]; then
    FESC=$(printf '%s' "$FONTS_DIR" | sed "s/'/\\\\'/g")
    STYLE="FontName=Noto Naskh Arabic,FontSize=22,Outline=2,MarginV=40"
    SUBFILTER="subtitles='${ESC}':fontsdir='${FESC}':force_style='${STYLE}'"
  else
    echo "⚠ مجلد الخطوط غير موجود ($FONTS_DIR) — قد لا تظهر الحروف العربية." >&2
    SUBFILTER="subtitles='${ESC}':force_style='FontSize=22,Outline=2,MarginV=40'"
  fi
  ffmpeg -hide_banner -loglevel error -y \
    -i "$BASE" -i "$AUDIO" \
    -vf "$SUBFILTER" \
    -c:v libx264 -preset medium -crf "$CRF" -c:a aac -b:a 192k \
    -ar 48000 -shortest -movflags +faststart "$OUT"
else
  ffmpeg -hide_banner -loglevel error -y \
    -i "$BASE" -i "$AUDIO" \
    -c:v copy -c:a aac -b:a 192k -ar 48000 -shortest -movflags +faststart "$OUT"
fi

rm -f "$BASE" "$LIST"
echo "✅ الفيديو جاهز: $OUT"
