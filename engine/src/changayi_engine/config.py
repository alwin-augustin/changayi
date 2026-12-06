import os
from pathlib import Path
from typing import Dict, Any, List, Optional
import yaml
from pydantic import BaseModel, Field
from dotenv import load_dotenv

load_dotenv()

class ThresholdConfig(BaseModel):
    strong_candidate_min: int = 10
    human_review_min: int = 8
    rewrite_min: int = 6
    mandatory_concrete_min: int = 1
    mandatory_fresh_min: int = 1

class ConsensusConfig(BaseModel):
    high_confidence_ratio: float = 0.8
    human_review_ratio: float = 0.5
    max_variance_for_consensus: float = 1.5

class EvaluationAssignment(BaseModel):
    primary: str = "anthropic"
    fallback: str = "gemini"

class ModelConfig(BaseModel):
    generation_providers: List[str] = Field(default_factory=lambda: ["anthropic", "openai", "gemini"])
    evaluation: Dict[str, EvaluationAssignment] = Field(default_factory=dict)
    tiers: Dict[str, Dict[str, str]] = Field(default_factory=dict)

class AppConfig(BaseModel):
    version: str = "1.0.0"
    thresholds: ThresholdConfig = Field(default_factory=ThresholdConfig)
    consensus: ConsensusConfig = Field(default_factory=ConsensusConfig)
    topic_saturation_limits: Dict[str, int] = Field(default_factory=dict)
    models: ModelConfig = Field(default_factory=ModelConfig)

    # Paths
    base_dir: Path = Field(default_factory=lambda: Path(__file__).parent.parent.parent.resolve())
    data_dir: Path = Field(default_factory=lambda: Path(__file__).parent.parent.parent.resolve() / "data")
    prompts_dir: Path = Field(default_factory=lambda: Path(__file__).parent.parent.parent.resolve() / "prompts")
    bible_dir: Path = Field(default_factory=lambda: Path(__file__).parent.parent.parent.resolve() / "bible")
    benchmark_dir: Path = Field(default_factory=lambda: Path(__file__).parent.parent.parent.resolve() / "benchmark")

    @classmethod
    def load(cls, config_path: Optional[str] = None) -> "AppConfig":
        if config_path is None:
            config_path = os.environ.get("CHANGAYI_CONFIG_PATH", "config.yaml")
        
        path = Path(config_path)
        if not path.is_absolute():
            # Check relative to engine directory
            engine_dir = Path(__file__).parent.parent.parent.resolve()
            if (engine_dir / config_path).exists():
                path = engine_dir / config_path

        if path.exists():
            with open(path, "r", encoding="utf-8") as f:
                data = yaml.safe_load(f) or {}
                return cls(**data)
        return cls()

cfg = AppConfig.load()
