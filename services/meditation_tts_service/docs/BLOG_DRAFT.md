# How I Built a Meditation Voice Generation System with Coqui XTTS v2

I wanted a way to create guided meditation audio without manually recording every session.
The goal was simple: write a meditation script, choose a calm voice profile, and generate a polished audio track.

I built that system as a small Python service using FastAPI, Coqui XTTS v2, PyTorch, and `ffmpeg`.

## The Problem

Meditation apps need a lot of audio content.
Recording real narration for every script takes time, money, and editing effort.

I wanted a workflow that could:

- take text as input
- generate a calm meditation voice
- preserve intentional pauses
- export a final audio asset that sounded close to production-ready

## The Core Idea

Instead of training a model from scratch, I started with an open-source pretrained model: Coqui XTTS v2.

That gave me two big advantages:

1. I could generate speech immediately.
2. I could clone a voice from reference audio clips without doing full fine-tuning first.

This was an important lesson.

There are two different things people often mix together:

- using a pretrained TTS model with voice cloning
- actually training or fine-tuning the model

In my first working version, I did not fine-tune the model.
I downloaded XTTS v2, prepared clean reference clips, and used those clips to clone a calm meditation-style voice during inference.

## The Tech Stack

Here is the stack I used:

- Python 3.11
- FastAPI for the API service
- Pydantic for request validation
- Coqui `TTS` for the XTTS wrapper
- Coqui XTTS v2 as the speech model
- PyTorch as the deep learning runtime
- Hugging Face `transformers` as part of the model stack
- `ffmpeg` for concatenation, silence insertion, mixing, normalization, and MP3 export

## What PyTorch and Transformers Were Doing

PyTorch was the engine running the model.
It handled:

- loading model weights
- tensor math
- inference
- and, if needed later, fine-tuning

Transformers was part of the XTTS model stack because XTTS uses transformer-based sequence modeling.
In simple terms, it helps the model map text and speaker conditioning into speech-related representations.

So:

- `transformers` helps define important model behavior
- `torch` executes the actual neural network math

## High-Level Architecture

I split the system into a few modules:

- `main.py` for the FastAPI endpoints and workflow orchestration
- `schemas.py` for input and output validation
- `tts_engine.py` for the XTTS adapter
- `pause_engine.py` for exact silence generation
- `mixer.py` for `ffmpeg`-based stitching and post-processing
- `voice_profiles.py` for reusable reference voice profiles

The API accepts a JSON payload like this:

```json
{
  "title": "Morning Grounding",
  "voice_profile": "body_scan_calm",
  "language": "en",
  "segments": [
    { "text": "Find a comfortable seat.", "pause_after_ms": 2500 },
    { "text": "Let your shoulders soften.", "pause_after_ms": 3000 }
  ],
  "normalize_audio": true
}
```

Each segment is generated separately, then silence is inserted after each one, and finally all the audio is stitched into one WAV and one MP3.

## The Real Work Was Data Preparation

The most important part was not the code.
It was preparing usable voice reference data.

I started by collecting meditation audio files and transcripts.
Then I:

1. converted MP3 files to WAV
2. split long recordings into shorter clips
3. aligned clips with transcript text
4. cleaned the dataset to keep only good clips
5. selected a handful of strong reference clips for one calm voice profile

That became my first reusable profile: `body_scan_calm`.

This is a key point for anyone writing about AI audio systems:

the quality of your output depends heavily on the quality of your reference data and segmentation.

## What Counted as “Training” in My Work

If I describe the project honestly, there were really two different training-related activities:

### 1. System training in the loose engineering sense

This included:

- choosing source audio
- cleaning clips
- aligning scripts
- testing voice references
- tuning segmentation
- tuning pause timing

This improved output quality, but it did not change model weights.

### 2. Model training in the strict ML sense

This would mean:

- preparing a one-speaker dataset
- creating precise transcript manifests
- running a fine-tuning recipe
- saving checkpoints
- loading a fine-tuned model later

I have not done that second part yet.
The current system uses pretrained XTTS with reference-based voice cloning.

## The Pipeline I Implemented

The end-to-end generation flow works like this:

1. write or import a meditation script
2. break it into semantically meaningful segments
3. attach a pause duration after each segment
4. choose a voice profile backed by clean reference clips
5. call the generation API
6. synthesize each segment with XTTS
7. generate silence files for pauses
8. stitch everything with `ffmpeg`
9. optionally mix ambient sound
10. normalize and export WAV + MP3

## What I Learned About Naturalness

The first version worked, but it sounded too stitched because I split the script line by line.

The second version improved a lot when I grouped lines into longer meditation phrases.

The third version improved again when I:

- rewrote a few lines to be more TTS-friendly
- added punctuation for breathing and phrasing
- slowed the pauses around reflective questions

That was one of the biggest practical lessons:

for meditation audio, script segmentation is almost as important as the model itself.

## If I Fine-Tune Later

The next step would be real fine-tuning.

That would require:

- one speaker only
- clean, consistent recording quality
- short WAV clips
- highly accurate transcripts
- a manifest file
- XTTS-compatible training scripts

At that point, I could write a second blog post specifically about:

- dataset formatting
- training configs
- checkpointing
- evaluation
- and how fine-tuning compares to simple cloning

## What I Would Tell Other Builders

If you want a working meditation voice pipeline quickly:

1. do not start with model training
2. start with a pretrained XTTS-style model
3. create a clean single-speaker reference set
4. build a reusable voice profile abstraction
5. spend time on script segmentation and pauses
6. only fine-tune if cloning quality is still not enough

That path gets you to real output much faster.

## Conclusion

The project taught me that building an AI voice system is only partly about the model.
The rest is system design, data cleaning, segmentation, audio engineering, and iteration.

I now have a service that can take meditation text and generate a cloned calm narration voice as WAV and MP3.
The next milestone is to decide whether better reference curation is enough, or whether the project truly needs fine-tuning.

