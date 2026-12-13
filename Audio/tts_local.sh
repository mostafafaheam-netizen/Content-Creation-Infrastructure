#!/usr/bin/env bash
# نص → كلام باستخدام Piper (مجاني وبدون إنترنت بعد تنزيل النموذج).
#
# الاستخدام:
#   bash Audio/tts_local.sh script.txt out.wav [voice.onnx]
#
# التثبيت (مرة واحدة):
#   pip install piper-tts
#
# إن لم يكن النموذج موجوداً، ينزّله السكربت تلقائياً (مرة واحدة فقط، 61 ميجابايت).
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "الاستخدام: bash Audio/tts_local.sh <script.txt> <out.wav> [voice.onnx]" >&2
  exit 1
fi

INPUT="$1"
OUTPUT="$2"
VOICE_NAME="${PIPER_VOICE:-ar_JO-kareem-medium}"
MODEL_DIR="${MODEL_DIR:-./models}/piper"
VOICE="${3:-$MODEL_DIR/$VOICE_NAME.onnx}"

# 1) إيجاد أمر Piper: piper-tts أو piper أو بايثون
if command -v piper-tts >/dev/null 2>&1; then PIPER=(piper-tts)
elif command -v piper >/dev/null 2>&1; then PIPER=(piper)
elif command -v python3 >/dev/null 2>&1 && python3 -c "import piper_tts" >/dev/null 2>&1; then PIPER=(python3 -m piper_tts)
else
  echo "Piper غير مثبت. نفّذ:  pip install piper-tts" >&2
  exit 1
fi

[[ -f "$INPUT" ]] || { echo "الملف غير موجود: $INPUT" >&2; exit 1; }
[[ -s "$INPUT" ]] || { echo "الملف فارغ: $INPUT" >&2; exit 1; }

# 2) تنزيل النموذج تلقائياً عند الحاجة
if [[ ! -f "$VOICE" ]]; then
  echo "... نموذج الصوت غير موجود، جاري تنزيله: $VOICE_NAME"
  mkdir -p "$MODEL_DIR"
  if command -v python3 >/dev/null 2>&1; then
    python3 -m piper_tts.download_voices "$VOICE_NAME" --data-dir "$MODEL_DIR"
  else
    echo "نزّل النموذج يدوياً من: https://huggingface.co/rhasspy/piper-voices" >&2
    exit 1
  fi
fi

[[ -f "$VOICE" ]] || { echo "نموذج الصوت غير موجود: $VOICE" >&2; exit 1; }

mkdir -p "$(dirname "$OUTPUT")"

# 3) التحويل — Piper يقرأ النص من المدخل القياسي
"${PIPER[@]}" -m "$VOICE" -f "$OUTPUT" < "$INPUT"

echo "✅ الصوت جاهز: $OUTPUT"
