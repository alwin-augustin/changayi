from typing import Dict, List, Optional
from pydantic import BaseModel, Field
from ..base import BaseAgent
from ...models.observation import Candidate
from ...models.evaluation import JudgeEvaluation, JudgeType, DimensionScore
from ...providers.base import ModelProvider

class FreshnessJudgeResponse(BaseModel):
    pass_check: bool
    fresh_score: int = Field(default=2, ge=0, le=2)
    fresh_reason: str = Field(default="")
    critique: str = Field(default="")

class FreshnessJudgeAgent(BaseAgent):
    """Detects conceptual repetition, overused metaphors, and semantic duplicates."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"judges/freshness/{version}.md", version=version)

    async def evaluate(self, candidate: Candidate, context_notes: Optional[str] = None) -> JudgeEvaluation:
        user_prompt = f"Evaluate the freshness and novelty of this observation. Has this idea been repeated often in literature/quotes?\n\n{candidate.text}"
        if context_notes:
            user_prompt += f"\n\nContext notes on existing similar items:\n{context_notes}"

        response = await self.provider.structured_generate(
            prompt=user_prompt,
            response_model=FreshnessJudgeResponse,
            system_prompt=self.system_prompt,
            temperature=0.2
        )

        dims = {
            "fresh": DimensionScore(score=response.fresh_score, reason=response.fresh_reason)
        }

        return JudgeEvaluation(
            candidate_id=candidate.id,
            judge_type=JudgeType.FRESHNESS,
            provider=self.provider.provider_name,
            model_name=self.provider.model_name,
            pass_check=response.pass_check,
            dimensions=dims,
            critique=response.critique,
            warnings=[],
            provenance=self.create_provenance(parent_artifact_id=candidate.id)
        )
