from typing import List, Optional
import numpy as np
from ..providers.base import ModelProvider
from ..providers.mock_provider import MockProvider

class EmbeddingGenerator:
    """Generates vector embeddings using the configured ModelProvider or a deterministic character-ngram fallback."""

    def __init__(self, provider: Optional[ModelProvider] = None):
        self.provider = provider or MockProvider()

    async def embed_texts(self, texts: List[str]) -> List[List[float]]:
        if not texts:
            return []
        try:
            return await self.provider.get_embeddings(texts)
        except Exception:
            # Fallback to mock embedding
            mock = MockProvider()
            return await mock.get_embeddings(texts)

    async def embed_text(self, text: str) -> List[float]:
        results = await self.embed_texts([text])
        return results[0]
