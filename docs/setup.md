# 🛠️ تثبيت الأدوات على جهازك

الهدف: تجهيز جهازك مرة واحدة، ثم تشغيل أي فيديو بأمر واحد.
كل الأدوات مجانية. لا تحتاج بطاقة بنكية.

> **قبل أن تبدأ:** القوالب موجودة بنسختين. نسخة `.sh` للينكس وماك، ونسخة `.ps1` لويندوز.
> تفاصيل التشغيل على ويندوز في [القسم 8](#8-تشغيل-القوالب-على-ويندوز-بدون-bash).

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

### الفرق بين `python` و`python3`

الاسمان يشيران إلى **نفس البرنامج**. الفرق في نظام التشغيل فقط:

| النظام | الأمر المستخدم عادة | السبب |
|---|---|---|
| ويندوز | `python` | المثبّت يضيف `python.exe` إلى PATH |
| لينكس | `python3` | بعض التوزيعات تحتفظ باسم `python` لنسخة قديمة (Python 2) |
| ماك | `python3` | النظام يحجز `python` لنسخته الخاصة |

قواعد بسيطة:
- على ويندوز: استخدم `python` في كل الأوامر. مثال: `python --version`.
- على لينكس وماك: استخدم `python3`. مثال: `python3 --version`.
- إذا كتبت `python3` على ويندوز وظهر `python3 is not recognized`، استخدم `python`.
- إذا فتح ويندوز صفحة متجر Microsoft بدل تشغيل بايثون، فبايثون غير مثبت فعلاً — أعد التثبيت وعلّم `Add python.exe to PATH`.

> **لا تحتاج أن تختار:** ملفات `.ps1` و`.sh` وملفات `.py` في هذا المستودع تكتشف الأمر الصحيح تلقائياً.
> اكتب في القالب ما يناسب جهازك فقط عند التنفيذ اليدوي.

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
```
ollama pull qwen2.5:3b
```
- `qwen2.5:3b` = حجم 2 جيجابايت تقريباً، سريع، عربي جيد. **ابدأ به.**
- `llama3.1:8b` = حجم 4.7 جيجابايت تقريباً، أفضل قليلاً، يحتاج جهازاً أقوى.

تحقق:
```
ollama list
```

> قالب `01_full_video_pipeline` يستخدم `llama3.1:8b` افتراضياً. إذا نزّلت `qwen2.5:3b` فقط، عيّن اسمه قبل التشغيل:
> ```
> set OLLAMA_MODEL=qwen2.5:3b
> ```
> ملف `.cmd` يفحص النموذج المطلوب قبل البدء ويخبرك إن كان ناقصاً.

---

## 4) Piper — يحوّل النص إلى صوت

```
pip install piper-tts
```

نزّل الصوت العربي (مرة واحدة، 61 ميجابايت):
```
python -m piper_tts.download_voices ar_JO-kareem-medium --data-dir models/piper
```
(على لينكس وماك استبدل `python` بـ `python3`.)

تحقق: يجب أن تجد `models/piper/ar_JO-kareem-medium.onnx`.

> `Audio/tts_local.sh` و`Audio/tts_local.ps1` ينزّلان النموذج تلقائياً إن لم يكن موجوداً، فلا تقلق.

---

## 5) faster-whisper — يحوّل الصوت إلى ترجمة

```
pip install faster-whisper
```

لا تحتاج تنزيل النموذج يدوياً. ينزل تلقائياً في أول تشغيل.

---

## 6) الإضافات (اختيارية)

```
pip install pillow rembg    # إزالة خلفية الصور
pip install moviepy         # عناوين متحركة
pip install auto-editor     # حذف السكتات
```

---

## 7) الفحص الأول

من داخل مجلد المستودع:

**ويندوز (PowerShell)**
```powershell
.\scripts\check_env.ps1
```

**لينكس / ماك**
```bash
bash scripts/check_env.sh
```

---

## 8) تشغيل القوالب على ويندوز بدون bash

لا تحتاج تثبيت bash. كل قالب له نسخة PowerShell، وبجانبها ملف `.cmd` صغير.

عندك طريقتان:

| الطريقة | تحتاج أمر `Set-ExecutionPolicy`؟ | تحتاج كتابة `\`؟ |
|---|---|---|
| **نقرة مزدوجة على ملف `.cmd`** (الأسهل) | لا | لا |
| كتابة اسم ملف `.ps1` في PowerShell | نعم، مرة واحدة | نعم |

### الطريقة الأسهل: ملفات .cmd (نقرة مزدوجة أو الاسم فقط)

كل قالب `.ps1` بجانبه ملف `.cmd` بنفس الاسم. هذا الملف يشغّل القالب بدلاً منك ويضبط الإعدادات المطلوبة.

**أ) بنقرة مزدوجة**
1. افتح مجلد المستودع في **File Explorer**.
2. ادخل المجلد المطلوب، مثل `Workflows`.
3. اضغط نقرتين على الملف، مثل `01_full_video_pipeline.cmd`.
4. تفتح نافذة سوداء.
5. قبل أي شيء، يفحص الملف الأدوات المثبتة على جهازك. إذا كان كل شيء موجوداً ترى:
   ```
   كل الأدوات المطلوبة موجودة.
   ```
   وإذا كانت أداة ناقصة، لا يبدأ العمل ويعرض قائمة بما يجب تثبيته:
   ```
   !! لا يمكن البدء — أدوات ناقصة:

     - faster-whisper
         نفّذ: pip install faster-whisper (docs\setup.md القسم 5)
   ```
6. في قالب `01_full_video_pipeline` يسألك الموضوع:
   ```
   ما موضوع الفيديو؟
   اكتب الموضوع ثم اضغط Enter  (أو اضغط Enter فقط للموضوع التجريبي):
   ```
   اكتب موضوعك ثم `Enter`. أو اضغط `Enter` فقط ليعمل بموضوع تجريبي للتجربة الأولى.
7. تبدأ المراحل الخمس. **لا تغلق النافذة.**
8. في النهاية ترى `انتهى التشغيل. اضغط أي زر لإغلاق النافذة.` — اضغط أي زر بعد أن تقرأ الرسائل.

**ب) بالاسم فقط، بدون `\` وبدون مسار**
1. افتح مجلد المستودع في **File Explorer**.
2. اضغط على شريط العنوان في الأعلى (حيث المسار)، واكتب `cmd` ثم `Enter`.
3. اكتب اسم الملف فقط:
   ```
   01_full_video_pipeline
   ```
4. تقبل النافذة أيضاً معاملات إضافية على نفس السطر:
   ```
   01_full_video_pipeline -Topic "أخطاء تجعل الفيديو يفشل" -Scenes 6 -Seconds 45
   ```

> في هذه الطريقة لا تحتاج `Set-ExecutionPolicy`، ولا `.\`، ولا كتابة `.ps1`. ملف `.cmd` يمرّر الأمر إلى PowerShell ويسمح بتشغيل القالب لهذه المرة فقط.

**جدول ملفات .cmd**

| الملف | ماذا يفعل | معاملات اختيارية |
|---|---|---|
| `Workflows\01_full_video_pipeline.cmd` | الفيديو الكامل: سكريبت + صوت + ترجمة + فيديو | `-Topic "فكرتك" -Scenes 6 -Seconds 45` |
| `Workflows\02_short_from_images.cmd` | فيديو قصير 9:16 من `assets\ready` | `-ImagesDir` و`-Audio` |
| `Workflows\03_voiceover_only.cmd` | صوت وترجمة فقط | `-ScriptFile` و`-Lang` |
| `Video_Automation\make_video.cmd` | فيديو من صور وصوت وترجمة | `-ImagesDir -Audio -Subs -Out` |
| `Video_Automation\add_subtitles.cmd` | حرق ترجمة على فيديو موجود | `-In -SrtFile -Out` |
| `Audio\tts_local.cmd` | نص إلى كلام | `-InputFile -OutFile` (إلزاميان) |
| `Audio\enhance_audio.cmd` | تحسين الصوت | `-In -OutFile` (إلزاميان) |
| `scripts\check_env.cmd` | فحص شامل لكل الأدوات المثبتة | لا شيء |

هناك أيضاً `scripts\preflight.cmd`. لا تشغّله بنفسك: كل ملف `.cmd` يناديه تلقائياً قبل البدء.

ملاحظات على ملفات `.cmd`:
- **فحص الأدوات قبل البدء:** كل ملف `.cmd` عدا `check_env.cmd` يفحص الأدوات التي يحتاجها أولاً (`ffmpeg`، `python`، `piper`، `faster-whisper`، `ollama` والنموذج). إذا كانت أداة ناقصة، يعرض رسالة عربية بما يجب تثبيته، ولا يبدأ العمل. هكذا لا يفشل التشغيل في منتصف الطريق.
- لتشغيل الفحص وحده: انقر مرتين على `scripts\check_env.cmd`.
- إذا نقرت مرتين على `01_full_video_pipeline.cmd`، يسألك عن موضوع الفيديو أولاً. اضغط `Enter` فقط لاستخدام الموضوع التجريبي (`موضوع تجريبي`).
- إذا كتبت موضوعاً، يبدأ القالب بهذا الموضوع مباشرة.
- إذا نقرت مرتين على قالب آخر بدون معاملات، يعمل بقيمه الافتراضية.
- لتشغيل قالب يحتاج ملفات (`tts_local` مثلاً) لا تنقر مرتين فقط. اكتب الأمر مع المعاملات كما في الجدول.
- النافذة تبقى مفتوحة في نهاية التشغيل عند النقر المزدوج حتى تقرأ الرسائل.

### الطريقة الثانية: كتابة اسم ملف .ps1 في PowerShell

1. افتح مجلد المستودع في **File Explorer**.
2. اضغط بزر الفأرة الأيمن على مساحة فارغة داخل المجلد.
3. اختر **Open in Terminal** (أو **Open PowerShell window here**).
4. نفّذ الأوامر أدناه.

#### اسمح بتشغيل السكربتات (مرة واحدة فقط)
ويندوز يمنع ملفات `.ps1` افتراضياً. نفّذ هذا الأمر مرة واحدة:
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```
اكتب `Y` ثم `Enter` إذا سألك. هذا يسمح بتشغيل السكربتات المحلية فقط.

#### أول فيديو
```powershell
.\Workflows\01_full_video_pipeline.ps1 -Topic "أخطاء تجعل الفيديو يفشل" -Scenes 6 -Seconds 45
```
الناتج: `output\final.mp4`

#### جدول القوالب (نسخة PowerShell)

| ما تريده | ويندوز (PowerShell) | لينكس / ماك (bash) |
|---|---|---|
| فيديو كامل | `.\Workflows\01_full_video_pipeline.ps1 -Topic "فكرتك" -Scenes 6 -Seconds 45` | `bash Workflows/01_full_video_pipeline.sh "فكرتك" 6 45` |
| فيديو قصير 9:16 | `.\Workflows\02_short_from_images.ps1` | `bash Workflows/02_short_from_images.sh` |
| صوت وترجمة فقط | `.\Workflows\03_voiceover_only.ps1` | `bash Workflows/03_voiceover_only.sh` |
| فيديو من صور وصوت | `.\Video_Automation\make_video.ps1 -ImagesDir assets\ready -Audio output\voice.wav -Subs output\voice.srt -Out output\final.mp4` | `bash Video_Automation/make_video.sh ...` |
| حرق ترجمة على فيديو | `.\Video_Automation\add_subtitles.ps1 -In output\final.mp4 -SrtFile output\voice.srt -Out output\out.mp4` | `bash Video_Automation/add_subtitles.sh ...` |
| نص إلى كلام | `.\Audio\tts_local.ps1 -InputFile output\voice_script.txt -OutFile output\voice.wav` | `bash Audio/tts_local.sh ...` |
| تحسين صوت | `.\Audio\enhance_audio.ps1 -In output\voice_raw.wav -OutFile output\voice.wav` | `bash Audio/enhance_audio.sh ...` |
| فحص البيئة | `.\scripts\check_env.ps1` | `bash scripts/check_env.sh` |

### ملاحظات ويندوز
- **الإكمال التلقائي:** اكتب `.\W` واضغط `Tab` ليُكمل PowerShell الاسم.
- **مسار فيه مسافات:** ضع المسار بين علامتي تنصيص: `-ImagesDir "C:\My Videos"`.
- **مقاس الفيديو:** غيّره بأمرين قبل التشغيل:
  ```powershell
  $env:VIDEO_WIDTH="1080"; $env:VIDEO_HEIGHT="1920"
  ```
- **جودة الترجمة:** غيّر النموذج بأمر واحد:
  ```powershell
  $env:WHISPER_MODEL="small"
  ```
- **ملف `.sh` لا يعمل في PowerShell.** استخدم ملف `.ps1` المقابل من الجدول، أو ملف `.cmd`.
  وإن أردت تشغيل `.sh` كما هو، ثبّت **Git for Windows** ثم افتح **Git Bash** ونفّذ أمر bash المعتاد.
- **ملف `.cmd` لا يعمل على لينكس أو ماك.** استخدم `.sh` هناك.

---

## إذا ظهر خطأ

| الرسالة | المعنى | الحل |
|---|---|---|
| `ffmpeg: command not found` | FFmpeg غير مثبت أو غير مضاف إلى PATH | أعد خطوة 1 |
| `ffmpeg is not recognized` (ويندوز) | نفس السبب أعلاه | أعد خطوة 1 ثم أغلق النافذة وافتحها |
| `تعذّر الوصول إلى Ollama` | خدمة Ollama متوقفة | افتح تطبيق Ollama أو نفّذ `ollama serve` |
| `Piper غير مثبت` | حزمة الصوت ناقصة | `pip install piper-tts` |
| `نموذج الصوت غير موجود` | لم يُنزّل الصوت | السكربت ينزّله تلقائياً عند إعادة المحاولة |
| `metadata_errors` من faster-whisper | تعارض مكتبة `av` | حدّث: `pip install -U faster-whisper` |
| حروف الترجمة تظهر مربعات | لا يوجد خط عربي | تأكد أن `assets/fonts/` موجود |
| `...ps1 cannot be loaded because running scripts is disabled` | سياسة ويندوز تمنع السكربتات | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`، أو استخدم ملف `.cmd` بدلاً من `.ps1` |
| `'powershell' is not recognized` | نادر: PATH ناقص | افتح القالب من PowerShell مباشرة (الطريقة الثانية) |
| نافذة `.cmd` تُغلق بسرعة | تشغيل بلا معاملات لا يتوقف | شغّل الملف من نافذة `cmd` لتبقى الرسائل |
| `لا يمكن البدء — أدوات ناقصة` | ملف `.cmd` وجد أداة غير مثبتة قبل البدء | ثبّت الأدوات المذكورة تحتها ثم أعد المحاولة |
| `نموذج Ollama: llama3.1:8b` ناقص | لم تنزّل النموذج الذي يستخدمه القالب | `ollama pull llama3.1:8b` أو `set OLLAMA_MODEL=qwen2.5:3b` |
| `python: command not found` | بايثون غير مثبت أو غير مضاف إلى PATH | أعد خطوة 2 |
| `python3 is not recognized` (ويندوز) | ويندوز يسمّي الأمر `python` | استخدم `python` |
| `No module named piper_tts` | لم تُثبَّت الحزمة | `pip install piper-tts` |
