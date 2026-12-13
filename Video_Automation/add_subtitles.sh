#!/usr/bin/env bash
# حرق الترجمة على فيديو موجود.
#
# الاستخدام:
#   bash Video_Automation/add_subtitles.sh in.mp4 subs.srt out.mp4
set -euo pipefail

IN="${1:-output/final.mp4}"
SRT="${2:-output/subs.srt}"
OUT="${3:-output/final_subtitled.mp4}"

command -v ffmpeg >/dev/null 2>&1 || { echo "FFmpeg غير مثبت" >&2; exit 1; }
[[ -f "$IN" ]]  || { echo "الفيديو غير موجود: $IN" >&2; exit 1; }
[[ -f "$SRT" ]] || { echo "الترجمة غير موجودة: $SRT" >&2; exit 1; }

ESC=$(printf '%s' "$SRT" | sed "s/'/\\\\'/g")
mkdir -p "$(dirname "$OUT")"

ffmpeg -hide_banner -loglevel error -y -i "$IN" \
  -vf "subtitles='${ESC}':force_style='FontSize=22,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,Outline=2,Shadow=0,MarginV=40'" \
  -c:v libx264 -preset medium -crf "${VIDEO_CRF:-23}" \
  -c:a copy -movflags +faststart "$OUT"

echo "✅ تم: $OUT"
