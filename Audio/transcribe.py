#!/usr/bin/env python3
"""صوت → نص + ترجمة .srt باستخدام faster-whisper (MIT).

الاستخدام:
    python3 Audio/transcribe.py audio.wav --lang ar --model small
    python3 Audio/transcribe.py audio.wav --lang ar --model medium --srt out.srt

يقسّم الترجمة إلى أسطر قصيرة تلقائياً حتى لا تظهر جملة طويلة على الشاشة.
"""
import argparse
import subprocess
from pathlib import Path

SIZES = ["tiny", "base", "small", "medium", "large-v3"]


def load_audio(path: str, sample_rate: int = 16000):
    """يقرأ الصوت عبر FFmpeg ويحوّله إلى مصفوفة أرقام.

    لماذا لا نمرّر المسار مباشرة؟ لأن بعض إصدارات faster-whisper تتعارض مع مكتبة av،
    فتفشل بخطأ metadata_errors. هذا الطريق لا يعتمد على av.
    """
    try:
        import numpy as np
    except ImportError:
        raise SystemExit("نفّذ أولاً:  pip install faster-whisper")

    cmd = [
        "ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error",
        "-i", path, "-f", "s16le", "-ac", "1", "-ar", str(sample_rate), "-",
    ]
    try:
        raw = subprocess.run(cmd, capture_output=True, check=True).stdout
    except FileNotFoundError:
        raise SystemExit("FFmpeg غير مثبت. ثبّته وأضفه إلى PATH.")
    except subprocess.CalledProcessError as exc:
        raise SystemExit(
            "تعذّر قراءة الصوت: " + exc.stderr.decode("utf-8", "ignore").strip()
        )
    if not raw:
        raise SystemExit(f"ملف الصوت فارغ أو غير مدعوم: {path}")
    return np.frombuffer(raw, np.int16).astype(np.float32) / 32768.0


def split_text(text: str, max_chars: int):
    """يقسّم الجملة الطويلة إلى أسطر قصيرة عند حدود الكلمات."""
    words = text.split()
    if not words:
        return []
    parts, current = [], words[0]
    for word in words[1:]:
        if len(current) + 1 + len(word) <= max_chars:
            current += " " + word
        else:
            parts.append(current)
            current = word
    parts.append(current)
    return parts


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
    parser.add_argument(
        "--max-chars", type=int, default=42,
        help="أقصى طول لسطر الترجمة الواحد"
    )
    args = parser.parse_args()

    try:
        from faster_whisper import WhisperModel
    except ImportError:
        raise SystemExit("نفّذ أولاً:  pip install faster-whisper")

    print(f"... تحميل النموذج {args.model}")
    model = WhisperModel(args.model, device="auto", compute_type="int8")

    print("... جاري التفريغ")
    audio = load_audio(args.audio)
    segments, info = model.transcribe(
        audio, language=args.lang, vad_filter=True, beam_size=5
    )

    # تقسيم المقاطع الطويلة إلى أسطر قصيرة مع توزيع الوقت بالنسبة لطول النص
    entries = []
    for seg in segments:
        parts = split_text(seg.text.strip(), args.max_chars)
        if not parts:
            continue
        total = max(seg.end - seg.start, 0.2)
        total_chars = sum(len(p) for p in parts) or 1
        start = float(seg.start)
        for part in parts:
            share = total * len(part) / total_chars
            entries.append((start, start + share, part))
            start += share

    audio_path = Path(args.audio)
    srt_path = Path(args.srt or audio_path.with_suffix(".srt"))
    txt_path = Path(args.txt or audio_path.with_suffix(".txt"))

    lines, plain = [], []
    for i, (start, end, text) in enumerate(entries, start=1):
        lines.append(f"{i}\n{format_time(start)} --> {format_time(end)}\n{text}\n")
        plain.append(text)
        print(f"[{format_time(start)}] {text}")

    srt_path.parent.mkdir(parents=True, exist_ok=True)
    srt_path.write_text("\n".join(lines), encoding="utf-8")
    txt_path.write_text("\n".join(plain) + "\n", encoding="utf-8")

    print(f"\nاللغة المكتشفة: {info.language} (ثقة {info.language_probability:.2f})")
    print(f"الأسطر: {len(entries)}")
    print(f"الترجمة: {srt_path}")
    print(f"النص: {txt_path}")


if __name__ == "__main__":
    main()
