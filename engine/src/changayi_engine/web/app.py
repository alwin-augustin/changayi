import os
import asyncio
from typing import Optional, List, Dict, Any
from pathlib import Path
from datetime import datetime, timezone, timedelta
from fastapi import FastAPI, BackgroundTasks, HTTPException
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse, JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

from ..config import cfg
from ..pipeline.engine import ContentPipelineEngine
from ..pipeline.persistence import RunPersistence, PipelineRunState
from ..storage.runs_repository import RunsRepository
from ..storage.library_repository import LibraryRepository
from ..deduplication.diversity_tracker import DiversityTracker
from ..providers.registry import ProviderRegistry
from ..models.decision import ContentItem, DecisionStatus

app = FastAPI(
    title="ചങ്ങായി Content Engine Studio",
    description="Web Studio and Editorial Evaluation Control Center for Changayi",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

runs_repo = RunsRepository()
lib_repo = LibraryRepository()
diversity_tracker = DiversityTracker()
static_dir = Path(__file__).parent / "static"

# In-memory background task tracker
active_runs: Dict[str, PipelineRunState] = {}

class GenerateRequest(BaseModel):
    topic: Optional[str] = None
    count: int = Field(default=5, ge=1, le=20)
    provider: Optional[str] = None

class DecisionRequest(BaseModel):
    verdict: str  # approved, rejected, edited, skipped
    notes: Optional[str] = None
    edited_text: Optional[str] = None

class ExportRequest(BaseModel):
    run_id: str
    start_date: Optional[str] = None

async def run_pipeline_task(run_id: str, topic: Optional[str], count: int, provider: Optional[str]):
    engine = ContentPipelineEngine()
    state = await engine.run(topic=topic, count=count, generator_provider=provider)
    active_runs[run_id] = state

@app.get("/api/status")
def get_status():
    library = lib_repo.load_library()
    all_texts = [item.get("content", "") for item in library]
    saturation = diversity_tracker.check_saturation(all_texts)
    
    cat_counts = {}
    for item in library:
        cat = item.get("category", "unclassified")
        cat_counts[cat] = cat_counts.get(cat, 0) + 1

    total = len(library) or 1
    targets = {"notice": 35, "perspective": 20, "relief": 15, "continue": 15, "wonder": 10, "smile": 5}
    category_stats = {}
    for cat, target_pct in targets.items():
        count = cat_counts.get(cat, 0)
        category_stats[cat] = {
            "count": count,
            "percentage": round((count / total) * 100, 1),
            "target_percentage": target_pct
        }

    return {
        "app_name": "ചങ്ങായി",
        "version": "1.0.0",
        "available_providers": ProviderRegistry.get_available_providers(),
        "total_published": len(library),
        "category_stats": category_stats,
        "saturation": saturation,
        "domains": diversity_tracker.domains
    }

@app.get("/api/agents")
def get_agents():
    agents_info = [
        {
            "id": "observer",
            "name": "ObserverAgent",
            "role": "Raw Reality Harvester",
            "description": "Extracts concrete, physical everyday observations without lessons or advice.",
            "prompt_file": "observer/v1.md",
            "assigned_model": "Primary Generator"
        },
        {
            "id": "angle_finder",
            "name": "AngleFinderAgent",
            "role": "Perspective Explorer",
            "description": "Identifies 3–6 distinct angles, separating physical fact from emergent perspective.",
            "prompt_file": "angle_finder/v1.md",
            "assigned_model": "Primary Generator"
        },
        {
            "id": "writer",
            "name": "WriterAgent",
            "role": "Verse Drafter",
            "description": "Drafts Malayalam candidates adhering to the 12–28 words Changayi verse format.",
            "prompt_file": "writer/v1.md",
            "assigned_model": "Primary Generator"
        },
        {
            "id": "cliche_judge",
            "name": "ClicheJudgeAgent",
            "role": "Adversarial Anti-Cliché Judge",
            "description": "Scans for motivational framing, reassurance, life lessons, and overused nature tropes.",
            "prompt_file": "judges/cliche/v1.md",
            "assigned_model": "Claude 3.5 Sonnet / Gemini Flash"
        },
        {
            "id": "malayalam_judge",
            "name": "MalayalamJudgeAgent",
            "role": "Linguistic & Cadence Judge",
            "description": "Evaluates natural syntax, literary rhythm, idioms, and detects translationese.",
            "prompt_file": "judges/malayalam/v1.md",
            "assigned_model": "Sarvam Indic / Claude 3.5 Sonnet"
        },
        {
            "id": "voice_judge",
            "name": "VoiceJudgeAgent",
            "role": "Content Bible Custodian",
            "description": "Ensures voice sounds like a quiet thoughtful friend rather than a guru or coach.",
            "prompt_file": "judges/voice/v1.md",
            "assigned_model": "Claude 3.5 Sonnet"
        },
        {
            "id": "freshness_judge",
            "name": "FreshnessJudgeAgent",
            "role": "Semantic Saturation Judge",
            "description": "Queries vector history to detect idea duplicates and overused metaphors.",
            "prompt_file": "judges/freshness/v1.md",
            "assigned_model": "GPT-4o / Gemini Flash"
        },
        {
            "id": "shareability_judge",
            "name": "ShareabilityJudgeAgent",
            "role": "Intimate Resonance Judge",
            "description": "Evaluates 1-to-1 personal recognition instead of broadcast virality.",
            "prompt_file": "judges/shareability/v1.md",
            "assigned_model": "GPT-4o / Claude 3.5 Sonnet"
        },
        {
            "id": "final_editor",
            "name": "FinalEditorAgent",
            "role": "Consensus & Disagreement Synthesizer",
            "description": "Synthesizes multi-model scores into 0-12 scale and assigns editorial review tiers.",
            "prompt_file": "judges/voice/v1.md",
            "assigned_model": "Claude 3.5 Sonnet / Gemini Pro"
        },
        {
            "id": "classifier",
            "name": "TaxonomyClassifierAgent",
            "role": "Post-Generation Classifier",
            "description": "Assigns canonical category (notice, perspective, relief, continue, wonder, smile) and tags.",
            "prompt_file": "classifier/v1.md",
            "assigned_model": "Fast Model Tier"
        }
    ]

    for ag in agents_info:
        p_path = cfg.prompts_dir / ag["prompt_file"]
        if p_path.exists():
            with open(p_path, "r", encoding="utf-8") as f:
                ag["prompt_content"] = f.read()
        else:
            ag["prompt_content"] = ""

    return agents_info

@app.get("/api/runs")
def list_runs():
    return runs_repo.list_all_runs()

@app.get("/api/runs/{run_id}")
def get_run(run_id: str):
    run = runs_repo.get_run(run_id)
    if not run:
        raise HTTPException(status_code=404, detail="Run not found")
    return run

@app.post("/api/generate")
async def trigger_generation(req: GenerateRequest, background_tasks: BackgroundTasks):
    engine = ContentPipelineEngine()
    # Run synchronously or in background
    state = await engine.run(topic=req.topic, count=req.count, generator_provider=req.provider)
    return {
        "status": "success",
        "run_id": state.run_id,
        "topic": state.topic,
        "candidates_count": len(state.candidates),
        "decisions_count": len(state.decisions)
    }

@app.post("/api/decisions/{run_id}/{candidate_id}")
def update_decision(run_id: str, candidate_id: str, req: DecisionRequest):
    success = runs_repo.update_decision(
        run_id=run_id,
        candidate_id=candidate_id,
        verdict=req.verdict,
        notes=req.notes,
        edited_text=req.edited_text
    )
    if not success:
        raise HTTPException(status_code=404, detail="Run or candidate not found")
    return {"status": "success", "run_id": run_id, "candidate_id": candidate_id, "verdict": req.verdict}

@app.get("/api/library")
def get_library():
    return lib_repo.load_library()

@app.post("/api/library/export")
def export_approved_candidates(req: ExportRequest):
    run = runs_repo.get_run(req.run_id)
    if not run:
        raise HTTPException(status_code=404, detail="Run not found")

    existing_lib = lib_repo.load_library()
    existing_dates = {item.get("date") for item in existing_lib}

    approved = [d for d in run.decisions if d.human_verdict == "approved"]
    if not approved:
        raise HTTPException(status_code=400, detail="No approved candidates in this run")

    if req.start_date:
        curr_date = datetime.strptime(req.start_date, "%Y-%m-%d")
    else:
        dates = [d for d in existing_dates if d]
        if dates:
            curr_date = datetime.strptime(max(dates), "%Y-%m-%d") + timedelta(days=1)
        else:
            curr_date = datetime.now()

    cand_map = {c.id: c for c in run.candidates}
    exported = []

    for dec in approved:
        cand = cand_map.get(dec.candidate_id)
        if not cand:
            continue

        date_str = curr_date.strftime("%Y-%m-%d")
        while date_str in existing_dates:
            curr_date += timedelta(days=1)
            date_str = curr_date.strftime("%Y-%m-%d")

        item = ContentItem(
            id=date_str,
            publish_date=date_str,
            content=dec.edited_text or cand.text,
            category=cand.category or "notice",
            tags=cand.tags
        )
        lib_repo.export_item(item)
        existing_dates.add(date_str)
        curr_date += timedelta(days=1)
        exported.append(item.model_dump())

    return {"status": "success", "exported_count": len(exported), "exported_items": exported}

@app.get("/api/benchmark")
async def get_benchmark_results():
    import json
    bench_file = cfg.base_dir / "benchmark" / "examples.jsonl"
    if not bench_file.exists():
        return {"examples": [], "accuracy": 0}

    examples = []
    with open(bench_file, "r", encoding="utf-8") as f:
        for line in f:
            if line.strip():
                examples.append(json.loads(line))

    return {
        "dataset_file": str(bench_file),
        "total_examples": len(examples),
        "examples": examples
    }

# Serve Frontend static assets
if static_dir.exists():
    app.mount("/static", StaticFiles(directory=str(static_dir)), name="static")

    @app.get("/")
    def index():
        return FileResponse(static_dir / "index.html")
