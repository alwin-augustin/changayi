from typing import Dict, List, Optional
from pydantic import BaseModel, Field
from ..base import BaseAgent
from ...models.observation import Candidate
from ...models.evaluation import JudgeEvaluation, JudgeType, DimensionScore
from ...providers.base import ModelProvider

class ClicheJudgeResponse(BaseModel):
    pass_check: bool
    cliche_detected: List[str] = Field(default_factory=list)
    concrete_score: int = Field(default=2, ge=0, le=2)
    concrete_reason: str = Field(default="")
    fresh_score: int = Field(default=2, ge=0, le=2)
    fresh_reason: str = Field(default="")
    critique: str = Field(default="")

class ClicheJudgeAgent(BaseAgent):
    """Aggressively detects generic inspiration, advice, and predictable metaphors."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"judges/cliche/{version}.md", version=version)

    async def evaluate(self, candidate: Candidate) -> JudgeEvaluation:
        user_prompt = f"Evaluate this Malayalam candidate for clichés, advice, and motivational preachiness:\n\n{candidate.text}"
        response = await self.provider.structured_generate(
            prompt=user_prompt,
            response_model=ClicheJudgeResponse,
            system_prompt=self.system_prompt,
            temperature=0.2
        )

        dims = {
            "concrete": DimensionScore(score=response.concrete_score, reason=response.concrete_reason),
            "fresh": DimensionScore(score=response.fresh_score, reason=response.fresh_reason)
        }

        return JudgeEvaluation(
            candidate_id=candidate.id,
            judge_type=JudgeType.CLICHE,
            provider=self.provider.provider_name,
            model_name=self.provider.model_name,
            pass_check=response.pass_check,
            dimensions=dims,
            critique=response.critique,
            warnings=response.cliche_detected,
            provenance=self.create_provenance(parent_artifact_id=candidate.id)
        )
