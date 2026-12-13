#!/usr/bin/env bash
# حذف فترات السكوت تلقائياً باستخدام auto-editor (Unlicense).
#
# الاستخدام:
#   bash Video_Automation/cut_silence.sh in.mp4 out.mp4
set -euo pipefail

IN="${1:-output/final.mp4}"
OUT="${2:-output/final_fast.mp4}"

command -v auto-editor >/dev/null 2>&1 || {
  echo "auto-editor غير مثبت. نفّذ:  pip install auto-editor" >&2
  exit 1
}
[[ -f "$IN" ]] || { echo "الملف غير موجود: $IN" >&2; exit 1; }

mkdir -p "$(dirname "$OUT")"
# --edit audio:threshold=0.04 : يعتمد على مستوى الصوت
auto-editor "$IN" --edit "audio:threshold=0.04" -o "$OUT"

echo "✅ تم: $OUT"
