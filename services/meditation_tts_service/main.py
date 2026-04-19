from __future__ import annotations

import logging
import os
import shutil
import tempfile
from pathlib import Path
from uuid import uuid4

from fastapi import FastAPI, HTTPException
from fastapi.staticfiles import StaticFiles

from mixer import MixerError, concatenate_tracks, export_mp3, mix_ambient_background, normalize_audio
from pause_engine import PauseEngineError, generate_silence
from schemas import GenerateMeditationRequest, GenerateMeditationResponse, VoiceProfileResponse
from tts_engine import CoquiXTTSEngine, TTSEngineError
from voice_profiles import get_voice_profile, list_voice_profiles


logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

APP_DIR = Path(__file__).resolve().parent
GENERATED_DIR = APP_DIR / "generated"
GENERATED_DIR.mkdir(parents=True, exist_ok=True)
DEFAULT_SPEAKER_WAV = Path(os.environ["DEFAULT_SPEAKER_WAV"]) if os.environ.get("DEFAULT_SPEAKER_WAV") else None

app = FastAPI(title="ZenEngine Meditation TTS Service", version="0.1.0")
app.mount("/generated", StaticFiles(directory=GENERATED_DIR), name="generated")

tts_engine = CoquiXTTSEngine()


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/voice-profiles", response_model=list[VoiceProfileResponse])
def voice_profiles() -> list[VoiceProfileResponse]:
    return [
        VoiceProfileResponse(
            profile_id=profile.profile_id,
            title=profile.title,
            description=profile.description,
            reference_clip_count=len(profile.speaker_wavs),
        )
        for profile in list_voice_profiles()
    ]


@app.post("/generate-meditation", response_model=GenerateMeditationResponse)
def generate_meditation(payload: GenerateMeditationRequest) -> GenerateMeditationResponse:
    job_id = uuid4().hex
    job_dir = GENERATED_DIR / job_id
    job_dir.mkdir(parents=True, exist_ok=True)

    profile_speaker_wav = None
    if payload.voice_profile is not None:
        profile = get_voice_profile(payload.voice_profile)
        if profile is None:
            raise HTTPException(status_code=400, detail=f"unknown voice_profile: {payload.voice_profile}")
        profile_speaker_wav = list(profile.speaker_wavs)

    effective_speaker_wav = payload.speaker_wav or profile_speaker_wav or DEFAULT_SPEAKER_WAV
    if effective_speaker_wav is None:
        raise HTTPException(
            status_code=400,
            detail="speaker_wav is required unless voice_profile or DEFAULT_SPEAKER_WAV is configured on the server.",
        )

    if isinstance(effective_speaker_wav, list):
        missing = [str(path) for path in effective_speaker_wav if not path.exists()]
        if missing:
            raise HTTPException(status_code=400, detail=f"speaker_wav not found: {missing}")
    else:
        if not effective_speaker_wav.exists():
            raise HTTPException(status_code=400, detail=f"speaker_wav not found: {effective_speaker_wav}")

    if payload.ambient_track_path is not None and not payload.ambient_track_path.exists():
        raise HTTPException(
            status_code=400,
            detail=f"ambient_track_path not found: {payload.ambient_track_path}",
        )

    try:
        with tempfile.TemporaryDirectory(prefix="meditation_tts_") as temp_dir_name:
            temp_dir = Path(temp_dir_name)
            stitch_inputs: list[Path] = []
            pause_total_ms = 0

            for index, segment in enumerate(payload.segments):
                segment_path = temp_dir / f"segment_{index:03d}.wav"
                tts_engine.synthesize_segment(
                    text=segment.text,
                    output_path=segment_path,
                    language=payload.language,
                    speaker_wav=effective_speaker_wav,
                )
                stitch_inputs.append(segment_path)
                pause_total_ms += segment.pause_after_ms

                if segment.pause_after_ms > 0:
                    silence_path = temp_dir / f"pause_{index:03d}.wav"
                    generate_silence(duration_ms=segment.pause_after_ms, output_path=silence_path)
                    stitch_inputs.append(silence_path)

            concat_list_path = temp_dir / "concat.txt"
            stitched_path = temp_dir / "stitched.wav"
            concatenate_tracks(stitch_inputs, concat_list_path, stitched_path)

            mixed_path = stitched_path
            if payload.ambient_track_path is not None:
                mixed_path = temp_dir / "mixed.wav"
                mix_ambient_background(
                    voice_path=stitched_path,
                    ambient_path=payload.ambient_track_path,
                    output_path=mixed_path,
                    ambient_volume_db=payload.ambient_volume_db,
                )

            final_wav_path = job_dir / "meditation.wav"
            if payload.normalize_audio:
                normalize_audio(mixed_path, final_wav_path)
            else:
                shutil.copyfile(mixed_path, final_wav_path)

            final_mp3_path = job_dir / "meditation.mp3"
            export_mp3(final_wav_path, final_mp3_path)
    except (TTSEngineError, PauseEngineError, MixerError) as exc:
        logger.exception("Meditation generation failed.")
        raise HTTPException(status_code=500, detail=str(exc)) from exc
    except Exception as exc:
        logger.exception("Unexpected meditation generation failure.")
        raise HTTPException(status_code=500, detail="Unexpected meditation generation failure.") from exc

    return GenerateMeditationResponse(
        job_id=job_id,
        title=payload.title,
        wav_path=str(final_wav_path),
        mp3_path=str(final_mp3_path),
        wav_url=f"/generated/{job_id}/meditation.wav",
        mp3_url=f"/generated/{job_id}/meditation.mp3",
        segment_count=len(payload.segments),
        pause_total_ms=pause_total_ms,
    )
