from __future__ import annotations

import shutil
import subprocess
from pathlib import Path
from typing import Iterable, Sequence


class MixerError(RuntimeError):
    pass


def _ensure_ffmpeg() -> str:
    ffmpeg_path = shutil.which("ffmpeg")
    if ffmpeg_path is None:
        raise MixerError("ffmpeg is required but was not found on PATH.")
    return ffmpeg_path


def _run_ffmpeg(command: Sequence[str]) -> None:
    completed = subprocess.run(command, capture_output=True, text=True)
    if completed.returncode != 0:
        raise MixerError(completed.stderr.strip() or completed.stdout.strip() or "ffmpeg command failed.")


def concatenate_tracks(inputs: Iterable[Path], concat_list_path: Path, output_path: Path) -> Path:
    files = list(inputs)
    if not files:
        raise MixerError("No audio inputs were provided for concatenation.")

    concat_list_path.parent.mkdir(parents=True, exist_ok=True)
    concat_list_path.write_text(
        "".join(f"file '{path.resolve().as_posix()}'\n" for path in files),
        encoding="utf-8",
    )

    ffmpeg_path = _ensure_ffmpeg()
    command = [
        ffmpeg_path,
        "-y",
        "-f",
        "concat",
        "-safe",
        "0",
        "-i",
        str(concat_list_path),
        "-c:a",
        "pcm_s16le",
        "-ar",
        "24000",
        "-ac",
        "1",
        str(output_path),
    ]
    _run_ffmpeg(command)
    return output_path


def mix_ambient_background(
    *,
    voice_path: Path,
    ambient_path: Path,
    output_path: Path,
    ambient_volume_db: float,
) -> Path:
    ffmpeg_path = _ensure_ffmpeg()
    command = [
        ffmpeg_path,
        "-y",
        "-stream_loop",
        "-1",
        "-i",
        str(ambient_path),
        "-i",
        str(voice_path),
        "-filter_complex",
        f"[0:a]volume={ambient_volume_db}dB[a0];[a0][1:a]amix=inputs=2:duration=shortest:dropout_transition=0",
        "-c:a",
        "pcm_s16le",
        str(output_path),
    ]
    _run_ffmpeg(command)
    return output_path


def normalize_audio(input_path: Path, output_path: Path) -> Path:
    ffmpeg_path = _ensure_ffmpeg()
    command = [
        ffmpeg_path,
        "-y",
        "-i",
        str(input_path),
        "-af",
        "loudnorm=I=-16:TP=-1.5:LRA=11",
        "-c:a",
        "pcm_s16le",
        str(output_path),
    ]
    _run_ffmpeg(command)
    return output_path


def export_mp3(input_path: Path, output_path: Path, bitrate: str = "192k") -> Path:
    ffmpeg_path = _ensure_ffmpeg()
    command = [
        ffmpeg_path,
        "-y",
        "-i",
        str(input_path),
        "-codec:a",
        "libmp3lame",
        "-b:a",
        bitrate,
        str(output_path),
    ]
    _run_ffmpeg(command)
    return output_path
