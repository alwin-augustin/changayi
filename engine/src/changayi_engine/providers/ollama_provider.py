import os
from typing import Type, TypeVar, List, Optional
import httpx
from pydantic import BaseModel
from .base import ModelProvider, T

class OllamaProvider(ModelProvider):
    def __init__(self, model_name: str = "gemma2:9b", api_key: Optional[str] = None, base_url: Optional[str] = None):
        base_url = base_url or os.environ.get("OLLAMA_BASE_URL", "http://localhost:11434")
        super().__init__(model_name=model_name, api_key=api_key, base_url=base_url)
        self.client = httpx.AsyncClient(base_url=self.base_url, timeout=90.0)

    @property
    def provider_name(self) -> str:
        return "ollama"

    async def generate(self, prompt: str, system_prompt: Optional[str] = None, temperature: float = 0.7) -> str:
        payload = {
            "model": self.model_name,
            "prompt": prompt,
            "stream": False,
            "options": {"temperature": temperature}
        }
        if system_prompt:
            payload["system"] = system_prompt

        response = await self.client.post("/api/generate", json=payload)
        response.raise_for_status()
        data = response.json()
        return data["response"].strip()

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
        embeddings = []
        for text in texts:
            response = await self.client.post("/api/embeddings", json={"model": self.model_name, "prompt": text})
            response.raise_for_status()
            embeddings.append(response.json().get("embedding", [0.0] * 128))
        return embeddings
