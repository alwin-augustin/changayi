from typing import List
from pydantic import BaseModel, Field
from .base import BaseAgent
from ..models.observation import ObservationAngle, Candidate
from ..providers.base import ModelProvider

class WriterResponse(BaseModel):
    candidates: List[Candidate] = Field(default_factory=list)

class WriterAgent(BaseAgent):
    """Turns an observation angle into candidate Changayi verse observations in Malayalam."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"writer/{version}.md", version=version)

    async def draft_candidates(self, angle: ObservationAngle, count: int = 3) -> List[Candidate]:
        user_prompt = (
            f"Angle Title: {angle.angle_title}\n"
            f"Physical Fact: {angle.physical_fact}\n"
            f"Emergent Perspective: {angle.emergent_perspective}\n"
            f"Forbidden Explanation: {angle.forbidden_explanation}\n\n"
            f"Write {count} different Malayalam candidate observations in the Changayi verse style."
        )

        response = await self.provider.structured_generate(
            prompt=user_prompt,
            response_model=WriterResponse,
            system_prompt=self.system_prompt,
            temperature=0.7
        )

        for cand in response.candidates:
            cand.angle_id = angle.id
            cand.raw_observation_id = angle.raw_observation_id
            cand.provenance = self.create_provenance(parent_artifact_id=angle.id)
        return response.candidates
