from typing import Optional, List, Dict
from pydantic import BaseModel, Field
from enum import Enum
import uuid
from .provenance import Provenance

class DimensionScore(BaseModel):
    score: int = Field(ge=0, le=2)
    reason: str

class JudgeType(str, Enum):
    CLICHE = "cliche"
    MALAYALAM = "malayalam"
    VOICE = "voice"
    FRESHNESS = "freshness"
    SHAREABILITY = "shareability"
    FINAL_EDITOR = "final_editor"

class JudgeEvaluation(BaseModel):
    id: str = Field(default_factory=lambda: f"eval_{uuid.uuid4().hex[:8]}")
    candidate_id: str
    judge_type: JudgeType
    provider: str
    model_name: str
    pass_check: bool
    dimensions: Dict[str, DimensionScore] = Field(default_factory=dict)
    critique: str
    warnings: List[str] = Field(default_factory=list)
    provenance: Optional[Provenance] = None

class DimensionalBreakdown(BaseModel):
    concrete: DimensionScore = Field(default_factory=lambda: DimensionScore(score=0, reason="Not evaluated"))
    fresh: DimensionScore = Field(default_factory=lambda: DimensionScore(score=0, reason="Not evaluated"))
    human: DimensionScore = Field(default_factory=lambda: DimensionScore(score=0, reason="Not evaluated"))
    economy: DimensionScore = Field(default_factory=lambda: DimensionScore(score=0, reason="Not evaluated"))
    interpretation: DimensionScore = Field(default_factory=lambda: DimensionScore(score=0, reason="Not evaluated"))
    shareability: DimensionScore = Field(default_factory=lambda: DimensionScore(score=0, reason="Not evaluated"))

    @property
    def total_score(self) -> int:
        return (
            self.concrete.score +
            self.fresh.score +
            self.human.score +
            self.economy.score +
            self.interpretation.score +
            self.shareability.score
        )

class ModelDisagreement(BaseModel):
    candidate_id: str
    variance: float = 0.0
    confidence_score: float = 1.0
    approvals_count: int = 0
    total_evaluators: int = 0
    disagreement_notes: List[str] = Field(default_factory=list)
