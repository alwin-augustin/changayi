import os
from typing import Type, TypeVar, List, Optional
import httpx
from pydantic import BaseModel
from .base import ModelProvider, T

class AnthropicProvider(ModelProvider):
    def __init__(self, model_name: str = "claude-3-5-sonnet-latest", api_key: Optional[str] = None, base_url: Optional[str] = None):
        api_key = api_key or os.environ.get("ANTHROPIC_API_KEY")
        super().__init__(model_name=model_name, api_key=api_key, base_url=base_url)
        self.client = httpx.AsyncClient(
            base_url=self.base_url or "https://api.anthropic.com/v1",
            headers={
                "x-api-key": self.api_key or "",
                "anthropic-version": "2023-06-01",
                "content-type": "application/json"
            },
            timeout=60.0
        )

    @property
    def provider_name(self) -> str:
        return "anthropic"

    async def generate(self, prompt: str, system_prompt: Optional[str] = None, temperature: float = 0.7) -> str:
        payload = {
            "model": self.model_name,
            "max_tokens": 2000,
            "messages": [{"role": "user", "content": prompt}],
            "temperature": temperature
        }
        if system_prompt:
            payload["system"] = system_prompt

        response = await self.client.post("/messages", json=payload)
        response.raise_for_status()
        data = response.json()
        return data["content"][0]["text"].strip()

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
