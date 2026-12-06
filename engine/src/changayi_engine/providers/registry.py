import os
from typing import Dict, Optional, List
from .base import ModelProvider
from .openai_provider import OpenAIProvider
from .anthropic_provider import AnthropicProvider
from .gemini_provider import GeminiProvider
from .sarvam_provider import SarvamProvider
from .ollama_provider import OllamaProvider
from .mock_provider import MockProvider

class ProviderRegistry:
    """Factory and registry for discovering and instantiating available LLM providers."""

    @staticmethod
    def get_available_providers() -> List[str]:
        available = []
        if os.environ.get("ANTHROPIC_API_KEY"):
            available.append("anthropic")
        if os.environ.get("OPENAI_API_KEY"):
            available.append("openai")
        if os.environ.get("GEMINI_API_KEY") or os.environ.get("GOOGLE_API_KEY"):
            available.append("gemini")
        if os.environ.get("SARVAM_API_KEY"):
            available.append("sarvam")
        if os.environ.get("OLLAMA_BASE_URL"):
            available.append("ollama")
        available.append("mock")
        return available

    @staticmethod
    def create_provider(provider_name: str, model_name: Optional[str] = None) -> ModelProvider:
        provider_name = provider_name.lower().strip()

        if provider_name == "anthropic":
            if not os.environ.get("ANTHROPIC_API_KEY"):
                return MockProvider(model_name=model_name or "mock-claude")
            return AnthropicProvider(model_name=model_name or "claude-3-5-sonnet-latest")

        elif provider_name == "openai":
            if not os.environ.get("OPENAI_API_KEY"):
                return MockProvider(model_name=model_name or "mock-gpt")
            return OpenAIProvider(model_name=model_name or "gpt-4o-mini")

        elif provider_name == "gemini" or provider_name == "google":
            if not (os.environ.get("GEMINI_API_KEY") or os.environ.get("GOOGLE_API_KEY")):
                return MockProvider(model_name=model_name or "mock-gemini")
            return GeminiProvider(model_name=model_name or "gemini-2.5-flash")

        elif provider_name == "sarvam":
            if not os.environ.get("SARVAM_API_KEY"):
                return MockProvider(model_name=model_name or "mock-sarvam")
            return SarvamProvider(model_name=model_name or "sarvam-2b")

        elif provider_name == "ollama":
            return OllamaProvider(model_name=model_name or "gemma2:9b")

        return MockProvider(model_name=model_name or "mock-model")
