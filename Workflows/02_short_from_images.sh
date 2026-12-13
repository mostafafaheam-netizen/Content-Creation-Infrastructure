#!/usr/bin/env bash
# فيديو قصير عمودي (9:16) من صور جاهزة + صوت.
#
# الاستخدام:
#   bash Workflows/02_short_from_images.sh assets/ready/ output/voice.wav
set -euo pipefail
cd "$(dirname "$0")/.."

IMAGES="${1:-assets/ready}"
AUDIO="${2:-output/voice.wav}"
export VIDEO_WIDTH=1080
export VIDEO_HEIGHT=1920

mkdir -p output
bash Video_Automation/make_video.sh "$IMAGES" "$AUDIO" "" output/short.mp4
echo "✅ الفيديو القصير: output/short.mp4"
