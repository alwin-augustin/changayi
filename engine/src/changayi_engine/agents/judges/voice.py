from typing import Dict, List, Optional
from pydantic import BaseModel, Field
from ..base import BaseAgent
from ...models.observation import Candidate
from ...models.evaluation import JudgeEvaluation, JudgeType, DimensionScore
from ...providers.base import ModelProvider

class VoiceJudgeResponse(BaseModel):
    pass_check: bool
    voice_alignment: str = Field(default="canonical_changayi")
    human_score: int = Field(default=2, ge=0, le=2)
    human_reason: str = Field(default="")
    interpretation_score: int = Field(default=2, ge=0, le=2)
    interpretation_reason: str = Field(default="")
    critique: str = Field(default="")

class VoiceJudgeAgent(BaseAgent):
    """Evaluates voice alignment with ContentBible.md: thoughtful friend vs guru/coach/therapist."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"judges/voice/{version}.md", version=version)

    async def evaluate(self, candidate: Candidate) -> JudgeEvaluation:
        user_prompt = f"Evaluate whether this candidate sounds like a quiet thoughtful friend or an instructional guru/therapist:\n\n{candidate.text}"
        response = await self.provider.structured_generate(
            prompt=user_prompt,
            response_model=VoiceJudgeResponse,
            system_prompt=self.system_prompt,
            temperature=0.2
        )

        dims = {
            "human": DimensionScore(score=response.human_score, reason=response.human_reason),
            "interpretation": DimensionScore(score=response.interpretation_score, reason=response.interpretation_reason)
        }

        return JudgeEvaluation(
            candidate_id=candidate.id,
            judge_type=JudgeType.VOICE,
            provider=self.provider.provider_name,
            model_name=self.provider.model_name,
            pass_check=response.pass_check,
            dimensions=dims,
            critique=response.critique,
            warnings=[f"Voice alignment: {response.voice_alignment}"] if response.voice_alignment != "canonical_changayi" else [],
            provenance=self.create_provenance(parent_artifact_id=candidate.id)
        )
