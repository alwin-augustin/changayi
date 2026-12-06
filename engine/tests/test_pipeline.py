import pytest
from changayi_engine.pipeline.engine import ContentPipelineEngine
from changayi_engine.pipeline.persistence import RunPersistence

@pytest.mark.asyncio
async def test_pipeline_dry_run(tmp_path):
    persistence = RunPersistence(runs_dir=str(tmp_path / "runs"))
    engine = ContentPipelineEngine(persistence=persistence)

    state = await engine.run(topic="tea", count=2, generator_provider="mock")
    assert state.status == "completed"
    assert len(state.raw_observations) > 0
    assert len(state.angles) > 0
    assert len(state.candidates) > 0
    assert len(state.decisions) > 0

    # Test load from persistence
    loaded = persistence.load_run(state.run_id)
    assert loaded is not None
    assert loaded.run_id == state.run_id
    assert len(loaded.decisions) == len(state.decisions)
