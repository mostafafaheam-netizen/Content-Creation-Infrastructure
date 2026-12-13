#!/usr/bin/env python3
"""توليد سكريبت فيديو من فكرة واحدة باستخدام Ollama المحلي (مجاني، بدون إنترنت بعد التنزيل).

الاستخدام:
    python Scripts/idea_to_script.py "فكرة الفيديو" --scenes 6 --seconds 60

الناتج: output/script.md
"""
import argparse
import json
import os
import sys
import urllib.error
import urllib.request
from pathlib import Path

DEFAULT_HOST = os.environ.get("OLLAMA_HOST", "http://127.0.0.1:11434")
DEFAULT_MODEL = os.environ.get("OLLAMA_MODEL", "llama3.1:8b")

PROMPT = """أنت كاتب سكريبتات فيديو محترف.
الموضوع: {topic}
مدة الفيديو: {seconds} ثانية
عدد المشاهد: {scenes}

المطلوب:
1. عنوان قصير (أقل من 8 كلمات).
2. هوك في أول 3 ثوانٍ (أقل من 12 كلمة).
3. لكل مشهد: عنوان صغير، ثم 2 إلى 4 جمل قصيرة جداً بالعربية البسيطة.
4. دعوة واحدة واضحة في النهاية.
5. لا تكتب أي شرح خارج السكريبت.

أخرج الناتج بصيغة Markdown:
# العنوان
## الهوك
...
## المشهد 1: ...
...
## الخاتمة
...
"""


def generate(host: str, model: str, prompt: str, timeout: int = 300) -> str:
    """يرسل الطلب إلى Ollama ويعيد النص."""
    body = json.dumps(
        {"model": model, "prompt": prompt, "stream": False}
    ).encode("utf-8")
    req = urllib.request.Request(
        f"{host}/api/generate",
        data=body,
        headers={"Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            data = json.loads(resp.read().decode("utf-8"))
    except urllib.error.URLError as exc:
        sys.exit(
            "تعذّر الوصول إلى Ollama. شغّل الأمر أولاً: ollama serve\n"
            f"التفاصيل: {exc}"
        )
    return data.get("response", "").strip()


def main() -> None:
    parser = argparse.ArgumentParser(description="فكرة → سكريبت")
    parser.add_argument("topic", help="فكرة الفيديو")
    parser.add_argument("--scenes", type=int, default=6, help="عدد المشاهد")
    parser.add_argument("--seconds", type=int, default=60, help="مدة الفيديو")
    parser.add_argument("--model", default=DEFAULT_MODEL)
    parser.add_argument("--host", default=DEFAULT_HOST)
    parser.add_argument("--out", default="output/script.md")
    args = parser.parse_args()

    prompt = PROMPT.format(
        topic=args.topic, seconds=args.seconds, scenes=args.scenes
    )
    print("... جاري التوليد بواسطة", args.model)
    text = generate(args.host, args.model, prompt)

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(text + "\n", encoding="utf-8")
    print(f"تم الحفظ في {out}")
    print("-" * 40)
    print(text[:800])


if __name__ == "__main__":
    main()
