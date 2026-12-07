#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <outdir> <url_or_file> [initial_prompt]" >&2
  exit 2
fi

ROOT="$(cd "$(dirname "$0")" && pwd)"
D="$1"
SRC="$2"
NAMES="${3:-}"
MAX_SIZE="${TX_MAX_FILESIZE:-500M}"
DL_TIMEOUT="${TX_DL_TIMEOUT:-600}"
TX_TIMEOUT="${TX_WHISPER_TIMEOUT:-3600}"
BROWSER="${TX_BROWSER:-chrome}"
MODEL="${TX_MODEL:-mlx-community/whisper-large-v3-turbo}"
VENV="${TX_VENV:-$ROOT/.venv}"

mkdir -p "$D"

run_with_timeout() {
  local secs="$1"; shift
  perl -e 'alarm shift; exec @ARGV' "$secs" "$@"
}

yt_dl() {
  local args=(
    --no-update --socket-timeout 30 --max-filesize "$MAX_SIZE"
    -x --audio-format mp3 -o "$D/audio.%(ext)s" "$SRC"
  )
  if [ -n "${1:-}" ]; then
    args+=(--extractor-args "$1")
  fi
  if [ -n "${2:-}" ]; then
    args+=(--cookies-from-browser "$2")
  fi
  run_with_timeout "$DL_TIMEOUT" yt-dlp "${args[@]}"
}

if [ -f "$SRC" ]; then
  ffmpeg -y -loglevel error -i "$SRC" -vn -acodec libmp3lame -q:a 4 "$D/audio.mp3"
else
  if ! yt_dl; then
    echo "Download failed; retrying with youtube player_client=tv_embedded" >&2
    if ! yt_dl "youtube:player_client=tv_embedded"; then
      if [ -z "$BROWSER" ]; then
        echo "ERROR: download failed" >&2
        exit 1
      fi
      echo "Download failed; retrying once with --cookies-from-browser $BROWSER" >&2
      yt_dl "" "$BROWSER"
    fi
  fi
fi

if [ ! -s "$D/audio.mp3" ]; then
  echo "ERROR: $D/audio.mp3 missing or empty" >&2
  exit 1
fi

if [ ! -x "$VENV/bin/mlx_whisper" ]; then
  [ -d "$VENV" ] || python3 -m venv "$VENV"
  "$VENV/bin/pip" -q install mlx-whisper
fi

WHISPER_ARGS=(
  "$D/audio.mp3"
  --model "$MODEL"
  --output-format txt
  -o "$D"
)
if [ -n "$NAMES" ]; then
  WHISPER_ARGS+=(--initial-prompt "$NAMES")
fi

run_with_timeout "$TX_TIMEOUT" "$VENV/bin/mlx_whisper" "${WHISPER_ARGS[@]}"
echo "DONE: $D"
