---
name: local-video-transcription
description: Transcribe a video, podcast, or audio link or file for free on an Apple Silicon Mac with yt-dlp and mlx-whisper. Saves a plain-text transcript and reports the word count, duration, and file path. Use when asked to transcribe a video, podcast, or audio file without a paid API.
---

# Local video transcription

Turn a public video, podcast, or audio file into text on an Apple Silicon Mac. No API key and no paid transcription service.

Needs `yt-dlp`, `ffmpeg`, and `python3` on the command path. The script installs `mlx-whisper` into `scripts/.venv` on first run and downloads a speech model of about 1.5 GB. Later runs reuse both.

The transcript has no speaker names.

## Procedure

1. **Check the tools.** Run `command -v yt-dlp ffmpeg python3`. Stop if one is missing.

2. **Read the title and length before downloading a URL.** Run `yt-dlp --print '%(duration_string)s | %(title)s' '<url>'`. Use the length for the wait in step 4 and the title for the folder name. If YouTube blocks the probe, retry once with `--extractor-args 'youtube:player_client=tv_embedded'`.

3. **Make a new output folder.** Use a new directory per source, named `<source-slug>-<YYYY-MM-DD>`. Do not reuse a folder that already holds a finished transcript.

4. **Run the script.** From this skill folder:

   ```bash
   bash scripts/tx.sh "<outdir>" "<url-or-file>"
   ```

   Optional third argument: names or spellings Whisper should prefer.

   The script writes `audio.mp3`, then a transcript next to it, and prints `DONE: <outdir>` as its last line. A URL that fails to download is retried once with the YouTube `tv_embedded` client, then once with browser cookies (`TX_BROWSER`, default `chrome`).

   Run it in the background and poll the log. The first run needs extra time for the model download.

   ```bash
   bash scripts/tx.sh "$D" "$URL" > "$D/log.txt" 2>&1
   ```

5. **Check the result.** Read the last lines of the log and list the folder.
   - On an error, fix the cause once and rerun. Do not retry in a loop.
   - The transcript name comes from the audio file. Find it with `ls`. Do not guess the name.
   - If any line is repeated three or more times, the transcript looped. Say so and do not treat it as finished.

6. **Tidy.** Rename the transcript to `<slug>-transcript.txt` and delete `log.txt`. Keep `audio.mp3` so the transcript can be regenerated.

7. **Count the words.** Run `wc -w` on the transcript. Normal speech is about 120 to 200 words per minute. A count far below that means the transcript was cut short. Say it is incomplete.

## Result to report

- Word count, duration, and the transcript path.
- That the text has no speaker names.
- That the text was not read back for accuracy, unless the caller asked for a check.
- Do not paste the transcript unless asked.

## Checks before reporting

- The transcript file exists and is not empty.
- The log shows `DONE` and no `ERROR`.
- No line is repeated three or more times.
- The word count fits the duration.
- The folder has the transcript and the audio, and no `log.txt`.
