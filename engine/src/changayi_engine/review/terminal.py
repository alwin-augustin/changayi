import sys
from typing import Optional
from rich.console import Console
from rich.panel import Panel
from rich.table import Table
from rich.prompt import Prompt
from ..storage.runs_repository import RunsRepository
from ..storage.library_repository import LibraryRepository
from ..models.decision import ContentItem, DecisionStatus

class TerminalReviewer:
    """Rich interactive CLI interface for human editorial review."""

    def __init__(self, console: Optional[Console] = None):
        self.console = console or Console()
        self.runs_repo = RunsRepository()
        self.library_repo = LibraryRepository()

    def review_run(self, run_id: str):
        run = self.runs_repo.get_run(run_id)
        if not run:
            self.console.print(f"[bold red]Run not found:[/bold red] {run_id}")
            return

        self.console.print(Panel(f"[bold green]Editorial Review Session[/bold green]\nRun ID: [cyan]{run.run_id}[/cyan]\nTopic: {run.topic or 'General'}\nCandidates: {len(run.decisions)}", expand=False))

        if not run.decisions:
            self.console.print("[yellow]No evaluated candidates found in this run.[/yellow]")
            return

        cand_map = {c.id: c for c in run.candidates}

        for idx, dec in enumerate(run.decisions, 1):
            cand = cand_map.get(dec.candidate_id)
            if not cand:
                continue

            self.console.print("\n" + "=" * 60)
            self.console.print(f"[bold yellow]Candidate {idx} of {len(run.decisions)}[/bold yellow] (ID: [dim]{cand.id}[/dim])")
            if dec.human_verdict:
                self.console.print(f"[bold cyan]Current Verdict:[/bold cyan] {dec.human_verdict.upper()}")

            # Render observation text
            text_to_display = dec.edited_text or cand.text
            self.console.print(Panel(f"[bold white]{text_to_display}[/bold white]", title="Observation Text", border_style="blue"))

            # Render Scores Table
            table = Table(title="Editorial Dimension Scores (0-2)", show_header=True, header_style="bold magenta")
            table.add_column("Dimension", style="cyan")
            table.add_column("Score", justify="center")
            table.add_column("Reasoning", style="dim")

            b = dec.breakdown
            table.add_row("Concrete (Physical Truth)", f"[{'green' if b.concrete.score >= 1 else 'red'}]{b.concrete.score}/2[/]", b.concrete.reason)
            table.add_row("Fresh (Unusual Angle)", f"[{'green' if b.fresh.score >= 1 else 'red'}]{b.fresh.score}/2[/]", b.fresh.reason)
            table.add_row("Human (Quiet Friend Voice)", f"{b.human.score}/2", b.human.reason)
            table.add_row("Economy (Word Simplicity)", f"{b.economy.score}/2", b.economy.reason)
            table.add_row("Interpretation (Silence)", f"{b.interpretation.score}/2", b.interpretation.reason)
            table.add_row("Shareability (1-to-1 Resonance)", f"{b.shareability.score}/2", b.shareability.reason)
            table.add_row("[bold]Total Score[/bold]", f"[bold yellow]{dec.total_score}/12[/bold yellow]", f"Status: [bold]{dec.status.value}[/bold]")
            self.console.print(table)

            # Render Model Consensus & Disagreement
            if dec.judge_evaluations:
                consensus_panel = ""
                for ev in dec.judge_evaluations:
                    status_badge = "[bold green]PASS[/bold green]" if ev.pass_check else "[bold red]FAIL[/bold red]"
                    consensus_panel += f"• {ev.judge_type.value.capitalize()} ({ev.provider}): {status_badge} - {ev.critique}\n"
                self.console.print(Panel(consensus_panel.strip(), title="Model Judgments & Consensus", border_style="cyan"))

            # Interactive Prompt
            action = Prompt.ask(
                "\nAction",
                choices=["a", "r", "e", "s", "q"],
                default="s",
                show_choices=True,
                show_default=True
            )

            if action == "a":
                notes = Prompt.ask("Optional editorial approval note", default="")
                self.runs_repo.update_decision(run.run_id, cand.id, "approved", notes=notes or None)
                self.console.print("[bold green]✓ Approved.[/bold green]")
            elif action == "r":
                reason = Prompt.ask("Rejection reason", default="Did not meet voice/editorial bar")
                self.runs_repo.update_decision(run.run_id, cand.id, "rejected", notes=reason)
                self.console.print("[bold red]✗ Rejected.[/bold red]")
            elif action == "e":
                self.console.print("[dim]Enter new edited observation text (press enter twice when done):[/dim]")
                lines = []
                while True:
                    line = input()
                    if not line and lines and not lines[-1]:
                        break
                    lines.append(line)
                edited = "\n".join(lines).strip()
                if edited:
                    self.runs_repo.update_decision(run.run_id, cand.id, "approved", notes="Edited and approved by human", edited_text=edited)
                    self.console.print("[bold green]✓ Saved edit & Approved.[/bold green]")
            elif action == "s":
                self.console.print("[dim]Skipped.[/dim]")
            elif action == "q":
                self.console.print("[yellow]Exiting review session.[/yellow]")
                break

        self.console.print("\n[bold green]Review session completed.[/bold green]")
