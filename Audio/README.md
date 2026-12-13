# 🔊 Audio — الصوت

## الأدوات
- **Piper** (MIT): نص → كلام، سريع، بدون إنترنت.
- **Kokoro** (Apache-2.0): جودة أعلى.
- **faster-whisper** (MIT): صوت → نص + ترجمة بتوقيتات.
- **FFmpeg** (LGPL/GPL): تنظيف وتحسين الصوت.

## الملفات
| الملف | الوظيفة |
|---|---|
| `tts_local.sh` | تحويل ملف نصي إلى صوت باستخدام Piper. |
| `transcribe.py` | تحويل الصوت إلى نص وملف ترجمة `.srt`. |
| `enhance_audio.sh` | إزالة الضجيج + ضبط مستوى الصوت. |

## الطريقة الأسرع
```bash
# نص → صوت
bash Audio/tts_local.sh my_script.txt output/voice.wav

# صوت → ترجمة
python Audio/transcribe.py output/voice.wav --lang ar

# تنظيف الصوت
bash Audio/enhance_audio.sh output/voice.wav output/voice_clean.wav
```

## توفير الوقت
- أنشئ الصوت **بعد** تثبيت السكريبت نهائياً — أي تعديل في النص يعني إعادة التوليد.
- استخدم `--model small` في `transcribe.py` للتجارب، و`medium` للنسخة النهائية.
- لا تعالج الصوت مرتين: `enhance_audio.sh` يجمع كل التصحيحات في مرور واحد.
