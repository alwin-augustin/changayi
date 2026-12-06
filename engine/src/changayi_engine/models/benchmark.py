from typing import List, Dict, Optional
from pydantic import BaseModel, Field

class BenchmarkExample(BaseModel):
    id: str
    text: str
    label: str  # gold, good, rewrite, reject
    category: Optional[str] = None
    needs_human_label: bool = False
    reasons: List[str] = Field(default_factory=list)
    dimensions: Dict[str, int] = Field(default_factory=dict)

class BenchmarkResult(BaseModel):
    example_id: str
    expected_label: str
    predicted_label: str
    predicted_score: int
    match: bool
    evaluation_notes: str
