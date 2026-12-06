from typing import List, Optional
from pydantic import BaseModel, Field
from .base import BaseAgent
from ..models.observation import Candidate
from ..providers.base import ModelProvider

class ClassificationResponse(BaseModel):
    category: str
    tags: List[str] = Field(default_factory=list)
    rationale: Optional[str] = None

class TaxonomyClassifierAgent(BaseAgent):
    """Classifies an observation into one of 6 canonical categories and generates tags."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"classifier/{version}.md", version=version)

    async def classify(self, candidate: Candidate) -> Candidate:
        user_prompt = f"Classify this Changayi observation into one of (notice, perspective, relief, continue, wonder, smile):\n\n{candidate.text}"
        response = await self.provider.structured_generate(
            prompt=user_prompt,
            response_model=ClassificationResponse,
            system_prompt=self.system_prompt,
            temperature=0.1
        )
        candidate.category = response.category.lower().strip()
        candidate.tags = response.tags
        return candidate
