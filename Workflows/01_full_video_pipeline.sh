#!/usr/bin/env bash
# قالب كامل: فكرة → سكريبت → صوت → ترجمة → فيديو.
#
# الاستخدام:
#   bash Workflows/01_full_video_pipeline.sh "فكرة الفيديو" [عدد المشاهد] [المدة بالثواني]
set -euo pipefail
cd "$(dirname "$0")/.."

TOPIC="${1:-موضوع تجريبي}"
SCENES="${2:-6}"
SECONDS_TOTAL="${3:-60}"

# بايثون قد يُسمّى python3 على لينكس وpython على ويندوز
if command -v python3 >/dev/null 2>&1; then PY=python3
elif command -v python >/dev/null 2>&1; then PY=python
else echo "Python غير مثبت. ثبّت Python 3.10+" >&2; exit 1; fi

mkdir -p output assets/ready

echo "▶ 1/5 توليد السكريبت"
"$PY" Scripts/idea_to_script.py "$TOPIC" --scenes "$SCENES" --seconds "$SECONDS_TOTAL" \
  --out output/script.md

echo "▶ 2/5 توليد الصوت"
# نظّف السكريبت من علامات Markdown قبل تحويله إلى كلام
grep -v '^#' output/script.md | grep -v '^\s*$' > output/voice_script.txt
bash Audio/tts_local.sh output/voice_script.txt output/voice_raw.wav

echo "▶ 3/5 تحسين الصوت"
bash Audio/enhance_audio.sh output/voice_raw.wav output/voice.wav

echo "▶ 4/5 توليد الترجمة"
"$PY" Audio/transcribe.py output/voice.wav --lang ar --model "${WHISPER_MODEL:-small}"

echo "▶ 5/5 تجميع الفيديو"
if ! compgen -G "assets/ready/*.jpg" > /dev/null && ! compgen -G "assets/ready/*.png" > /dev/null; then
  echo "⚠ لا توجد صور في assets/ready — أضف صوراً ثم أعد خطوة 5 فقط."
  exit 0
fi
bash Video_Automation/make_video.sh assets/ready/ output/voice.wav output/voice.srt output/final.mp4

echo "✅ الناتج النهائي: output/final.mp4"
