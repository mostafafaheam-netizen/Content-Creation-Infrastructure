#!/usr/bin/env python3
"""إزالة خلفية الصور باستخدام rembg (MIT).

الاستخدام:
    python Visuals/remove_bg.py image.png
    python Visuals/remove_bg.py assets/raw/ --out assets/cutout/
"""
import argparse
from pathlib import Path

EXTS = {".png", ".jpg", ".jpeg", ".webp", ".bmp"}


def main() -> None:
    parser = argparse.ArgumentParser(description="إزالة خلفية الصور")
    parser.add_argument("target", help="ملف صورة أو مجلد")
    parser.add_argument("--out", default=None, help="مجلد الناتج")
    parser.add_argument("--model", default="u2net", help="نموذج rembg")
    args = parser.parse_args()

    try:
        from rembg import remove
        from PIL import Image
    except ImportError:
        raise SystemExit("نفّذ أولاً:  pip install rembg pillow")

    target = Path(args.target)
    if not target.exists():
        raise SystemExit(f"غير موجود: {target}")

    if target.is_dir():
        files = sorted(p for p in target.iterdir() if p.suffix.lower() in EXTS)
        out_dir = Path(args.out or (target.parent / f"{target.name}_nobg"))
    else:
        files = [target]
        out_dir = Path(args.out or target.parent)

    out_dir.mkdir(parents=True, exist_ok=True)

    for src in files:
        with Image.open(src) as img:
            result = remove(img, model_name=args.model)
            dst = out_dir / f"{src.stem}.png"
            result.save(dst)
        print(f"✔ {src.name} → {dst}")

    print(f"\nتمت معالجة {len(files)} صورة.")


if __name__ == "__main__":
    main()
