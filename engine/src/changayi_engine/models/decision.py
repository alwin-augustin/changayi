from typing import Optional, List
from pydantic import BaseModel, Field
from enum import Enum
from datetime import datetime, timezone
import uuid
from .evaluation import DimensionalBreakdown, JudgeEvaluation, ModelDisagreement
from .observation import Candidate

class DecisionStatus(str, Enum):
    HIGH_CONFIDENCE = "HIGH_CONFIDENCE"
    HUMAN_REVIEW = "HUMAN_REVIEW"
    REWRITE = "REWRITE"
    REJECT = "REJECT"
    APPROVED = "APPROVED"

class EditorialDecision(BaseModel):
    id: str = Field(default_factory=lambda: f"dec_{uuid.uuid4().hex[:8]}")
    candidate_id: str
    status: DecisionStatus
    total_score: int
    breakdown: DimensionalBreakdown
    disagreement: Optional[ModelDisagreement] = None
    judge_evaluations: List[JudgeEvaluation] = Field(default_factory=list)
    summary_critique: str = ""
    human_verdict: Optional[str] = None  # approved, rejected, edited
    human_notes: Optional[str] = None
    edited_text: Optional[str] = None
    created_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))

class ContentItem(BaseModel):
    id: str
    publish_date: str
    content: str
    category: str
    tags: List[str] = Field(default_factory=list)
    presentation: Optional[str] = None
    created_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
