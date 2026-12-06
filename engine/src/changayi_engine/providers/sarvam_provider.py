import os
from typing import Type, TypeVar, List, Optional
import httpx
from pydantic import BaseModel
from .base import ModelProvider, T

class SarvamProvider(ModelProvider):
    def __init__(self, model_name: str = "sarvam-2b", api_key: Optional[str] = None, base_url: Optional[str] = None):
        api_key = api_key or os.environ.get("SARVAM_API_KEY")
        super().__init__(model_name=model_name, api_key=api_key, base_url=base_url)
        self.client = httpx.AsyncClient(
            base_url=self.base_url or "https://api.sarvam.ai",
            headers={"api-subscription-key": self.api_key} if self.api_key else {},
            timeout=60.0
        )

    @property
    def provider_name(self) -> str:
        return "sarvam"

    async def generate(self, prompt: str, system_prompt: Optional[str] = None, temperature: float = 0.7) -> str:
        messages = []
        if system_prompt:
            messages.append({"role": "system", "content": system_prompt})
        messages.append({"role": "user", "content": prompt})

        response = await self.client.post(
            "/v1/chat/completions",
            json={
                "model": self.model_name,
                "messages": messages,
                "temperature": temperature
            }
        )
        response.raise_for_status()
        data = response.json()
        return data["choices"][0]["message"]["content"].strip()

    async def structured_generate(
        self,
        prompt: str,
        response_model: Type[T],
        system_prompt: Optional[str] = None,
        temperature: float = 0.3
    ) -> T:
        schema = response_model.model_json_schema()
        full_system = (system_prompt or "") + f"\n\nRespond strictly with valid JSON conforming to this schema:\n{schema}"
        raw_text = await self.generate(prompt, system_prompt=full_system, temperature=temperature)
        data = self._extract_json(raw_text)
        return response_model.model_validate(data)

    async def get_embeddings(self, texts: List[str]) -> List[List[float]]:
        return [[0.0] * 128 for _ in texts]
