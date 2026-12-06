import asyncio
import json
from pathlib import Path
from rich.console import Console
from rich.table import Table
from rich.panel import Panel

from changayi_engine.models.observation import Candidate
from changayi_engine.models.benchmark import BenchmarkExample, BenchmarkResult
from changayi_engine.models.decision import DecisionStatus
from changayi_engine.providers.registry import ProviderRegistry
from changayi_engine.agents.judges.cliche import ClicheJudgeAgent
from changayi_engine.agents.judges.malayalam import MalayalamJudgeAgent
from changayi_engine.agents.judges.voice import VoiceJudgeAgent
from changayi_engine.agents.judges.freshness import FreshnessJudgeAgent
from changayi_engine.agents.judges.shareability import ShareabilityJudgeAgent
from changayi_engine.agents.final_editor import FinalEditorAgent

console = Console()

async def run_benchmark(benchmark_file: str = "benchmark/examples.jsonl", provider_name: str = "mock"):
    file_path = Path(benchmark_file)
    if not file_path.exists():
        console.print(f"[bold red]Benchmark file not found:[/bold red] {benchmark_file}")
        return

    console.print(Panel(f"[bold green]Running Changayi Benchmark Suite[/bold green]\nDataset: [cyan]{benchmark_file}[/cyan]\nProvider: [cyan]{provider_name}[/cyan]", expand=False))

    examples = []
    with open(file_path, "r", encoding="utf-8") as f:
        for line in f:
            if line.strip():
                examples.append(BenchmarkExample.model_validate(json.loads(line)))

    provider = ProviderRegistry.create_provider(provider_name)
    cliche_judge = ClicheJudgeAgent(provider=provider)
    malayalam_judge = MalayalamJudgeAgent(provider=provider)
    voice_judge = VoiceJudgeAgent(provider=provider)
    freshness_judge = FreshnessJudgeAgent(provider=provider)
    shareability_judge = ShareabilityJudgeAgent(provider=provider)
    final_editor = FinalEditorAgent(provider=provider)

    results = []
    table = Table(title="Benchmark Evaluation Results", show_header=True, header_style="bold magenta")
    table.add_column("ID", style="dim")
    table.add_column("Expected", style="cyan")
    table.add_column("Predicted", style="yellow")
    table.add_column("Score", justify="center")
    table.add_column("Match", justify="center")
    table.add_column("Notes", style="dim")

    matches = 0
    for ex in examples:
        cand = Candidate(id=ex.id, text=ex.text)
        
        # Run judge agents
        eval_tasks = [
            cliche_judge.evaluate(cand),
            malayalam_judge.evaluate(cand),
            voice_judge.evaluate(cand),
            freshness_judge.evaluate(cand),
            shareability_judge.evaluate(cand),
        ]
        evaluations = await asyncio.gather(*eval_tasks)
        decision = await final_editor.decide(cand, evaluations)

        # Map DecisionStatus to benchmark label
        if decision.status == DecisionStatus.HIGH_CONFIDENCE:
            pred_label = "gold"
        elif decision.status == DecisionStatus.HUMAN_REVIEW:
            pred_label = "good"
        elif decision.status == DecisionStatus.REWRITE:
            pred_label = "rewrite"
        else:
            pred_label = "reject"

        # Check match (gold or good count as acceptable pass for non-rejects)
        is_match = (pred_label == ex.label) or (ex.label in ["gold", "good"] and pred_label in ["gold", "good"])
        if is_match:
            matches += 1

        res = BenchmarkResult(
            example_id=ex.id,
            expected_label=ex.label,
            predicted_label=pred_label,
            predicted_score=decision.total_score,
            match=is_match,
            evaluation_notes=decision.summary_critique[:80] + "..." if len(decision.summary_critique) > 80 else decision.summary_critique
        )
        results.append(res)

        match_badge = "[bold green]✓[/bold green]" if is_match else "[bold red]✗[/bold red]"
        table.add_row(ex.id, ex.label.upper(), pred_label.upper(), f"{decision.total_score}/12", match_badge, res.evaluation_notes)

    console.print(table)
    accuracy = (matches / len(examples)) * 100 if examples else 0
    console.print(f"\n[bold]Total Examples:[/bold] {len(examples)} | [bold]Matches:[/bold] {matches} | [bold green]Accuracy:[/bold green] {accuracy:.1f}%\n")

if __name__ == "__main__":
    asyncio.run(run_benchmark())
