# Low Level Design: Meditation TTS Service

## 1. Runtime Stack

- Python 3.11
- FastAPI
- Pydantic
- Coqui `TTS`
- Coqui XTTS v2
- PyTorch
- Hugging Face `transformers`
- `ffmpeg`

## 2. Why Each Technology Exists

### FastAPI

Used to expose HTTP endpoints for generation and voice profile discovery.

### Pydantic

Used for strict request validation and response serialization.

### Coqui XTTS v2

Used as the multilingual text-to-speech model with voice cloning support.

### PyTorch

Used as the neural network runtime:

- tensor operations
- model loading
- forward inference
- future fine-tuning support

### Transformers

Used because XTTS includes transformer-based sequence modeling, especially in the GPT-style text/audio conditioning path.

### ffmpeg

Used for deterministic audio operations:

- silence generation support path
- concatenation
- ambient mixing
- normalization
- MP3 export

## 3. Directory Layout

```text
meditation_tts_service/
├── docs/
│   ├── HIGH_LEVEL_DESIGN.md
│   ├── LOW_LEVEL_DESIGN.md
│   └── BLOG_DRAFT.md
├── generated/
├── sample_payloads/
├── main.py
├── mixer.py
├── pause_engine.py
├── schemas.py
├── tts_engine.py
├── voice_profiles.py
└── README.md
```

## 4. API Contract

### `GET /health`

Returns service readiness.

### `GET /voice-profiles`

Returns configured profiles:

- profile id
- title
- description
- reference clip count

### `POST /generate-meditation`

Accepts:

- `title: str`
- `language: str`
- `voice_profile: Optional[str]`
- `speaker_wav: Optional[path]`
- `ambient_track_path: Optional[path]`
- `ambient_volume_db: float`
- `normalize_audio: bool`
- `segments: list[{text, pause_after_ms}]`

Returns:

- `job_id`
- `wav_path`
- `mp3_path`
- `wav_url`
- `mp3_url`
- `segment_count`
- `pause_total_ms`

## 5. Request Processing Flow

### Step 1. Validate payload

`schemas.py` validates:

- title length
- non-empty segment list
- non-empty segment text
- pause bounds

### Step 2. Resolve voice source

`main.py` determines the effective speaker source in this order:

1. `payload.speaker_wav`
2. `payload.voice_profile`
3. `DEFAULT_SPEAKER_WAV`

If none exists, the request fails with HTTP 400.

### Step 3. Synthesize each segment

For each segment:

1. create temp output path
2. call `tts_engine.synthesize_segment(...)`
3. append generated WAV to stitch list
4. if pause > 0, create silence WAV and append to stitch list

### Step 4. Stitch tracks

`concatenate_tracks(...)` writes a concat list file and calls `ffmpeg`.

### Step 5. Mix ambient

If ambient was provided:

- call `mix_ambient_background(...)`
- voice remains primary
- ambient is attenuated by `ambient_volume_db`

### Step 6. Normalize

If enabled:

- call `normalize_audio(...)`

Else:

- copy mixed or stitched WAV directly

### Step 7. Export MP3

`export_mp3(...)` produces the compressed version.

### Step 8. Return metadata

The API returns both filesystem paths and static URLs.

## 6. Module Design

### `schemas.py`

Defines:

- `MeditationSegment`
- `GenerateMeditationRequest`
- `GenerateMeditationResponse`
- `VoiceProfileResponse`

Important behavior:

- strips and rejects empty text
- bounds pause duration between `0` and `120000`

### `voice_profiles.py`

Defines a dataclass:

- `VoiceProfile`
  - `profile_id`
  - `title`
  - `description`
  - `speaker_wavs`

Current profile:

- `body_scan_calm`

### `tts_engine.py`

Defines TTS abstraction and current XTTS implementation.

Expected contract:

- input text
- output file path
- language code
- single or multiple speaker reference WAV paths

Important compatibility notes already handled:

- XTTS required Python 3.11 in this environment
- XTTS needed a `torch.load(..., weights_only=False)` compatibility workaround
- `transformers` had to stay on a compatible version range

### `pause_engine.py`

Responsibility:

- generate exact silent WAV clips matching `pause_after_ms`

This keeps pause timing deterministic rather than relying on model pacing alone.

### `mixer.py`

Responsibilities:

- concatenate clips
- mix ambient
- normalize loudness
- export MP3

This module intentionally centralizes all `ffmpeg` work.

### `main.py`

Responsibilities:

- endpoint registration
- request validation boundary
- voice resolution
- workflow orchestration
- exception mapping

## 7. Voice Cloning Implementation

Current implementation is inference-time cloning:

1. collect a clean single-speaker dataset
2. choose high-quality reference clips
3. register them as a voice profile
4. pass those references into XTTS at generation time

This means the model weights are not retrained.

## 8. Fine-Tuning Design For Future Work

If fine-tuning is added, the pipeline would be:

1. prepare one-speaker dataset
2. split into short WAV clips
3. create accurate transcripts
4. build manifest metadata
5. validate clip/transcript density
6. run XTTS-compatible training recipe
7. save checkpoints
8. load fine-tuned checkpoint for inference

Required additional components:

- dataset preparation scripts
- training config
- checkpoint storage
- evaluation loop
- model registry/versioning

## 9. Operational Notes

- CPU rendering works but is slow for long meditations
- first model load is expensive
- output quality depends heavily on script segmentation quality
- reflective meditations benefit from manual pause tuning

## 10. Error Handling

### Client errors

- unknown voice profile
- missing speaker wav
- missing ambient path
- invalid request shape

### Server errors

- XTTS model load failure
- synthesis failure
- `ffmpeg` execution failure
- unexpected runtime exceptions

## 11. Testing Strategy

Current practical tests:

- `/health` returns 200
- `/voice-profiles` returns configured profiles
- generation fails cleanly when speaker reference is missing
- full end-to-end renders produce valid WAV and MP3

Recommended additions:

- unit tests for payload validation
- unit tests for voice profile resolution
- integration tests for generation on a short sample payload
- regression tests for output file existence and duration

