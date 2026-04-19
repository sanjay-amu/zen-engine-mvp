from __future__ import annotations

from pathlib import Path
from typing import List, Optional

from pydantic import BaseModel, Field, field_validator


class MeditationSegment(BaseModel):
    text: str = Field(..., min_length=1, description="Narration text for a single segment.")
    pause_after_ms: int = Field(
        default=0,
        ge=0,
        le=120_000,
        description="Exact silence to insert after this segment in milliseconds.",
    )

    @field_validator("text")
    @classmethod
    def strip_text(cls, value: str) -> str:
        stripped = value.strip()
        if not stripped:
            raise ValueError("Segment text cannot be empty.")
        return stripped


class GenerateMeditationRequest(BaseModel):
    title: str = Field(..., min_length=1, max_length=120)
    segments: List[MeditationSegment] = Field(..., min_length=1)
    language: str = Field(default="en")
    voice_profile: Optional[str] = Field(
        default=None,
        description="Named reusable voice profile. If provided, it is used before DEFAULT_SPEAKER_WAV.",
    )
    speaker_wav: Optional[Path] = Field(
        default=None,
        description="Speaker reference wav for XTTS voice cloning. Required unless a default is configured on the server.",
    )
    ambient_track_path: Optional[Path] = Field(
        default=None,
        description="Optional local ambient audio file to mix quietly under the voice.",
    )
    ambient_volume_db: float = Field(
        default=-24.0,
        ge=-60.0,
        le=-3.0,
        description="Ambient gain in decibels before final normalization.",
    )
    normalize_audio: bool = Field(default=True)


class GenerateMeditationResponse(BaseModel):
    job_id: str
    title: str
    wav_path: str
    mp3_path: str
    wav_url: str
    mp3_url: str
    segment_count: int
    pause_total_ms: int


class VoiceProfileResponse(BaseModel):
    profile_id: str
    title: str
    description: str
    reference_clip_count: int
