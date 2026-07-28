"""
__APP_NAME__ -- management CLI.

Usage:
    uv run cli docs serve
    uv run cli docs build
    uv run cli test [unit|integration|all]
"""
import subprocess
import sys
from enum import Enum
from pathlib import Path
from typing import Optional

import typer
from rich.console import Console
from rich.panel import Panel

ROOT_DIR   = Path(__file__).parent
MKDOCS_CFG = ROOT_DIR / "mkdocs.yml"
SITE_DIR   = ROOT_DIR / "site"

console = Console()
app     = typer.Typer(help="__APP_NAME__ -- management CLI.")


class TestSuite(str, Enum):
    unit        = "unit"
    integration = "integration"
    all         = "all"


def _run(*args: str) -> None:
    result = subprocess.run(list(args), cwd=ROOT_DIR)
    if result.returncode != 0:
        raise typer.Exit(result.returncode)


# -- docs -----------------------------------------------------------------------

docs_app = typer.Typer(help="Build or serve the project documentation.")
app.add_typer(docs_app, name="docs")


@docs_app.command("serve")
def docs_serve(
    port: int = typer.Option(8000, "--port", "-p", help="Docs server port."),
) -> None:
    """Serve the documentation locally with live reload (http://127.0.0.1:<port>)."""
    console.print(f"[green]Docs at http://127.0.0.1:{port}[/green]\n")
    _run("mkdocs", "serve", "--config-file", str(MKDOCS_CFG), "--dev-addr", f"127.0.0.1:{port}")


@docs_app.command("build")
def docs_build() -> None:
    """Build the static documentation site into site/."""
    console.print("[green]Building documentation...[/green]")
    _run("mkdocs", "build", "--config-file", str(MKDOCS_CFG))
    console.print(f"[green]Built into {SITE_DIR}[/green]")


# -- test -------------------------------------------------------------------------

@app.command("test")
def test(
    suite: TestSuite = typer.Argument(TestSuite.all, help="Which suite to run."),
    verbose: bool = typer.Option(False, "--verbose", "-v", help="Verbose output (pytest -v)."),
    keyword: Optional[str] = typer.Option(None, "--keyword", "-k", help="Filter tests by name (pytest -k)."),
) -> None:
    """Run the project's tests with pytest."""
    paths = {
        TestSuite.unit: ["tests/unit/"],
        TestSuite.integration: ["tests/integration/"],
        TestSuite.all: ["tests/unit/", "tests/integration/"],
    }[suite]

    console.print(Panel(
        f"[bold]Suite:[/bold] {suite.value}   [bold]Paths:[/bold] {', '.join(paths)}",
        title="__APP_NAME__ -- tests",
    ))

    cmd = [sys.executable, "-m", "pytest", *paths]
    if verbose:
        cmd.append("-v")
    if keyword:
        cmd.extend(["-k", keyword])

    _run(*cmd)


if __name__ == "__main__":
    app()
