# خطوط الترجمة

السكربتات `Video_Automation/make_video.sh` و`add_subtitles.sh` تقرأ الخطوط من هذا المجلد
تلقائياً. هكذا تظهر الحروف العربية صحيحة حتى لو لم يكن الجهاز فيه خط عربي مثبّت.

| الملف | الخط | الرخصة |
|---|---|---|
| `NotoNaskhArabic-Regular.ttf` | Noto Naskh Arabic | SIL Open Font License 1.1 |

الخط مجاني للاستخدام الشخصي والتجاري. المصدر:
https://github.com/googlefonts/noto-fonts

## إضافة خط آخر
1. ضع ملف `.ttf` أو `.otf` في هذا المجلد.
2. غيّر `FontName` في السكربت إلى اسم الخط الجديد، أو احتفظ بالاسم الحالي.

## تغيير المجلد
```bash
SUBS_FONTS_DIR=/path/to/fonts bash Video_Automation/add_subtitles.sh in.mp4 subs.srt out.mp4
```
