#!/usr/bin/env python3
"""مونتاج بسيط: صور + صوت + عنوان متحرك + تلاشي (MoviePy 2.x, MIT).

الاستخدام:
    python Video_Automation/moviepy_edit.py --images assets/ready --audio output/voice.wav \
        --title "عنوان الفيديو" --out output/final.mp4

التثبيت:  pip install "moviepy>=2.0"
"""
import argparse
from pathlib import Path

EXTS = (".jpg", ".jpeg", ".png")


def main() -> None:
    parser = argparse.ArgumentParser(description="صور + صوت → فيديو")
    parser.add_argument("--images", default="assets/ready")
    parser.add_argument("--audio", default="output/voice.wav")
    parser.add_argument("--title", default="")
    parser.add_argument("--out", default="output/final.mp4")
    parser.add_argument("--size", default="1920x1080")
    parser.add_argument("--fade", type=float, default=0.5, help="مدة التلاشي")
    args = parser.parse_args()

    try:
        from moviepy import (AudioFileClip, CompositeVideoClip, ImageClip,
                             TextClip, concatenate_videoclips, vfx)
    except ImportError:
        raise SystemExit('نفّذ أولاً:  pip install "moviepy>=2.0"')

    img_dir = Path(args.images)
    files = sorted(p for p in img_dir.iterdir() if p.suffix.lower() in EXTS)
    if not files:
        raise SystemExit(f"لا توجد صور في {img_dir}")

    width, height = (int(v) for v in args.size.split("x"))
    audio = AudioFileClip(args.audio)
    per = audio.duration / len(files)

    clips = []
    for i, f in enumerate(files):
        clip = ImageClip(str(f)).resized((width, height)).with_duration(per)
        if i > 0 and args.fade > 0:
            clip = clip.with_effects([vfx.CrossFadeIn(args.fade)])
        clips.append(clip)

    video = concatenate_videoclips(clips, method="compose")

    if args.title:
        txt = (
            TextClip(
                text=args.title,
                font_size=64,
                color="white",
                size=(width - 160, None),
                method="caption",
            )
            .with_duration(min(4, audio.duration))
            .with_position(("center", height - 200))
            .with_effects([vfx.CrossFadeOut(1)])
        )
        video = CompositeVideoClip([video, txt])

    final = video.with_audio(audio).with_duration(audio.duration)
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    final.write_videofile(
        args.out,
        fps=int(__import__("os").environ.get("VIDEO_FPS", "30")),
        codec="libx264",
        audio_codec="aac",
        preset="medium",
        threads=4,
    )
    print(f"✅ تم: {args.out}")


if __name__ == "__main__":
    main()
