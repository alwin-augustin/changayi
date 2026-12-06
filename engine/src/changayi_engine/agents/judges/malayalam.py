from typing import Dict, List, Optional
from pydantic import BaseModel, Field
from ..base import BaseAgent
from ...models.observation import Candidate
from ...models.evaluation import JudgeEvaluation, JudgeType, DimensionScore
from ...providers.base import ModelProvider

class MalayalamJudgeResponse(BaseModel):
    pass_check: bool
    naturalness_rating: str = Field(default="high")
    translationese_detected: bool = Field(default=False)
    human_score: int = Field(default=2, ge=0, le=2)
    human_reason: str = Field(default="")
    economy_score: int = Field(default=2, ge=0, le=2)
    economy_reason: str = Field(default="")
    critique: str = Field(default="")

class MalayalamJudgeAgent(BaseAgent):
    """Evaluates natural Malayalam syntax, spoken cadence, idioms, and anti-translationese."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"judges/malayalam/{version}.md", version=version)

    async def evaluate(self, candidate: Candidate) -> JudgeEvaluation:
        user_prompt = f"Evaluate the Malayalam naturalness, literary rhythm, and syntax of this candidate:\n\n{candidate.text}"
        response = await self.provider.structured_generate(
            prompt=user_prompt,
            response_model=MalayalamJudgeResponse,
            system_prompt=self.system_prompt,
            temperature=0.2
        )

        dims = {
            "human": DimensionScore(score=response.human_score, reason=response.human_reason),
            "economy": DimensionScore(score=response.economy_score, reason=response.economy_reason)
        }

        warnings = []
        if response.translationese_detected:
            warnings.append("Translationese syntax detected")

        return JudgeEvaluation(
            candidate_id=candidate.id,
            judge_type=JudgeType.MALAYALAM,
            provider=self.provider.provider_name,
            model_name=self.provider.model_name,
            pass_check=response.pass_check,
            dimensions=dims,
            critique=response.critique,
            warnings=warnings,
            provenance=self.create_provenance(parent_artifact_id=candidate.id)
        )
