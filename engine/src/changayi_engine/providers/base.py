from abc import ABC, abstractmethod
from typing import Type, TypeVar, List, Optional
from pydantic import BaseModel
import json
import re

T = TypeVar("T", bound=BaseModel)

class ModelProvider(ABC):
    """Abstract base class for all LLM providers."""

    def __init__(self, model_name: str, api_key: Optional[str] = None, base_url: Optional[str] = None):
        self.model_name = model_name
        self.api_key = api_key
        self.base_url = base_url

    @property
    @abstractmethod
    def provider_name(self) -> str:
        """Identifier of the provider (e.g. openai, anthropic, gemini, sarvam, ollama, mock)."""
        pass

    @abstractmethod
    async def generate(self, prompt: str, system_prompt: Optional[str] = None, temperature: float = 0.7) -> str:
        """Generate raw text given a prompt."""
        pass

    @abstractmethod
    async def structured_generate(
        self,
        prompt: str,
        response_model: Type[T],
        system_prompt: Optional[str] = None,
        temperature: float = 0.3
    ) -> T:
        """Generate structured data conforming to a Pydantic model."""
        pass

    @abstractmethod
    async def get_embeddings(self, texts: List[str]) -> List[List[float]]:
        """Generate vector embeddings for a list of strings."""
        pass

    def _extract_json(self, text: str) -> dict | list:
        """Helper to extract JSON from code blocks or raw text."""
        text = text.strip()
        match = re.search(r"```(?:json)?\s*([\s\S]*?)\s*```", text)
        if match:
            text = match.group(1).strip()
        try:
            return json.loads(text)
        except Exception:
            start_bracket = text.find("[")
            start_brace = text.find("{")
            
            if start_bracket != -1 and (start_brace == -1 or start_bracket < start_brace):
                end = text.rfind("]")
                if end != -1:
                    return json.loads(text[start_bracket:end+1])
            elif start_brace != -1:
                end = text.rfind("}")
                if end != -1:
                    return json.loads(text[start_brace:end+1])
            raise
