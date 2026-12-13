# 🛠️ تثبيت الأدوات على جهازك

الهدف: تجهيز جهازك مرة واحدة، ثم تشغيل أي فيديو بأمر واحد.
كل الأدوات مجانية. لا تحتاج بطاقة بنكية.

---

## 1) FFmpeg — محرك الفيديو

**Windows**
1. افتح [gyan.dev/ffmpeg/builds](https://www.gyan.dev/ffmpeg/builds/).
2. نزّل `ffmpeg-release-essentials.zip` وفكّ الضغط في `C:\ffmpeg`.
3. اضغط زر **Start** واكتب `Environment Variables` واختر **Edit the system environment variables**.
4. اضغط **Environment Variables** ثم في **Path** اضغط **Edit** ثم **New**.
5. اكتب: `C:\ffmpeg\bin` ثم **OK** في كل النوافذ.
6. افتح `PowerShell` واكتب: `ffmpeg -version`. يجب أن تظهر نسخة.

**macOS**
```bash
brew install ffmpeg
```

**Linux (Ubuntu / Debian)**
```bash
sudo apt update && sudo apt install -y ffmpeg
```

---

## 2) Python 3.10 أو أحدث

**Windows:** نزّل من [python.org/downloads](https://www.python.org/downloads/) وشغّل الملف.
**مهم:** في أول شاشة، علّم المربع `Add python.exe to PATH` قبل الضغط على `Install Now`.

**macOS:** `brew install python`
**Linux:** `sudo apt install -y python3 python3-pip python3-venv`

تحقق:
```bash
python3 --version
```
على ويندوز قد يكون الأمر `python --version`.

> على لينكس قد يرفض pip التثبيت بسبب "externally-managed". الحل: أضف `--user` في نهاية أمر pip.

---

## 3) Ollama — يكتب لك السكريبت

**Windows**
1. افتح [ollama.com/download](https://ollama.com/download).
2. نزّل `OllamaSetup.exe` وشغّله، ثم اضغط `Install`.
3. بعد التثبيت يعمل Ollama في الخلفية. ابحث عنه في شريط المهام.

**macOS**
1. من نفس الصفحة نزّل نسخة macOS، أو: `brew install ollama`
2. افتح تطبيق Ollama مرة واحدة.

**Linux**
```bash
curl -fsSL https://ollama.com/install.sh | sh
ollama serve
```

**نزّل نموذجاً (مرة واحدة):**
```bash
ollama pull qwen2.5:3b
```
- `qwen2.5:3b` = حجم 2 جيجابايت تقريباً، سريع، عربي جيد. **ابدأ به.**
- `llama3.1:8b` = حجم 4.7 جيجابايت تقريباً، أفضل قليلاً، يحتاج جهازاً أقوى.

تحقق:
```bash
ollama list
```

---

## 4) Piper — يحوّل النص إلى صوت

```bash
pip install piper-tts
```

نزّل الصوت العربي (مرة واحدة، 61 ميجابايت):
```bash
python3 -m piper_tts.download_voices ar_JO-kareem-medium --data-dir models/piper
```

تحقق: يجب أن تجد `models/piper/ar_JO-kareem-medium.onnx`.

> `Audio/tts_local.sh` ينزّل النموذج تلقائياً إن لم يكن موجوداً، فلا تقلق.

---

## 5) faster-whisper — يحوّل الصوت إلى ترجمة

```bash
pip install faster-whisper
```

لا تحتاج تنزيل النموذج يدوياً. ينزل تلقائياً في أول تشغيل.

---

## 6) الإضافات (اختيارية)

```bash
pip install pillow rembg    # إزالة خلفية الصور
pip install moviepy         # عناوين متحركة
pip install auto-editor     # حذف السكتات
```

---

## 7) الفحص الأول

من داخل مجلد المستودع:
```bash
bash scripts/check_env.sh
```

ثم شغّل أول فيديو:
```bash
bash Workflows/01_full_video_pipeline.sh "أخطاء تجعل الفيديو يفشل" 6 45
```

الناتج: `output/final.mp4`

---

## إذا ظهر خطأ

| الرسالة | المعنى | الحل |
|---|---|---|
| `ffmpeg: command not found` | FFmpeg غير مثبت أو غير مضاف إلى PATH | أعد خطوة 1 |
| `تعذّر الوصول إلى Ollama` | خدمة Ollama متوقفة | افتح تطبيق Ollama أو نفّذ `ollama serve` |
| `Piper غير مثبت` | حزمة الصوت ناقصة | `pip install piper-tts` |
| `نموذج الصوت غير موجود` | لم يُنزّل الصوت | السكربت ينزّله تلقائياً عند إعادة المحاولة |
| `metadata_errors` من faster-whisper | تعارض مكتبة `av` | حدّث: `pip install -U faster-whisper` |
| حروف الترجمة تظهر مربعات | لا يوجد خط عربي | تأكد أن `assets/fonts/` موجود |
