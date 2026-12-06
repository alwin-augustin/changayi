from typing import Optional
from pathlib import Path
from ..providers.base import ModelProvider
from ..models.provenance import Provenance
from ..config import cfg

class BaseAgent:
    """Base agent managing versioned prompt templates and provenance metadata."""

    def __init__(self, provider: ModelProvider, prompt_path: str, version: str = "v1"):
        self.provider = provider
        self.prompt_path = prompt_path
        self.version = version
        self.system_prompt = self._load_prompt()

    def _load_prompt(self) -> str:
        path = cfg.prompts_dir / self.prompt_path
        if path.exists():
            with open(path, "r", encoding="utf-8") as f:
                return f.read().strip()
        return ""

    def create_provenance(self, parent_artifact_id: Optional[str] = None) -> Provenance:
        return Provenance(
            provider=self.provider.provider_name,
            model_name=self.provider.model_name,
            prompt_version=self.version,
            parent_artifact_id=parent_artifact_id
        )
