#!/usr/bin/env bash
# تحسين جودة الصوت بأمر واحد (FFmpeg): إزالة ضجيج + ضبط مستوى + مونو نظيف.
#
# الاستخدام:
#   bash Audio/enhance_audio.sh in.wav out.wav
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "الاستخدام: bash Audio/enhance_audio.sh <in> <out>" >&2
  exit 1
fi

IN="$1"
OUT="$2"
SR="${AUDIO_SAMPLE_RATE:-48000}"

command -v ffmpeg >/dev/null 2>&1 || { echo "FFmpeg غير مثبت" >&2; exit 1; }
[[ -f "$IN" ]] || { echo "الملف غير موجود: $IN" >&2; exit 1; }

mkdir -p "$(dirname "$OUT")"

# afftdn  : تقليل الضجيج الثابت
# highpass/lowpass : حذف الترددات غير المفيدة للصوت البشري
# loudnorm: مستوى صوت ثابت مناسب للنشر
ffmpeg -hide_banner -loglevel error -y -i "$IN" \
  -af "highpass=f=80,lowpass=f=12000,afftdn=nf=-25,loudnorm=I=-16:TP=-1.5:LRA=11" \
  -ar "$SR" -ac 1 -c:a pcm_s16le "$OUT"

echo "تم: $OUT"
