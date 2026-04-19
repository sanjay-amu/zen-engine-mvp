from __future__ import annotations

import shutil
import subprocess
from pathlib import Path


class PauseEngineError(RuntimeError):
    pass


def ensure_ffmpeg() -> str:
    ffmpeg_path = shutil.which("ffmpeg")
    if ffmpeg_path is None:
        raise PauseEngineError("ffmpeg is required but was not found on PATH.")
    return ffmpeg_path


def generate_silence(
    *,
    duration_ms: int,
    output_path: Path,
    sample_rate: int = 24_000,
    channels: int = 1,
) -> Path:
    output_path.parent.mkdir(parents=True, exist_ok=True)

    if duration_ms == 0:
        output_path.touch(exist_ok=True)
        return output_path

    ffmpeg_path = ensure_ffmpeg()
    duration_seconds = duration_ms / 1000.0
    command = [
        ffmpeg_path,
        "-y",
        "-f",
        "lavfi",
        "-i",
        f"anullsrc=r={sample_rate}:cl={'mono' if channels == 1 else 'stereo'}",
        "-t",
        f"{duration_seconds:.3f}",
        "-ac",
        str(channels),
        "-ar",
        str(sample_rate),
        str(output_path),
    ]

    completed = subprocess.run(command, capture_output=True, text=True)
    if completed.returncode != 0:
        raise PauseEngineError(
            f"ffmpeg silence generation failed: {completed.stderr.strip() or completed.stdout.strip()}"
        )

    return output_path
