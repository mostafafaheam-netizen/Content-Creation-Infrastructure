# ⚡ البداية السريعة

الهدف: تجهيز جهاز واحد لتنفيذ أي فيديو من البداية للنهاية، بأدوات مجانية.

> كل الأوامر تُنسخ كما هي. لا تحتاج تعديل إلا المسارات.

---

## 1) الأدوات الأساسية (مرة واحدة)

### FFmpeg
- **Windows:** نزّل من [gyan.dev/ffmpeg/builds](https://www.gyan.dev/ffmpeg/builds/) ثم أضف مجلد `bin` إلى `PATH`.
- **Linux:** `sudo apt install ffmpeg`
- **macOS:** `brew install ffmpeg`

تحقق: `ffmpeg -version`

### Python 3.10+
تحقق: `python3 --version` (على ويندوز قد يكون `python --version`)

### الصوت والترجمة
```bash
pip install faster-whisper
pip install piper-tts
```

### الصور
```bash
pip install rembg pillow
# ImageMagick: من موقعه الرسمي أو حزمة النظام
```

### الفيديو بالبايثون
```bash
pip install moviepy
```

### الأفكار والسكريبت (محلي بدون دفع)
1. نزّل [Ollama](https://ollama.com/download) وثبّته.
2. حمّل نموذجاً:
```bash
ollama pull llama3.1:8b
```
3. تحقق: `ollama list`

---

## 2) فحص البيئة

من داخل المستودع:
```bash
bash scripts/check_env.sh
```
سيخبرك أي أداة موجودة وأي أداة ناقصة.

---

## 3) أول فيديو في 4 أوامر

```bash
# 1) صوّت السكريبت
bash Audio/tts_local.sh script.txt voice.wav

# 2) أخرج الترجمة من الصوت
python3 Audio/transcribe.py voice.wav --lang ar

# 3) حوّل الصور إلى فيديو مع الصوت والترجمة
bash Video_Automation/make_video.sh images/ voice.wav subtitles.srt out.mp4
```

أو نفّذ الكل بأمر واحد من مجلد `Workflows/`:
```bash
bash Workflows/01_full_video_pipeline.sh
```

---

## 4) نصائح توفير

- استخدم `faster-whisper` بحجم `small` أو `base` للتجارب، و`medium` للنشر.
- استخدم `piper` للفيديوهات الطويلة (أسرع بكثير من غيره).
- ولّد الصور مرة واحدة واحفظها في `assets/` ولا تعد توليدها.
- شغّل Ollama بنموذج صغير (8B) — لا تحتاج أكبر منه للكتابة.
