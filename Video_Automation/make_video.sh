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

DURATION=$(ffprobe -v error -show_entries format=duration \
  -of default=noprint_wrappers=1:nokey=1 "$AUDIO")
COUNT=$(find "$IMAGES_DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.jpeg' \) | wc -l)
[[ "$COUNT" -gt 0 ]] || { echo "لا توجد صور في $IMAGES_DIR" >&2; exit 1; }

# مدة كل صورة = المدة الكلية ÷ عدد الصور
PER=$(awk -v d="$DURATION" -v c="$COUNT" 'BEGIN{printf "%.3f", d/c}')
echo "الصور: $COUNT | الصوت: ${DURATION}s | مدة الصورة: ${PER}s"

mkdir -p "$(dirname "$OUT")" output/tmp

# 1) قائمة الصور (مرتبة)
LIST="output/tmp/images.txt"
: > "$LIST"
find "$IMAGES_DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.jpeg' \) \
  | sort | while read -r f; do
      echo "file '$PWD/$f'" >> "$LIST"
      echo "duration $PER" >> "$LIST"
    done
echo "file '$PWD/$(find "$IMAGES_DIR" -maxdepth 1 -type f -iname '*.jpg' -o -iname '*.png' -o -iname '*.jpeg' | sort | tail -n 1)'" >> "$LIST"

BASE="output/tmp/base.mp4"
ffmpeg -hide_banner -loglevel error -y \
  -f concat -safe 0 -i "$LIST" \
  -vf "scale=${W}:${H}:force_original_aspect_ratio=increase,crop=${W}:${H},fps=${FPS},format=yuv420p" \
  -c:v libx264 -preset medium -crf "$CRF" "$BASE"

# 2) دمج الصوت + الترجمة إن وُجدت
if [[ -n "$SUBS" && -f "$SUBS" ]]; then
  ESC=$(printf '%s' "$SUBS" | sed "s/'/\\\\'/g")
  ffmpeg -hide_banner -loglevel error -y \
    -i "$BASE" -i "$AUDIO" \
    -vf "subtitles='${ESC}':force_style='FontSize=22,Outline=2,MarginV=40'" \
    -c:v libx264 -preset medium -crf "$CRF" -c:a aac -b:a 192k \
    -ar 48000 -shortest -movflags +faststart "$OUT"
else
  ffmpeg -hide_banner -loglevel error -y \
    -i "$BASE" -i "$AUDIO" \
    -c:v copy -c:a aac -b:a 192k -ar 48000 -shortest -movflags +faststart "$OUT"
fi

rm -f "$BASE" "$LIST"
echo "✅ الفيديو جاهز: $OUT"
