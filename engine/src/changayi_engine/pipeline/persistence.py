from typing import Dict, Any, Optional, List
from pathlib import Path
from datetime import datetime, timezone
import json
import uuid
from pydantic import BaseModel, Field
from ..models.observation import RawObservation, ObservationAngle, Candidate
from ..models.decision import EditorialDecision
from ..config import cfg

class PipelineRunState(BaseModel):
    run_id: str = Field(default_factory=lambda: f"run_{datetime.now().strftime('%Y%m%d_%H%M%S')}_{uuid.uuid4().hex[:4]}")
    created_at: datetime = Field(default_factory=lambda: datetime.now(timezone.utc))
    status: str = "running"
    topic: Optional[str] = None
    target_count: int = 10
    raw_observations: List[RawObservation] = Field(default_factory=list)
    angles: List[ObservationAngle] = Field(default_factory=list)
    candidates: List[Candidate] = Field(default_factory=list)
    decisions: List[EditorialDecision] = Field(default_factory=list)
    errors: List[str] = Field(default_factory=list)

class RunPersistence:
    """Manages storing and reloading pipeline runs on disk."""

    def __init__(self, runs_dir: Optional[str] = None):
        self.runs_dir = Path(runs_dir) if runs_dir else cfg.data_dir / "runs"
        self.runs_dir.mkdir(parents=True, exist_ok=True)

    def save_run(self, state: PipelineRunState) -> Path:
        run_file = self.runs_dir / f"{state.run_id}.json"
        with open(run_file, "w", encoding="utf-8") as f:
            f.write(state.model_dump_json(indent=2))
        return run_file

    def load_run(self, run_id: str) -> Optional[PipelineRunState]:
        clean_id = run_id.replace(".json", "")
        run_file = self.runs_dir / f"{clean_id}.json"
        if not run_file.exists():
            matches = list(self.runs_dir.glob(f"*{clean_id}*.json"))
            if matches:
                run_file = matches[0]
            else:
                return None
        with open(run_file, "r", encoding="utf-8") as f:
            data = json.load(f)
            return PipelineRunState.model_validate(data)

    def list_runs(self) -> List[Dict[str, Any]]:
        runs = []
        for file in sorted(self.runs_dir.glob("*.json"), reverse=True):
            try:
                with open(file, "r", encoding="utf-8") as f:
                    data = json.load(f)
                    runs.append({
                        "run_id": data.get("run_id", file.stem),
                        "created_at": data.get("created_at"),
                        "status": data.get("status"),
                        "topic": data.get("topic"),
                        "candidates_count": len(data.get("candidates", [])),
                        "approved_count": len([d for d in data.get("decisions", []) if d.get("human_verdict") == "approved"])
                    })
            except Exception:
                continue
        return runs
