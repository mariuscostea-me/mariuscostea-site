#!/usr/bin/env bash
# Copies the 10 original songs from your synced Dropbox folders into ./audio
# with the file names the Music page expects.
#
# Usage:
#   ./prepare-audio.sh
#   ./prepare-audio.sh "/path/to/Songs Marius Costea" "/path/to/Fire Master.mp3"
#
# By default each song is re-encoded to 192 kbps (about 60% smaller, still
# good for web listening). To keep your files exactly as they are:
#   BITRATE=copy ./prepare-audio.sh
# Re-encoding needs ffmpeg (brew install ffmpeg). Without it, files are copied.

set -euo pipefail

SONGS="${1:-$HOME/Dropbox/Songs Marius Costea}"
FIRE="${2:-$HOME/Dropbox/Recordings/Marius - FIRE/PUBLISH/Fire Master.mp3}"
BITRATE="${BITRATE:-192k}"
OUT="$(cd "$(dirname "$0")" && pwd)/audio"
mkdir -p "$OUT"

# destination name | source file
MAP=(
  "fire.mp3|$FIRE"
  "red-dirt-hill.mp3|$SONGS/Red dirt Master.mp3"
  "hmm.mp3|$SONGS/Hmm.mp3"
  "high-heels.mp3|$SONGS/High heels.mp3"
  "nowhere-to-go.mp3|$SONGS/Nowhere to go (feat David Fonseca).mp3"
  "july-lullaby.mp3|$SONGS/July lullaby.mp3"
  "done-and-gone.mp3|$SONGS/Done & Gone.mp3"
  "time.mp3|$SONGS/Time.mp3"
  "half.mp3|$SONGS/Half.mp3"
  "grey.mp3|$SONGS/Grey.mp3"
)

HAVE_FFMPEG=0
command -v ffmpeg >/dev/null 2>&1 && HAVE_FFMPEG=1

missing=0
for entry in "${MAP[@]}"; do
  dest="${entry%%|*}"
  src="${entry#*|}"
  if [ ! -f "$src" ]; then
    echo "MISSING: $src"
    missing=$((missing + 1))
    continue
  fi
  if [ "$BITRATE" != "copy" ] && [ "$HAVE_FFMPEG" = "1" ]; then
    ffmpeg -y -loglevel error -i "$src" -vn -map_metadata 0 \
      -codec:a libmp3lame -b:a "$BITRATE" "$OUT/$dest"
    echo "encoded $dest ($BITRATE)"
  else
    cp "$src" "$OUT/$dest"
    echo "copied  $dest"
  fi
done

echo
du -sh "$OUT"
if [ "$missing" -gt 0 ]; then
  echo "$missing file(s) missing: pass the folder paths as arguments."
  exit 1
fi
echo "Done: 10 files in $OUT"
