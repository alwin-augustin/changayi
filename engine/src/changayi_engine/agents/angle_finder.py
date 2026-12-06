from typing import List
from pydantic import BaseModel, Field
from .base import BaseAgent
from ..models.observation import RawObservation, ObservationAngle
from ..providers.base import ModelProvider

class AngleFinderResponse(BaseModel):
    angles: List[ObservationAngle] = Field(default_factory=list)

class AngleFinderAgent(BaseAgent):
    """Identifies 3 to 6 genuinely distinct, unusual angles for a raw observation."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"angle_finder/{version}.md", version=version)

    async def find_angles(self, raw_obs: RawObservation) -> List[ObservationAngle]:
        user_prompt = (
            f"Raw Observation ID: {raw_obs.id}\n"
            f"Topic: {raw_obs.topic}\n"
            f"Setting: {raw_obs.physical_setting}\n"
            f"Detail: {raw_obs.observation_detail}\n\n"
            "Identify 3 to 5 distinct, quiet angles for this observation. Distinguish physical fact, emergent perspective, and what must remain unspoken."
        )

        response = await self.provider.structured_generate(
            prompt=user_prompt,
            response_model=AngleFinderResponse,
            system_prompt=self.system_prompt,
            temperature=0.6
        )

        for angle in response.angles:
            angle.raw_observation_id = raw_obs.id
            angle.provenance = self.create_provenance(parent_artifact_id=raw_obs.id)
        return response.angles
