# 🔁 Workflows — قوالب تشغيل جاهزة

كل ملف هنا **مسار كامل** من البداية للنهاية. تنسخه، تعدّل مساراً أو مسارين، وتنفّذه.
كل قالب له ثلاث نسخ: `.sh` للينكس وماك، و`.ps1` لويندوز، و`.cmd` لتشغيل نسخة PowerShell بنقرة مزدوجة.

| القالب | ينتج | لينكس / ماك | ويندوز |
|---|---|---|---|
| `01_full_video_pipeline` | سكريبت + صوت + ترجمة + فيديو نهائي | `.sh` | `.ps1` / `.cmd` |
| `02_short_from_images` | فيديو قصير (9:16) من صور جاهزة | `.sh` | `.ps1` / `.cmd` |
| `03_voiceover_only` | سكريبت + تعليق صوتي + ترجمة فقط | `.sh` | `.ps1` / `.cmd` |
| `04_reuse_checklist.md` | قائمة مراجعة قبل كل مشروع جديد | — | — |

## طريقة التشغيل — لينكس / ماك
```bash
chmod +x Workflows/*.sh
bash Workflows/01_full_video_pipeline.sh "فكرة الفيديو" 6 60
```

## طريقة التشغيل — ويندوز (بدون bash)

**الأسهل:** اضغط نقرتين على ملف `.cmd` بجانب القالب (مثل `01_full_video_pipeline.cmd`)،
أو اكتب اسمه فقط في نافذة `cmd` داخل المجلد. لا تحتاج `Set-ExecutionPolicy` ولا `.\`.

**أو من PowerShell:** افتح PowerShell في مجلد المستودع، واسمح بالسكربتات مرة واحدة:
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```
ثم:
```powershell
.\Workflows\01_full_video_pipeline.ps1 -Topic "فكرة الفيديو" -Scenes 6 -Seconds 60
```

كل النسخ تحتاج نفس الأدوات: FFmpeg وPython وOllama وPiper وfaster-whisper.
التفاصيل في [docs/setup.md](../docs/setup.md).

## قاعدة التوفير
نفّذ كل مرحلة مرة واحدة. لو تغيّر النص، أعد توليد **الصوت فقط** — الصور لا تُعاد.
