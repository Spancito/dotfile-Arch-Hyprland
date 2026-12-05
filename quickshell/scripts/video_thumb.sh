#!/usr/bin/env bash
# Generates and caches a JPEG thumbnail for a video file.
# Usage: video_thumb.sh <video_path>
# Outputs the cached thumbnail path on stdout.

set -euo pipefail

VIDEO_PATH="${1:-}"
if [ -z "$VIDEO_PATH" ] || [ ! -f "$VIDEO_PATH" ]; then
    exit 1
fi

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/quickshell/wallpaper-thumbs"
mkdir -p "$CACHE_DIR"

# Include mtime in key so updated files regenerate their thumbnail
MTIME=$(stat -c '%Y' "$VIDEO_PATH" 2>/dev/null || echo "0")
HASH=$(printf '%s:%s' "$VIDEO_PATH" "$MTIME" | md5sum | awk '{print $1}')
THUMB_PATH="$CACHE_DIR/$HASH.jpg"

if [ -s "$THUMB_PATH" ]; then
    printf '%s\n' "$THUMB_PATH"
    exit 0
fi

if command -v ffmpegthumbnailer >/dev/null 2>&1; then
    ffmpegthumbnailer -i "$VIDEO_PATH" -o "$THUMB_PATH" -s 640 -q 8 >/dev/null 2>&1 || true
fi

if [ ! -s "$THUMB_PATH" ] && command -v ffmpeg >/dev/null 2>&1; then
    ffmpeg -y -ss 00:00:01 -i "$VIDEO_PATH" -vframes 1 -vf "scale='min(640,iw)':-2" -q:v 4 "$THUMB_PATH" >/dev/null 2>&1 || true
fi

if [ -s "$THUMB_PATH" ]; then
    printf '%s\n' "$THUMB_PATH"
    exit 0
fi

exit 1
