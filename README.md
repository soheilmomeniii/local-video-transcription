# local-video-transcription

An agent skill that turns a video, podcast, or audio file into text on an Apple Silicon Mac.

It uses yt-dlp and mlx-whisper. No API key and no paid transcription service. The transcript is plain text and has no speaker names.

## Install

```
npx skills add soheilmomeniii/local-video-transcription
```

Or copy the folder:

```
cp -r skills/local-video-transcription ~/.agents/skills/local-video-transcription
```

Needs `yt-dlp`, `ffmpeg`, and `python3`. The first run installs mlx-whisper and downloads a speech model of about 1.5 GB.

## Run

```bash
bash skills/local-video-transcription/scripts/tx.sh ./out "https://example.com/talk"
```

A local audio or video file works in place of the URL.

## What is in it

```
skills/local-video-transcription/
  SKILL.md
  scripts/tx.sh
```
