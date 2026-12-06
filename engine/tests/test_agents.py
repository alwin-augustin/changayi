import pytest
from changayi_engine.providers.mock_provider import MockProvider
from changayi_engine.models.observation import RawObservation, ObservationAngle, Candidate
from changayi_engine.agents.observer import ObserverAgent
from changayi_engine.agents.angle_finder import AngleFinderAgent
from changayi_engine.agents.writer import WriterAgent
from changayi_engine.agents.classifier import TaxonomyClassifierAgent
from changayi_engine.agents.final_editor import FinalEditorAgent
from changayi_engine.agents.judges.cliche import ClicheJudgeAgent
from changayi_engine.agents.judges.malayalam import MalayalamJudgeAgent
from changayi_engine.agents.judges.voice import VoiceJudgeAgent

@pytest.mark.asyncio
async def test_agent_pipeline_mock():
    provider = MockProvider()

    # 1. Observer
    observer = ObserverAgent(provider=provider)
    raw_obs = await observer.observe(topic="tea", count=2)
    assert len(raw_obs) > 0
    assert raw_obs[0].provenance is not None

    # 2. Angle Finder
    angle_finder = AngleFinderAgent(provider=provider)
    angles = await angle_finder.find_angles(raw_obs[0])
    assert len(angles) > 0

    # 3. Writer
    writer = WriterAgent(provider=provider)
    candidates = await writer.draft_candidates(angles[0], count=2)
    assert len(candidates) > 0

    # 4. Classifier
    classifier = TaxonomyClassifierAgent(provider=provider)
    cand = await classifier.classify(candidates[0])
    assert cand.category is not None

    # 5. Judges
    cliche_judge = ClicheJudgeAgent(provider=provider)
    c_eval = await cliche_judge.evaluate(cand)
    assert c_eval.judge_type.value == "cliche"

    malayalam_judge = MalayalamJudgeAgent(provider=provider)
    m_eval = await malayalam_judge.evaluate(cand)
    assert m_eval.judge_type.value == "malayalam"

    voice_judge = VoiceJudgeAgent(provider=provider)
    v_eval = await voice_judge.evaluate(cand)
    assert v_eval.judge_type.value == "voice"

    # 6. Final Editor
    final_editor = FinalEditorAgent(provider=provider)
    decision = await final_editor.decide(cand, [c_eval, m_eval, v_eval])
    assert decision.total_score >= 0
    assert decision.status is not None
