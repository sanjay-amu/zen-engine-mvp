from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Sequence


@dataclass(frozen=True)
class VoiceProfile:
    profile_id: str
    title: str
    description: str
    speaker_wavs: Sequence[Path]


YOGA_AUDIO_ROOT = Path("/Users/sanjaymishra/Projects/YogaAudio")
BODY_SCAN_CLEAN_ROOT = YOGA_AUDIO_ROOT / "datasets" / "body_scan_meditation_clean" / "clips"


VOICE_PROFILES: dict[str, VoiceProfile] = {
    "body_scan_calm": VoiceProfile(
        profile_id="body_scan_calm",
        title="Body Scan Calm",
        description="Calm guided body-scan narration profile built from cleaned meditation clips.",
        speaker_wavs=[
            BODY_SCAN_CLEAN_ROOT / "body_scan_meditation_clean_001.wav",
            BODY_SCAN_CLEAN_ROOT / "body_scan_meditation_clean_009.wav",
            BODY_SCAN_CLEAN_ROOT / "body_scan_meditation_clean_012.wav",
            BODY_SCAN_CLEAN_ROOT / "body_scan_meditation_clean_014.wav",
        ],
    ),
}


def list_voice_profiles() -> list[VoiceProfile]:
    return list(VOICE_PROFILES.values())


def get_voice_profile(profile_id: str) -> VoiceProfile | None:
    return VOICE_PROFILES.get(profile_id)
