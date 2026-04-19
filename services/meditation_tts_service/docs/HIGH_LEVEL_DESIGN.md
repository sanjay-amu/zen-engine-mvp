# High Level Design: Meditation Voice Generation System

## 1. Goal

Build a reusable meditation audio generation system that can:

- take a text script as structured JSON
- generate narration in a calm cloned voice
- insert intentional pauses
- optionally mix ambient background sound
- normalize the result
- export production-ready WAV and MP3 assets

The current implementation uses Coqui XTTS v2 as the first TTS engine and FastAPI as the serving layer.

## 2. Problem Statement

ZenEngine needs guided meditation audio, but recording and maintaining a large library of real voice files manually is slow and expensive.

The system should let us:

- define meditation scripts as text
- reuse a chosen voice style across many scripts
- generate new meditation tracks quickly
- keep the architecture flexible so the TTS engine can be replaced later

## 3. Scope

### In scope

- text-to-speech generation from JSON segments
- voice cloning from reference clips
- pause insertion
- audio concatenation
- optional ambient mixing
- normalization
- WAV and MP3 export
- reusable voice profile abstraction

### Out of scope for the current version

- full model fine-tuning pipeline
- automatic transcript alignment
- user authentication
- cloud object storage
- production job queue
- browser UI

## 4. System Context

ZenEngine app -> Meditation TTS Service -> Generated audio assets

The iOS app or backend sends a structured script to the service.
The service generates audio files and returns file paths or URLs.
Those assets can later be streamed, downloaded, or attached to meditation content metadata.

## 5. Architecture Overview

Main layers:

1. API layer
2. orchestration layer
3. TTS engine layer
4. audio post-processing layer
5. asset output layer

### Main components

- `main.py`
  - FastAPI entrypoint
  - validates requests
  - resolves voice profiles
  - orchestrates full audio generation

- `schemas.py`
  - request and response contracts
  - validates segment structure and pause values

- `voice_profiles.py`
  - maps logical voice names to one or more reference WAV files

- `tts_engine.py`
  - wraps Coqui XTTS v2 behind a simple engine interface
  - isolates engine-specific logic from the rest of the system

- `pause_engine.py`
  - generates exact silence clips for pause insertion

- `mixer.py`
  - concatenates files using `ffmpeg`
  - mixes ambient background
  - normalizes output
  - exports MP3

## 6. Main User Flow

1. User prepares a meditation script.
2. Script is converted into JSON segments.
3. Request is sent to `POST /generate-meditation`.
4. Service resolves the selected voice profile.
5. XTTS synthesizes each segment separately.
6. Silence clips are generated after each segment.
7. All clips are stitched in order.
8. Ambient background is mixed if requested.
9. Final audio is normalized.
10. WAV and MP3 are written to disk.
11. API returns output paths and URLs.

## 7. Voice Strategy

The current system uses voice cloning, not full model training.

That means:

- we downloaded a pretrained XTTS v2 model
- we supply one or more reference clips
- XTTS generates new speech in a similar voice

This is different from fine-tuning:

- voice cloning uses reference audio at inference time
- fine-tuning updates model behavior using a labeled dataset

For this project, the first working milestone is cloning from cleaned meditation reference clips.

## 8. Data Inputs

### Script input

Structured JSON:

- `title`
- `voice_profile`
- `language`
- `segments[]`
  - `text`
  - `pause_after_ms`

### Voice input

- one or more clean WAV reference clips
- grouped into a reusable profile such as `body_scan_calm`

### Optional input

- ambient track path

## 9. Outputs

- normalized WAV file
- MP3 export
- metadata response containing:
  - job id
  - title
  - file paths
  - URLs
  - segment count
  - total pause duration

## 10. Non-Functional Requirements

- modularity: swap XTTS later for Fish Speech or another engine
- determinism in stitching: segment order and pause placement must be exact
- operational simplicity: run locally on Python 3.11 and `ffmpeg`
- observability: errors surfaced through HTTP responses and logs
- content quality: acceptable pacing and naturalness for guided meditation

## 11. Risks

- cloned voice may still sound synthetic on longer passages
- line-by-line segmentation can sound stitched if the script is over-split
- CPU-only inference is slow
- model compatibility can break across `torch` and `transformers` versions
- fine-tuning data quality is critical if training is added later

## 12. Future Enhancements

- add a formal fine-tuning pipeline
- cache speaker conditioning latents
- add background job queue for long renders
- upload outputs to object storage
- support multiple ambient presets
- add quality scoring and preview generation
- add transcript-aware segmentation

