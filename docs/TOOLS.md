# 🧰 قائمة الأدوات المجانية ومفتوحة المصدر

كل الأدوات هنا مجانية بالكامل ومفتوحة المصدر، ومستضافة على GitHub.
عمود **الرخصة** يوضح شروط الاستخدام. كلها تسمح بالاستخدام الشخصي والتجاري
إلا إذا كُتب غير ذلك.

---

## 1) الأفكار والبحث وكتابة السكريبت — `Scripts/`

| الأداة | الرخصة | لماذا نستخدمها |
|---|---|---|
| [ollama/ollama](https://github.com/ollama/ollama) | MIT | تشغيل نماذج لغوية على جهازك بدون إنترنت وبدون دفع. المحرك الأساسي للأفكار والسكريبت. |
| [danielmiessler/fabric](https://github.com/danielmiessler/fabric) | MIT | مكتبة "أنماط" جاهزة (تلخيص، استخراج أفكار، كتابة سكريبت). أوامر قصيرة بدل برومبت طويل. |
| [f/awesome-chatgpt-prompts](https://github.com/f/awesome-chatgpt-prompts) | CC0-1.0 | بنك برومبتات مجاني للمراجعة والاقتباس. |
| [Qwen2.5](https://ollama.com/library/qwen2.5) | Apache-2.0 | نموذج عربي جيد وحجم صغير (`qwen2.5:3b`) — مناسب للأجهزة المتوسطة. |
| [huggingface/datasets](https://github.com/huggingface/datasets) | Apache-2.0 | تحميل بيانات وأمثلة للبحث والمقارنة. |

## 2) الصوت: تحويل نص إلى كلام — `Audio/`

| الأداة | الرخصة | لماذا نستخدمها |
|---|---|---|
| [OHF-Voice/piper1-gpl](https://github.com/OHF-Voice/piper1-gpl) | GPL-3.0 | تعليق صوتي سريع جداً ويعمل بدون إنترنت. الحزمة: `piper-tts`. يصلح للفيديوهات الطويلة. |
| [hexgrad/kokoro](https://github.com/hexgrad/kokoro) | Apache-2.0 | جودة صوت أعلى وأقرب للطبيعي، حجم صغير. |
| [espeak-ng/espeak-ng](https://github.com/espeak-ng/espeak-ng) | GPL-3.0 | خيار خفيف جداً للتجارب السريعة. |

## 3) الصوت: تفريغ الصوت إلى نص — `Audio/`

| الأداة | الرخصة | لماذا نستخدمها |
|---|---|---|
| [openai/whisper](https://github.com/openai/whisper) | MIT | الأداة المرجعية لتحويل الصوت إلى نص، وتخرج ترجمة بتوقيتات. |
| [SYSTRAN/faster-whisper](https://github.com/SYSTRAN/faster-whisper) | MIT | نفس النتيجة بسرعة أكبر بكثير وذاكرة أقل. **الاختيار الافتراضي هنا.** |
| [ggml-org/whisper.cpp](https://github.com/ggml-org/whisper.cpp) | MIT | نسخة C++ تعمل على أجهزة ضعيفة بدون GPU. |
| [jianfch/stable-ts](https://github.com/jianfch/stable-ts) | MIT | تحسين توقيت الترجمة حتى لا تتقطع الكلمات. |

## 4) تحسين جودة الصوت — `Audio/`

| الأداة | الرخصة | لماذا نستخدمها |
|---|---|---|
| [FFmpeg](https://github.com/FFmpeg/FFmpeg) | LGPL-2.1 / GPL-2.0 | إزالة الضجيج (`afftdn`)، تعديل مستوى الصوت (`loudnorm`)، قص ودمج. أداة واحدة لكل شيء. |
| [audacity/audacity](https://github.com/audacity/audacity) | GPL-3.0 | تحرير يدوي عند الحاجة (برنامج واجهة). |

## 5) الصور — `Visuals/`

| الأداة | الرخصة | لماذا نستخدمها |
|---|---|---|
| [comfyanonymous/ComfyUI](https://github.com/comfyanonymous/ComfyUI) | GPL-3.0 | توليد صور محلي بسير عمل مرئي وقابل للحفظ وإعادة الاستخدام. |
| [AUTOMATIC1111/stable-diffusion-webui](https://github.com/AUTOMATIC1111/stable-diffusion-webui) | AGPL-3.0 | واجهة مشهورة لتوليد الصور، مناسبة للمبتدئ. |
| [huggingface/diffusers](https://github.com/huggingface/diffusers) | Apache-2.0 | مكتبة بايثون لتوليد الصور داخل سكربت (بدون واجهة). |
| [danielgatis/rembg](https://github.com/danielgatis/rembg) | MIT | إزالة خلفية الصور تلقائياً. يعمل بأمر واحد. |
| [nadermx/backgroundremover](https://github.com/nadermx/backgroundremover) | MIT | إزالة خلفية **الفيديو** أيضاً، لا الصور فقط. |
| [ImageMagick/ImageMagick](https://github.com/ImageMagick/ImageMagick) | ImageMagick License (شبيهة Apache-2.0) | قص، تحجيم، دمج، إضافة نص — لأي عدد صور بأمر واحد. |
| [xinntao/Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN) | BSD-3-Clause | تكبير الصور القديمة أو الصغيرة بجودة عالية. |

## 6) الفيديو والمونتاج والترجمة — `Video_Automation/`

| الأداة | الرخصة | لماذا نستخدمها |
|---|---|---|
| [FFmpeg](https://github.com/FFmpeg/FFmpeg) | LGPL-2.1 / GPL-2.0 | العمود الفقري: تجميع الصور، دمج الصوت، حرق الترجمة، القص، الضغط. |
| [Zulko/moviepy](https://github.com/Zulko/moviepy) | MIT | مونتاج بالبايثون: نصوص متحركة، انتقالات، مؤثرات، تركيب مقاطع. |
| [WyattBlue/auto-editor](https://github.com/WyattBlue/auto-editor) | Unlicense | حذف فترات السكوت تلقائياً — يقصّر الفيديو بدون تدخل. |
| [yt-dlp/yt-dlp](https://github.com/yt-dlp/yt-dlp) | Unlicense | تنزيل مقاطعك أو مقاطع مرخّصة للاستخدام. |
| [SubtitleEdit/SubtitleEdit](https://github.com/SubtitleEdit/SubtitleEdit) | GPL-3.0 | تحرير ومزامنة ملفات الترجمة بدقة. |

---

## ⚠️ أدوات نتجنبها ولماذا

| الأداة | السبب |
|---|---|
| أي أداة "مجانية" تسرق المحتوى أو ترفع مفاتيح حسابك | مخالفة شروط GitHub وقد تُحظر الحساب. |
| أدوات تعمل بتسجيل دخول حسابك تلقائياً (bots للنشر) | خطر أمني مباشر على الحساب. |
| نماذج بترخيص "غير تجاري فقط" | لا تصلح لمشاريع قد تحقق دخلاً لاحقاً. |

---

## 🔎 كيف أتحقق من أداة جديدة قبل استخدامها؟

1. افتح صفحة المستودع على GitHub.
2. تأكد أن آخر تحديث خلال آخر 12 شهراً.
3. اقرأ ملف `LICENSE` — يجب أن يكون MIT أو Apache-2.0 أو GPL أو Unlicense.
4. اقرأ قسم `Issues` — إن كان مليئاً بمشاكل أمنية، اتركها.
