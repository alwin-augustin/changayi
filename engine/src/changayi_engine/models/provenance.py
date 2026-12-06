from datetime import datetime, timezone
from typing import Optional
from pydantic import BaseModel, Field
import uuid

class Provenance(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    provider: str
    model_name: str
    prompt_version: str = "v1"
    bible_version: str = "v1.0"
    pipeline_version: str = "1.0.0"
    parent_artifact_id: Optional[str] = None
    created_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))

class ModelRun(BaseModel):
    run_id: str
    provider: str
    model_name: str
    stage: str
    prompt_tokens: Optional[int] = None
    completion_tokens: Optional[int] = None
    latency_ms: Optional[float] = None
    success: bool = True
    error_message: Optional[str] = None
    timestamp: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
