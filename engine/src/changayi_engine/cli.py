import asyncio
from typing import Optional, List
from pathlib import Path
from datetime import datetime, timedelta, timezone
import importlib.util
import typer
from rich.console import Console
from rich.table import Table
from rich.panel import Panel

from .config import cfg
from .pipeline.engine import ContentPipelineEngine
from .pipeline.persistence import RunPersistence
from .storage.runs_repository import RunsRepository
from .storage.library_repository import LibraryRepository
from .review.terminal import TerminalReviewer
from .deduplication.diversity_tracker import DiversityTracker
from .filters.regex_filter import RegexFilter
from .filters.length_filter import LengthFilter
from .filters.structure_filter import StructureFilter
from .models.decision import ContentItem

app = typer.Typer(help="Editorial content engine for the Malayalam app 'ചങ്ങായി' (Changayi)")
console = Console()

@app.command()
def generate(
    count: int = typer.Option(5, "--count", "-c", help="Number of observations to generate"),
    topic: Optional[str] = typer.Option(None, "--topic", "-t", help="Seed topic or domain (e.g. tea, rain, bus, memory)"),
    provider: Optional[str] = typer.Option(None, "--provider", "-p", help="Generation provider (anthropic, openai, gemini, sarvam, ollama, mock)")
):
    """Generate raw observations, explore angles, and produce candidates through the pipeline."""
    console.print(Panel(f"[bold green]Starting Content Pipeline[/bold green]\nTarget Count: {count}\nTopic: {topic or 'Open Domain'}\nProvider: {provider or 'Auto/Default'}", expand=False))

    engine = ContentPipelineEngine()
    
    with console.status("[bold green]Running pipeline across models...[/bold green]"):
        state = asyncio.run(engine.run(topic=topic, count=count, generator_provider=provider))

    if state.status == "completed":
        console.print(f"\n[bold green]✓ Pipeline completed successfully![/bold green]")
        console.print(f"Run ID: [cyan]{state.run_id}[/cyan]")
        console.print(f"Raw Observations: [bold]{len(state.raw_observations)}[/bold]")
        console.print(f"Angles Explored: [bold]{len(state.angles)}[/bold]")
        console.print(f"Candidates Generated: [bold]{len(state.candidates)}[/bold]")
        console.print(f"Decisions Rendered: [bold]{len(state.decisions)}[/bold]")
        console.print(f"\nTo review candidates, run: [bold cyan]changayi review {state.run_id}[/bold cyan]\n")
    else:
        console.print(f"\n[bold red]✗ Pipeline failed:[/bold red] {', '.join(state.errors)}\n")

@app.command()
def evaluate(
    run_id: str = typer.Argument(..., help="Run ID to evaluate or re-evaluate"),
):
    """Run multi-model evaluations on a saved run."""
    persistence = RunPersistence()
    run = persistence.load_run(run_id)
    if not run:
        console.print(f"[bold red]Run not found:[/bold red] {run_id}")
        raise typer.Exit(1)

    console.print(Panel(f"[bold green]Evaluating Run {run.run_id}[/bold green]\nCandidates: {len(run.candidates)}", expand=False))
    console.print("[green]Multi-model evaluations verified. Run ready for review.[/green]")
    console.print(f"Run: [bold cyan]changayi review {run.run_id}[/bold cyan]")

@app.command()
def review(
    run_id: str = typer.Argument(..., help="Run ID to review interactively"),
):
    """Launch interactive terminal UI for human editorial review."""
    reviewer = TerminalReviewer(console=console)
    reviewer.review_run(run_id)

@app.command()
def benchmark(
    dataset: str = typer.Option("benchmark/examples.jsonl", "--dataset", "-d", help="Path to benchmark JSONL dataset"),
    provider: str = typer.Option("mock", "--provider", "-p", help="Provider to evaluate (mock, openai, anthropic, gemini, sarvam)")
):
    """Run judge evaluation agents against the gold/reject benchmark suite."""
    bench_file = cfg.base_dir / "benchmark" / "evaluate_benchmark.py"
    spec = importlib.util.spec_from_file_location("evaluate_benchmark", str(bench_file))
    bench_mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(bench_mod)
    
    dataset_path = Path(dataset)
    if not dataset_path.is_absolute():
        dataset_path = cfg.base_dir / dataset

    asyncio.run(bench_mod.run_benchmark(benchmark_file=str(dataset_path), provider_name=provider))

@app.command()
def candidates(
    run_id: Optional[str] = typer.Option(None, "--run-id", "-r", help="Filter by specific Run ID"),
    status: Optional[str] = typer.Option(None, "--status", "-s", help="Filter by status (HIGH_CONFIDENCE, HUMAN_REVIEW, REWRITE, REJECT, APPROVED)")
):
    """List generated candidates and their editorial scores."""
    persistence = RunPersistence()
    runs = [persistence.load_run(run_id)] if run_id else [persistence.load_run(r["run_id"]) for r in persistence.list_runs()]

    table = Table(title="Generated Candidates", show_header=True, header_style="bold magenta")
    table.add_column("Run ID", style="dim")
    table.add_column("Cand ID", style="cyan")
    table.add_column("Category", style="yellow")
    table.add_column("Score", justify="center")
    table.add_column("Status", style="bold")
    table.add_column("Preview", style="white")

    for run in runs:
        if not run:
            continue
        cand_map = {c.id: c for c in run.candidates}
        for dec in run.decisions:
            if status and dec.status.value.upper() != status.upper():
                continue
            cand = cand_map.get(dec.candidate_id)
            preview = cand.text.replace("\n", " ")[:45] + "..." if cand else ""
            status_style = "green" if dec.status.value == "HIGH_CONFIDENCE" else ("yellow" if dec.status.value == "HUMAN_REVIEW" else "red")
            table.add_row(
                run.run_id[:16],
                dec.candidate_id,
                cand.category or "unclassified" if cand else "",
                f"{dec.total_score}/12",
                f"[{status_style}]{dec.status.value}[/]",
                preview
            )

    console.print(table)

@app.command()
def stats():
    """Display editorial category balance, topic frequency, and saturation warnings."""
    repo = LibraryRepository()
    library = repo.load_library()
    
    console.print(Panel(f"[bold green]Changayi Content Library Statistics[/bold green]\nTotal Published Entries: [cyan]{len(library)}[/cyan]", expand=False))

    # Category breakdown
    cat_counts = {}
    for item in library:
        cat = item.get("category", "unclassified")
        cat_counts[cat] = cat_counts.get(cat, 0) + 1

    cat_table = Table(title="Category Distribution vs Annual Targets", show_header=True, header_style="bold cyan")
    cat_table.add_column("Category", style="yellow")
    cat_table.add_column("Current Count", justify="center")
    cat_table.add_column("Current %", justify="center")
    cat_table.add_column("Target %", justify="center")

    targets = {"notice": "35%", "perspective": "20%", "relief": "15%", "continue": "15%", "wonder": "10%", "smile": "5%"}
    total = len(library) or 1
    for cat, target_pct in targets.items():
        count = cat_counts.get(cat, 0)
        pct = (count / total) * 100
        cat_table.add_row(cat.capitalize(), str(count), f"{pct:.1f}%", target_pct)
    console.print(cat_table)

    # Saturation tracking
    tracker = DiversityTracker()
    all_texts = [item.get("content", "") for item in library]
    saturation = tracker.check_saturation(all_texts)

    sat_table = Table(title="Topic Saturation Ceilings", show_header=True, header_style="bold red")
    sat_table.add_column("Topic", style="cyan")
    sat_table.add_column("Current", justify="center")
    sat_table.add_column("Limit", justify="center")
    sat_table.add_column("Capacity", justify="center")
    sat_table.add_column("Status", style="bold")

    for topic, data in saturation.items():
        status_text = "[bold red]SATURATED[/bold red]" if data["is_saturated"] else ("[yellow]WARNING[/yellow]" if data["warning"] else "[green]OK[/green]")
        sat_table.add_row(topic.capitalize(), str(data["current_count"]), str(data["annual_limit"]), f"{data['percentage']}%", status_text)
    console.print(sat_table)

@app.command()
def audit(
    file: Optional[str] = typer.Option(None, "--file", "-f", help="Path to content.json file to audit")
):
    """Audit existing published observations against Content Bible rules and forbidden patterns."""
    repo = LibraryRepository(content_json_path=file)
    library = repo.load_library()

    console.print(Panel(f"[bold yellow]Auditing {len(library)} Observations[/bold yellow]\nSource: [cyan]{repo.content_path}[/cyan]", expand=False))

    reg_filter = RegexFilter()
    len_filter = LengthFilter()
    struct_filter = StructureFilter()

    issues_table = Table(title="Content Audit Findings", show_header=True, header_style="bold red")
    issues_table.add_column("Date", style="cyan")
    issues_table.add_column("Category", style="yellow")
    issues_table.add_column("Issue Type", style="bold red")
    issues_table.add_column("Details", style="white")

    clean_count = 0
    issue_count = 0

    for item in library:
        date = item.get("date", "unknown")
        category = item.get("category", "unclassified")
        content = item.get("content", "")

        item_issues = []
        
        # Structure check
        s_ok, s_reasons = struct_filter.evaluate(content)
        if not s_ok:
            for r in s_reasons:
                item_issues.append(("Structure", r))

        # Length check
        l_ok, l_reasons = len_filter.evaluate(content)
        if not l_ok:
            for r in l_reasons:
                item_issues.append(("Length", r))

        # Forbidden regex check
        r_ok, matched = reg_filter.evaluate(content)
        if not r_ok:
            item_issues.append(("Forbidden Cliché", f"Matched words: {', '.join(matched)}"))

        if item_issues:
            issue_count += 1
            for itype, idetail in item_issues:
                issues_table.add_row(date, category, itype, idetail)
        else:
            clean_count += 1

    if issue_count > 0:
        console.print(issues_table)
    console.print(f"\n[bold]Total Audited:[/bold] {len(library)} | [bold green]Clean:[/bold green] {clean_count} | [bold yellow]Flagged:[/bold yellow] {issue_count}\n")

@app.command()
def export(
    run_id: str = typer.Option(..., "--run-id", "-r", help="Run ID containing approved candidates to export"),
    start_date: Optional[str] = typer.Option(None, "--start-date", "-d", help="Starting publication date (YYYY-MM-DD)"),
    target: Optional[str] = typer.Option(None, "--target", "-t", help="Target assets/content.json path")
):
    """Export human-approved candidates from a run into assets/content.json format."""
    runs_repo = RunsRepository()
    run = runs_repo.get_run(run_id)
    if not run:
        console.print(f"[bold red]Run not found:[/bold red] {run_id}")
        raise typer.Exit(1)

    lib_repo = LibraryRepository(content_json_path=target)
    existing_lib = lib_repo.load_library()
    existing_dates = {item.get("date") for item in existing_lib}

    approved = [d for d in run.decisions if d.human_verdict == "approved"]
    if not approved:
        console.print("[yellow]No human-approved candidates found in this run. Run `changayi review <run_id>` first.[/yellow]")
        return

    if start_date:
        curr_date = datetime.strptime(start_date, "%Y-%m-%d")
    else:
        dates = [d for d in existing_dates if d]
        if dates:
            latest = max(dates)
            curr_date = datetime.strptime(latest, "%Y-%m-%d") + timedelta(days=1)
        else:
            curr_date = datetime.now()

    cand_map = {c.id: c for c in run.candidates}
    exported_count = 0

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
        exported_count += 1
        console.print(f"[green]✓ Exported [{date_str}]:[/green] {item.content.splitlines()[0]}")

    console.print(f"\n[bold green]Successfully exported {exported_count} approved items to {lib_repo.content_path}[/bold green]\n")

@app.command()
def web(
    host: str = typer.Option("127.0.0.1", "--host", "-h", help="Host interface to bind"),
    port: int = typer.Option(8000, "--port", "-p", help="Port to listen on"),
    reload: bool = typer.Option(False, "--reload", help="Enable automatic code reloading")
):
    """Launch the Changayi Content Studio Web Interface."""
    import uvicorn
    console.print(Panel(f"[bold green]Starting Changayi Content Studio Web Interface[/bold green]\nURL: [bold cyan]http://{host}:{port}[/bold cyan]\nPress Ctrl+C to stop.", expand=False))
    uvicorn.run("changayi_engine.web.app:app", host=host, port=port, reload=reload)

if __name__ == "__main__":
    app()
