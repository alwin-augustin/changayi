from typing import List, Optional
from pathlib import Path
from ..pipeline.persistence import PipelineRunState, RunPersistence
from ..models.decision import EditorialDecision, DecisionStatus

class RunsRepository:
    def __init__(self, persistence: Optional[RunPersistence] = None):
        self.persistence = persistence or RunPersistence()

    def get_run(self, run_id: str) -> Optional[PipelineRunState]:
        return self.persistence.load_run(run_id)

    def list_all_runs(self) -> List[dict]:
        return self.persistence.list_runs()

    def update_decision(self, run_id: str, candidate_id: str, verdict: str, notes: Optional[str] = None, edited_text: Optional[str] = None) -> bool:
        run = self.get_run(run_id)
        if not run:
            return False

        for dec in run.decisions:
            if dec.candidate_id == candidate_id:
                dec.human_verdict = verdict
                dec.human_notes = notes
                if edited_text:
                    dec.edited_text = edited_text
                if verdict == "approved":
                    dec.status = DecisionStatus.APPROVED
                elif verdict == "rejected":
                    dec.status = DecisionStatus.REJECT
                self.persistence.save_run(run)
                return True
        return False
