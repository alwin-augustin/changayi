import os
from typing import Type, TypeVar, List, Optional
import httpx
from pydantic import BaseModel
from .base import ModelProvider, T

class GeminiProvider(ModelProvider):
    def __init__(self, model_name: str = "gemini-2.5-flash", api_key: Optional[str] = None, base_url: Optional[str] = None):
        api_key = api_key or os.environ.get("GEMINI_API_KEY") or os.environ.get("GOOGLE_API_KEY")
        super().__init__(model_name=model_name, api_key=api_key, base_url=base_url)
        self.client = httpx.AsyncClient(timeout=60.0)

    @property
    def provider_name(self) -> str:
        return "gemini"

    async def generate(self, prompt: str, system_prompt: Optional[str] = None, temperature: float = 0.7) -> str:
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{self.model_name}:generateContent?key={self.api_key}"
        contents = []
        if system_prompt:
            contents.append({"role": "user", "parts": [{"text": f"System instruction: {system_prompt}"}]})
            contents.append({"role": "model", "parts": [{"text": "Understood."}]})
        contents.append({"role": "user", "parts": [{"text": prompt}]})

        response = await self.client.post(
            url,
            json={
                "contents": contents,
                "generationConfig": {"temperature": temperature}
            }
        )
        response.raise_for_status()
        data = response.json()
        return data["candidates"][0]["content"]["parts"][0]["text"].strip()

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
        url = f"https://generativelanguage.googleapis.com/v1beta/models/text-embedding-004:batchEmbedContents?key={self.api_key}"
        requests = [{"model": "models/text-embedding-004", "content": {"parts": [{"text": t}]}} for t in texts]
        response = await self.client.post(url, json={"requests": requests})
        response.raise_for_status()
        data = response.json()
        return [item["values"] for item in data.get("embeddings", [])]
