from typing import List, Optional
from pydantic import BaseModel, Field
from .base import BaseAgent
from ..models.observation import RawObservation
from ..providers.base import ModelProvider

class ObserverResponse(BaseModel):
    observations: List[RawObservation] = Field(default_factory=list)

class ObserverAgent(BaseAgent):
    """Generates RAW physical observations from everyday Kerala / daily life."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"observer/{version}.md", version=version)

    async def observe(self, topic: Optional[str] = None, count: int = 5) -> List[RawObservation]:
        user_prompt = f"Generate {count} raw, concrete everyday observations."
        if topic:
            user_prompt += f" Focus on the subject domain: {topic}."
        user_prompt += " Strictly avoid moral lessons, advice, or wisdom. Ground every detail in physical reality."

        response = await self.provider.structured_generate(
            prompt=user_prompt,
            response_model=ObserverResponse,
            system_prompt=self.system_prompt,
            temperature=0.7
        )

        for obs in response.observations:
            obs.provenance = self.create_provenance()
        return response.observations
