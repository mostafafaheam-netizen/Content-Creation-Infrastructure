#!/usr/bin/env bash
# حرق الترجمة على فيديو موجود.
#
# الاستخدام:
#   bash Video_Automation/add_subtitles.sh in.mp4 subs.srt out.mp4
#
# يستخدم الخط العربي المحلي من assets/fonts (يمكن تغييره بـ SUBS_FONTS_DIR).
set -euo pipefail

IN="${1:-output/final.mp4}"
SRT="${2:-output/subs.srt}"
OUT="${3:-output/final_subtitled.mp4}"

command -v ffmpeg >/dev/null 2>&1 || { echo "FFmpeg غير مثبت" >&2; exit 1; }
[[ -f "$IN" ]]  || { echo "الفيديو غير موجود: $IN" >&2; exit 1; }
[[ -f "$SRT" ]] || { echo "الترجمة غير موجودة: $SRT" >&2; exit 1; }

abs_path() {
  ( cd "$(dirname "$1")" && printf '%s/%s\n' "$(pwd)" "$(basename "$1")" )
}
esc() { printf '%s' "$1" | sed "s/'/\\\\'/g"; }

mkdir -p "$(dirname "$OUT")"

FONTS_DIR="${SUBS_FONTS_DIR:-assets/fonts}"
STYLE="FontSize=22,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,Outline=2,Shadow=0,MarginV=40"

if [[ -d "$FONTS_DIR" ]]; then
  SUBFILTER="subtitles='$(esc "$(abs_path "$SRT")")':fontsdir='$(esc "$(abs_path "$FONTS_DIR")")':force_style='FontName=Noto Naskh Arabic,${STYLE}'"
else
  echo "⚠ مجلد الخطوط غير موجود ($FONTS_DIR) — قد لا تظهر الحروف العربية." >&2
  SUBFILTER="subtitles='$(esc "$SRT")':force_style='${STYLE}'"
fi

ffmpeg -hide_banner -loglevel error -y -i "$IN" \
  -vf "$SUBFILTER" \
  -c:v libx264 -preset medium -crf "${VIDEO_CRF:-23}" \
  -c:a copy -movflags +faststart "$OUT"

echo "✅ تم: $OUT"
