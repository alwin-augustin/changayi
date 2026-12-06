from typing import Dict, List, Optional
from pydantic import BaseModel, Field
from ..base import BaseAgent
from ...models.observation import Candidate
from ...models.evaluation import JudgeEvaluation, JudgeType, DimensionScore
from ...providers.base import ModelProvider

class ShareabilityJudgeResponse(BaseModel):
    pass_check: bool
    shareability_score: int = Field(default=2, ge=0, le=2)
    shareability_reason: str = Field(default="")
    critique: str = Field(default="")

class ShareabilityJudgeAgent(BaseAgent):
    """Evaluates 1-to-1 intimate resonance (recognition vs broadcast virality)."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"judges/shareability/{version}.md", version=version)

    async def evaluate(self, candidate: Candidate) -> JudgeEvaluation:
        user_prompt = f"Evaluate 1-to-1 shareability (would someone send this directly to one specific friend out of quiet recognition?):\n\n{candidate.text}"
        response = await self.provider.structured_generate(
            prompt=user_prompt,
            response_model=ShareabilityJudgeResponse,
            system_prompt=self.system_prompt,
            temperature=0.2
        )

        dims = {
            "shareability": DimensionScore(score=response.shareability_score, reason=response.shareability_reason)
        }

        return JudgeEvaluation(
            candidate_id=candidate.id,
            judge_type=JudgeType.SHAREABILITY,
            provider=self.provider.provider_name,
            model_name=self.provider.model_name,
            pass_check=response.pass_check,
            dimensions=dims,
            critique=response.critique,
            warnings=[],
            provenance=self.create_provenance(parent_artifact_id=candidate.id)
        )
