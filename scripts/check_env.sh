#!/usr/bin/env bash
# فحص البيئة: يخبرك أي أداة موجودة وأي أداة ناقصة. لا يثبت شيئاً.
set -uo pipefail

ok()   { printf "  \033[32m✔\033[0m %s\n" "$1"; }
miss() { printf "  \033[31m✘\033[0m %s  → %s\n" "$1" "$2"; }

check() {
  local name="$1" hint="$2"
  if command -v "$name" >/dev/null 2>&1; then ok "$name"; else miss "$name" "$hint"; fi
}

echo "== أدوات النظام =="
check ffmpeg   "ثبّت FFmpeg وأضفه إلى PATH"
check ffprobe  "يأتي مع FFmpeg"
if command -v python3 >/dev/null 2>&1; then ok "python3"; else check python "ثبّت Python 3.10+"; fi
check git      "ثبّت Git"
check magick   "ثبّت ImageMagick (أو convert)"
check ollama   "نزّل Ollama من ollama.com"

echo "== حزم بايثون =="
PY=python3
command -v python3 >/dev/null 2>&1 || { PY=python; command -v python >/dev/null 2>&1 || PY=""; }

if [[ -n "$PY" ]]; then
  for pair in "faster_whisper:faster-whisper" "rembg:rembg" "moviepy:moviepy" "PIL:pillow"; do
    pkg="${pair%%:*}"; pipname="${pair##*:}"
    if "$PY" -c "import $pkg" >/dev/null 2>&1; then ok "$pkg"; else miss "$pkg" "pip install $pipname"; fi
  done
else
  miss "حزم بايثون" "ثبّت Python أولاً"
fi

echo "== Piper =="
if command -v piper >/dev/null 2>&1; then ok "piper"; else miss "piper" "pip install piper-tts"; fi

echo
echo "انتهى الفحص. ثبّت فقط ما ظهر بعلامة ✘."
