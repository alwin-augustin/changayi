import asyncio
from typing import List, Optional, Dict, Any
from ..config import cfg, EvaluationAssignment
from ..models.observation import RawObservation, ObservationAngle, Candidate
from ..models.decision import EditorialDecision
from ..providers.registry import ProviderRegistry
from ..agents.observer import ObserverAgent
from ..agents.angle_finder import AngleFinderAgent
from ..agents.writer import WriterAgent
from ..agents.classifier import TaxonomyClassifierAgent
from ..agents.final_editor import FinalEditorAgent
from ..agents.judges.cliche import ClicheJudgeAgent
from ..agents.judges.malayalam import MalayalamJudgeAgent
from ..agents.judges.voice import VoiceJudgeAgent
from ..agents.judges.freshness import FreshnessJudgeAgent
from ..agents.judges.shareability import ShareabilityJudgeAgent
from .funnel import FunnelFilter
from .persistence import PipelineRunState, RunPersistence
from ..deduplication.embeddings import EmbeddingGenerator
from ..deduplication.vector_store import VectorStore

class ContentPipelineEngine:
    """Orchestrates the entire multi-model generation and evaluation pipeline."""

    def __init__(self, persistence: Optional[RunPersistence] = None):
        self.persistence = persistence or RunPersistence()
        self.funnel = FunnelFilter()
        self.vector_store = VectorStore()
        self.embedding_gen = EmbeddingGenerator()

    def _get_eval_provider_name(self, judge_key: str, default: str) -> str:
        assignment = cfg.models.evaluation.get(judge_key)
        if isinstance(assignment, EvaluationAssignment):
            return assignment.primary
        elif isinstance(assignment, dict):
            return assignment.get("primary", default)
        return default

    async def run(
        self,
        topic: Optional[str] = None,
        count: int = 5,
        generator_provider: Optional[str] = None,
        eval_providers: Optional[List[str]] = None
    ) -> PipelineRunState:
        state = PipelineRunState(topic=topic, target_count=count)
        self.persistence.save_run(state)

        # 1. Instantiate Generation Agents
        gen_prov_name = generator_provider or ProviderRegistry.get_available_providers()[0]
        gen_provider = ProviderRegistry.create_provider(gen_prov_name)
        
        observer = ObserverAgent(provider=gen_provider)
        angle_finder = AngleFinderAgent(provider=gen_provider)
        writer = WriterAgent(provider=gen_provider)
        classifier = TaxonomyClassifierAgent(provider=gen_provider)

        # 2. Instantiate Independent Judge Agents
        cliche_prov = ProviderRegistry.create_provider(self._get_eval_provider_name("cliche", "anthropic"))
        malayalam_prov = ProviderRegistry.create_provider(self._get_eval_provider_name("malayalam", "sarvam"))
        voice_prov = ProviderRegistry.create_provider(self._get_eval_provider_name("voice", "anthropic"))
        freshness_prov = ProviderRegistry.create_provider(self._get_eval_provider_name("freshness", "openai"))
        shareability_prov = ProviderRegistry.create_provider(self._get_eval_provider_name("shareability", "openai"))
        final_editor_prov = ProviderRegistry.create_provider(self._get_eval_provider_name("final_editor", "anthropic"))

        cliche_judge = ClicheJudgeAgent(provider=cliche_prov)
        malayalam_judge = MalayalamJudgeAgent(provider=malayalam_prov)
        voice_judge = VoiceJudgeAgent(provider=voice_prov)
        freshness_judge = FreshnessJudgeAgent(provider=freshness_prov)
        shareability_judge = ShareabilityJudgeAgent(provider=shareability_prov)
        final_editor = FinalEditorAgent(provider=final_editor_prov)

        try:
            # Stage 1: Generate Raw Observations
            raw_obs_list = await observer.observe(topic=topic, count=max(count // 2, 2))
            state.raw_observations.extend(raw_obs_list)
            self.persistence.save_run(state)

            # Stage 2: Extract Angles
            all_angles = []
            for raw_obs in raw_obs_list:
                angles = await angle_finder.find_angles(raw_obs)
                all_angles.extend(angles)
            state.angles.extend(all_angles)
            self.persistence.save_run(state)

            # Stage 3: Write Candidates
            raw_candidates = []
            for angle in all_angles[:count]:
                candidates = await writer.draft_candidates(angle, count=2)
                raw_candidates.extend(candidates)

            # Stage 4: Deterministic Funnel Filters
            passed_candidates, rejected_candidates = self.funnel.filter_candidates(raw_candidates)
            state.candidates.extend(passed_candidates)
            self.persistence.save_run(state)

            # Stage 5: Multi-Model Evaluation & Judging
            for cand in passed_candidates:
                await classifier.classify(cand)

                query_vec = await self.embedding_gen.embed_text(cand.text)
                similar_items = self.vector_store.find_most_similar(query_vec, top_k=2)
                similar_context = "\n".join([f"- {it[0]['text']} (similarity: {it[1]:.2f})" for it in similar_items]) if similar_items else None

                eval_tasks = [
                    cliche_judge.evaluate(cand),
                    malayalam_judge.evaluate(cand),
                    voice_judge.evaluate(cand),
                    freshness_judge.evaluate(cand, context_notes=similar_context),
                    shareability_judge.evaluate(cand),
                ]
                evaluations = await asyncio.gather(*eval_tasks, return_exceptions=False)

                decision = await final_editor.decide(cand, evaluations)
                state.decisions.append(decision)

            state.status = "completed"
        except Exception as e:
            state.status = "failed"
            state.errors.append(str(e))
        finally:
            self.persistence.save_run(state)

        return state
