from typing import List, Dict
import numpy as np
from .base import BaseAgent
from ..models.observation import Candidate
from ..models.evaluation import JudgeEvaluation, DimensionalBreakdown, DimensionScore, ModelDisagreement
from ..models.decision import EditorialDecision, DecisionStatus
from ..providers.base import ModelProvider
from ..config import cfg

class FinalEditorAgent(BaseAgent):
    """Synthesizes independent evaluations, calculates consensus & variance, and renders editorial decision."""

    def __init__(self, provider: ModelProvider, version: str = "v1"):
        super().__init__(provider=provider, prompt_path=f"judges/voice/{version}.md", version=version)

    async def decide(self, candidate: Candidate, evaluations: List[JudgeEvaluation]) -> EditorialDecision:
        dim_scores: Dict[str, List[DimensionScore]] = {
            "concrete": [],
            "fresh": [],
            "human": [],
            "economy": [],
            "interpretation": [],
            "shareability": []
        }

        approvals = 0
        for ev in evaluations:
            if ev.pass_check:
                approvals += 1
            for dim, d_score in ev.dimensions.items():
                if dim in dim_scores:
                    dim_scores[dim].append(d_score)

        breakdown = DimensionalBreakdown()
        for dim, scores_list in dim_scores.items():
            if scores_list:
                mean_val = int(round(sum(s.score for s in scores_list) / len(scores_list)))
                combined_reason = " | ".join(s.reason for s in scores_list if s.reason)
                setattr(breakdown, dim, DimensionScore(score=mean_val, reason=combined_reason))

        total_score = breakdown.total_score

        judge_scores = [ev.pass_check for ev in evaluations]
        total_evaluators = len(evaluations)
        approval_ratio = (approvals / total_evaluators) if total_evaluators > 0 else 1.0

        disagreement_notes = []
        for ev in evaluations:
            if not ev.pass_check:
                disagreement_notes.append(f"{ev.judge_type.value} ({ev.provider}): {ev.critique}")

        disagreement = ModelDisagreement(
            candidate_id=candidate.id,
            variance=float(np.var([int(ev.pass_check) for ev in evaluations])) if evaluations else 0.0,
            confidence_score=approval_ratio,
            approvals_count=approvals,
            total_evaluators=total_evaluators,
            disagreement_notes=disagreement_notes
        )

        if breakdown.concrete.score < cfg.thresholds.mandatory_concrete_min or breakdown.fresh.score < cfg.thresholds.mandatory_fresh_min:
            status = DecisionStatus.REJECT
        elif total_score >= cfg.thresholds.strong_candidate_min and approval_ratio >= cfg.consensus.high_confidence_ratio:
            status = DecisionStatus.HIGH_CONFIDENCE
        elif total_score >= cfg.thresholds.human_review_min:
            status = DecisionStatus.HUMAN_REVIEW
        elif total_score >= cfg.thresholds.rewrite_min:
            status = DecisionStatus.REWRITE
        else:
            status = DecisionStatus.REJECT

        critique_summary = "\n".join([f"[{ev.judge_type.value.upper()}] {ev.critique}" for ev in evaluations if ev.critique])

        return EditorialDecision(
            candidate_id=candidate.id,
            status=status,
            total_score=total_score,
            breakdown=breakdown,
            disagreement=disagreement,
            judge_evaluations=evaluations,
            summary_critique=critique_summary
        )
