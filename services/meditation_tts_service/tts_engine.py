from __future__ import annotations

import logging
from abc import ABC, abstractmethod
from pathlib import Path
from typing import Optional, Sequence


logger = logging.getLogger(__name__)


class TTSEngineError(RuntimeError):
    pass


class BaseTTSEngine(ABC):
    @abstractmethod
    def synthesize_segment(
        self,
        *,
        text: str,
        output_path: Path,
        language: str,
        speaker_wav: Optional[Path | Sequence[Path]] = None,
    ) -> Path:
        """Render a single segment to a wav file and return its path."""


class CoquiXTTSEngine(BaseTTSEngine):
    def __init__(self, model_name: str = "tts_models/multilingual/multi-dataset/xtts_v2") -> None:
        self.model_name = model_name
        self._model = None

    def _load_model(self):
        if self._model is None:
            try:
                self._prepare_torch_for_xtts()
                from TTS.api import TTS
            except ImportError as exc:
                raise TTSEngineError(
                    "Coqui TTS is not installed. Install dependencies from requirements.txt first."
                ) from exc

            logger.info("Loading Coqui XTTS model: %s", self.model_name)
            self._model = TTS(self.model_name)
        return self._model

    @staticmethod
    def _prepare_torch_for_xtts() -> None:
        """
        XTTS checkpoints still rely on torch.load defaults from before PyTorch
        changed `weights_only` to True. Force the previous behavior for this process.
        """
        import torch

        original_torch_load = torch.load

        if getattr(original_torch_load, "_xtts_compat_wrapped", False):
            return

        def compat_torch_load(*args, **kwargs):
            kwargs.setdefault("weights_only", False)
            return original_torch_load(*args, **kwargs)

        compat_torch_load._xtts_compat_wrapped = True  # type: ignore[attr-defined]
        torch.load = compat_torch_load

    def synthesize_segment(
        self,
        *,
        text: str,
        output_path: Path,
        language: str,
        speaker_wav: Optional[Path | Sequence[Path]] = None,
    ) -> Path:
        model = self._load_model()
        output_path.parent.mkdir(parents=True, exist_ok=True)

        kwargs = {
            "text": text,
            "language": language,
            "file_path": str(output_path),
        }
        if speaker_wav is not None:
            if isinstance(speaker_wav, (list, tuple)):
                kwargs["speaker_wav"] = [str(path) for path in speaker_wav]
            else:
                kwargs["speaker_wav"] = str(speaker_wav)

        try:
            model.tts_to_file(**kwargs)
        except Exception as exc:
            raise TTSEngineError(f"XTTS synthesis failed for segment: {text[:48]!r}") from exc

        return output_path
