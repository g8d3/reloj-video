#!/bin/bash
# generar.sh — genera video 1fps, sliding window 10s, atómico via rename
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
CLOCK="$DIR/clock"
mkdir -p "$CLOCK"

while true; do
  ffmpeg -y -f lavfi -i "color=c=white:s=640x384:r=1:d=10" \
    -vf "hue=H=6*t,drawtext=text='%{localtime\:%T}':fontsize=96:fontcolor=black:x=(w-text_w)/2:y=(h-text_h)/2" \
    -c:v libx264 -pix_fmt yuv420p "$CLOCK/tmp.mp4" 2>/dev/null || true
  [ -f "$CLOCK/tmp.mp4" ] && mv -f "$CLOCK/tmp.mp4" "$CLOCK/video.mp4"
  sleep 5
done
