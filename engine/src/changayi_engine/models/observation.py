from typing import Optional, List
from pydantic import BaseModel, Field
import uuid
from .provenance import Provenance

class RawObservation(BaseModel):
    id: str = Field(default_factory=lambda: f"raw_{uuid.uuid4().hex[:8]}")
    topic: str
    physical_setting: str
    observation_detail: str
    emotional_resonance: Optional[str] = None
    provenance: Optional[Provenance] = None

class ObservationAngle(BaseModel):
    id: str = Field(default_factory=lambda: f"angle_{uuid.uuid4().hex[:8]}")
    raw_observation_id: str
    angle_title: str
    physical_fact: str
    emergent_perspective: str
    forbidden_explanation: str
    provenance: Optional[Provenance] = None

class Candidate(BaseModel):
    id: str = Field(default_factory=lambda: f"cand_{uuid.uuid4().hex[:8]}")
    angle_id: Optional[str] = None
    raw_observation_id: Optional[str] = None
    text: str
    word_count: int = 0
    line_count: int = 0
    category: Optional[str] = None
    tags: List[str] = Field(default_factory=list)
    provenance: Optional[Provenance] = None

    def model_post_init(self, __context):
        if not self.word_count:
            self.word_count = len(self.text.split())
        if not self.line_count:
            lines = [l for l in self.text.splitlines() if l.strip()]
            self.line_count = len(lines)
