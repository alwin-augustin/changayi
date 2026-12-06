import pytest
from pydantic import BaseModel
from changayi_engine.providers.base import ModelProvider
from changayi_engine.providers.mock_provider import MockProvider
from changayi_engine.providers.registry import ProviderRegistry

class SampleResponse(BaseModel):
    title: str
    count: int

@pytest.mark.asyncio
async def test_mock_provider():
    provider = MockProvider()
    assert provider.provider_name == "mock"
    
    text = await provider.generate("Write an observation")
    assert "ചങ്ങായി" in text

    structured = await provider.structured_generate("Generate sample", SampleResponse)
    assert isinstance(structured, SampleResponse)
    assert isinstance(structured.count, int)

    embeddings = await provider.get_embeddings(["മഴ", "മരം"])
    assert len(embeddings) == 2
    assert len(embeddings[0]) == 128

def test_provider_registry():
    provs = ProviderRegistry.get_available_providers()
    assert "mock" in provs

    mock_inst = ProviderRegistry.create_provider("mock")
    assert isinstance(mock_inst, MockProvider)
