#!/usr/bin/env bash
# نص → كلام باستخدام Piper (MIT) — مجاني وبدون إنترنت بعد تنزيل النموذج.
#
# الاستخدام:
#   bash Audio/tts_local.sh script.txt out.wav [voice_model.onnx]
#
# تنزيل نموذج صوتي عربي (مرة واحدة) من مستودع piper-voices:
#   https://huggingface.co/rhasspy/piper-voices
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "الاستخدام: bash Audio/tts_local.sh <script.txt> <out.wav> [voice.onnx]" >&2
  exit 1
fi

INPUT="$1"
OUTPUT="$2"
VOICE="${3:-${MODEL_DIR:-./models}/piper/ar_JO-kareem-medium.onnx}"

command -v piper >/dev/null 2>&1 || {
  echo "Piper غير مثبت. نفّذ:  pip install piper-tts" >&2
  exit 1
}

[[ -f "$INPUT" ]] || { echo "الملف غير موجود: $INPUT" >&2; exit 1; }
[[ -f "$VOICE" ]] || { echo "نموذج الصوت غير موجود: $VOICE" >&2; exit 1; }

mkdir -p "$(dirname "$OUTPUT")"

# Piper يقرأ من stdin ويكتب wav إلى الملف
piper --model "$VOICE" --output_file "$OUTPUT" < "$INPUT"

echo "تم إنشاء الصوت: $OUTPUT"
