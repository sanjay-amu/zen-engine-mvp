# Meditation TTS Service

Standalone FastAPI service for generating guided meditation audio assets for ZenEngine.

## Features

- Accepts a JSON payload with ordered text segments
- Synthesizes each segment separately with Coqui XTTS v2
- Inserts exact silence after each segment
- Concatenates all parts with `ffmpeg`
- Optionally mixes in low-volume ambient audio
- Normalizes the final render
- Exports both WAV and MP3
- Keeps the TTS layer behind a simple engine interface so Fish Speech can replace XTTS later

## Service layout

```text
meditation_tts_service/
├── main.py
├── mixer.py
├── pause_engine.py
├── requirements.txt
├── sample_payloads/
│   └── morning_grounding.json
├── schemas.py
├── tts_engine.py
└── voice_profiles.py
```

## Prerequisites

- Python 3.11+
- `ffmpeg` on your `PATH`
- Enough RAM/VRAM for Coqui XTTS v2

On macOS with Homebrew:

```sh
brew install ffmpeg
```

## Setup

```sh
cd /Users/sanjaymishra/Projects/zen-engine-mvp/services/meditation_tts_service
/opt/homebrew/bin/python3.11 -m venv .venv311
source .venv311/bin/activate
pip install -r requirements.txt
uvicorn main:app --reload
```

The service starts at `http://127.0.0.1:8000`.

## Endpoint

`POST /generate-meditation`

`GET /voice-profiles`

Request body fields:

- `title`: label for the generated session
- `segments`: ordered narration array
- `language`: XTTS language code, default `en`
- `voice_profile`: optional named reusable voice profile
- `speaker_wav`: required local path to a reference voice sample unless `DEFAULT_SPEAKER_WAV` is set on the server
- `ambient_track_path`: optional local path to a background audio file
- `ambient_volume_db`: ambient gain before normalization, default `-24`
- `normalize_audio`: whether to run loudness normalization, default `true`

For best XTTS results, use a clean mono or stereo speech sample around 6-20 seconds long with minimal background noise.

Example:

```sh
curl http://127.0.0.1:8000/voice-profiles
```

```sh
curl -X POST http://127.0.0.1:8000/generate-meditation \
  -H "Content-Type: application/json" \
  -d @sample_payloads/morning_grounding.json
```

Or set a server default voice:

```sh
export DEFAULT_SPEAKER_WAV=/absolute/path/to/reference_voice.wav
uvicorn main:app --reload
```

The response includes local output paths and static URLs for:

- `/generated/<job_id>/meditation.wav`
- `/generated/<job_id>/meditation.mp3`

## Sample payload

See [sample_payloads/morning_grounding.json](/Users/sanjaymishra/Projects/zen-engine-mvp/services/meditation_tts_service/sample_payloads/morning_grounding.json).

The service includes one reusable profile now:

- `body_scan_calm`: built from multiple cleaned reference clips in `/Users/sanjaymishra/Projects/YogaAudio/datasets/body_scan_meditation_clean`

## Swapping XTTS for Fish Speech later

The TTS implementation is isolated in [tts_engine.py](/Users/sanjaymishra/Projects/zen-engine-mvp/services/meditation_tts_service/tts_engine.py).

To swap engines later:

1. Add a new class that implements `BaseTTSEngine`.
2. Keep the method signature `synthesize_segment(...)` unchanged.
3. Replace `tts_engine = CoquiXTTSEngine()` in [main.py](/Users/sanjaymishra/Projects/zen-engine-mvp/services/meditation_tts_service/main.py).

## Notes for ZenEngine integration

- The current iOS app model stores only a `fileName` for bundled audio.
- For generated sessions, add backend metadata later for remote asset URLs, duration, and ambient profile.
- The current response already returns URLs that the app can download or stream from a hosted version of this service.

## Error handling

- Missing `ffmpeg` returns a server error during pause generation or mixing
- Invalid `speaker_wav` or `ambient_track_path` returns a `400`
- XTTS model load or synthesis failures return a `500`
