# 🎬 Video_Automation — الفيديو

## الأدوات
- **FFmpeg**: التجميع، القص، الدمج، حرق الترجمة.
- **MoviePy** (MIT): نصوص متحركة وانتقالات بالبايثون.
- **auto-editor** (Unlicense): حذف السكوت.
- **SubtitleEdit** (GPL-3.0): تحرير الترجمة.

## الملفات
| الملف | الوظيفة |
|---|---|
| `make_video.sh` | صور + صوت + ترجمة → فيديو نهائي. |
| `add_subtitles.sh` | حرق ملف `.srt` على فيديو موجود. |
| `moviepy_edit.py` | عناوين متحركة وتلاشي بين المقاطع. |
| `cut_silence.sh` | حذف فترات السكوت تلقائياً. |

## الطريقة الأسرع
```bash
bash Video_Automation/make_video.sh assets/ready/ output/voice.wav output/subs.srt output/final.mp4
```

## إعدادات جيدة للنشر
- H.264 + AAC، `-crf 23`، `-preset medium`، 30 إطاراً/ثانية.
- الصوت: `-ar 48000 -b:a 192k`.
- الترجمة محروقة (`subtitles=`) أو ملف منفصل — الأولى أفضل للمشاهدات.
