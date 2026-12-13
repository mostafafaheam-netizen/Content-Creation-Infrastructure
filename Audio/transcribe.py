#!/usr/bin/env python3
"""صوت → نص + ترجمة .srt باستخدام faster-whisper (MIT).

الاستخدام:
    python Audio/transcribe.py audio.wav --lang ar --model small
    python Audio/transcribe.py audio.wav --lang ar --model medium --srt out.srt
"""
import argparse
from pathlib import Path

SIZES = ["tiny", "base", "small", "medium", "large-v3"]


def format_time(seconds: float) -> str:
    """تحويل الثواني إلى صيغة SRT: 00:00:00,000"""
    ms = int(round(seconds * 1000))
    h, ms = divmod(ms, 3_600_000)
    m, ms = divmod(ms, 60_000)
    s, ms = divmod(ms, 1_000)
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"


def main() -> None:
    parser = argparse.ArgumentParser(description="تفريغ صوتي إلى نص وترجمة")
    parser.add_argument("audio", help="مسار ملف الصوت")
    parser.add_argument("--lang", default="ar", help="لغة الصوت (ar, en, ...)")
    parser.add_argument(
        "--model", default="small", choices=SIZES, help="حجم النموذج"
    )
    parser.add_argument("--srt", default=None, help="مسار ملف الترجمة")
    parser.add_argument("--txt", default=None, help="مسار ملف النص")
    args = parser.parse_args()

    try:
        from faster_whisper import WhisperModel
    except ImportError:
        raise SystemExit("نفّذ أولاً:  pip install faster-whisper")

    print(f"... تحميل النموذج {args.model}")
    model = WhisperModel(args.model, device="auto", compute_type="int8")

    print("... جاري التفريغ")
    segments, info = model.transcribe(
        args.audio, language=args.lang, vad_filter=True, beam_size=5
    )

    audio_path = Path(args.audio)
    srt_path = Path(args.srt or audio_path.with_suffix(".srt"))
    txt_path = Path(args.txt or audio_path.with_suffix(".txt"))

    lines, plain = [], []
    for i, seg in enumerate(segments, start=1):
        text = seg.text.strip()
        lines.append(
            f"{i}\n{format_time(seg.start)} --> {format_time(seg.end)}\n{text}\n"
        )
        plain.append(text)
        print(f"[{format_time(seg.start)}] {text}")

    srt_path.parent.mkdir(parents=True, exist_ok=True)
    srt_path.write_text("\n".join(lines), encoding="utf-8")
    txt_path.write_text("\n".join(plain) + "\n", encoding="utf-8")

    print(f"\nاللغة المكتشفة: {info.language} (ثقة {info.language_probability:.2f})")
    print(f"الترجمة: {srt_path}")
    print(f"النص: {txt_path}")


if __name__ == "__main__":
    main()
