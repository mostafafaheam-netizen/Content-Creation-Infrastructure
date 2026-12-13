#!/usr/bin/env bash
# مسار الصوت فقط: نص → تعليق صوتي + ترجمة.
#
# الاستخدام:
#   bash Workflows/03_voiceover_only.sh script.txt ar
set -euo pipefail
cd "$(dirname "$0")/.."

SCRIPT="${1:-output/voice_script.txt}"
LANG="${2:-ar}"

if command -v python3 >/dev/null 2>&1; then PY=python3
elif command -v python >/dev/null 2>&1; then PY=python
else echo "Python غير مثبت. ثبّت Python 3.10+" >&2; exit 1; fi

mkdir -p output
bash Audio/tts_local.sh "$SCRIPT" output/voice_raw.wav
bash Audio/enhance_audio.sh output/voice_raw.wav output/voice.wav
"$PY" Audio/transcribe.py output/voice.wav --lang "$LANG" --model "${WHISPER_MODEL:-small}"

echo "✅ الصوت: output/voice.wav | الترجمة: output/voice.srt"
