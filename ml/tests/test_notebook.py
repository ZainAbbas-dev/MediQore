"""Runs the exploratory notebook end to end on made-up data."""

from pathlib import Path

import nbformat
from nbclient import NotebookClient

NOTEBOOKS = Path(__file__).parent.parent / "notebooks"


def test_exploration_notebook_runs(csv, monkeypatch):
    monkeypatch.setenv("MEDIQORE_RISK_CSV", str(csv))  # the kernel inherits this
    monkeypatch.setenv("MPLBACKEND", "Agg")
    nb = nbformat.read(NOTEBOOKS / "01_dataset_exploration.ipynb", as_version=4)
    NotebookClient(nb, timeout=120, kernel_name="python3", resources={"metadata": {"path": str(NOTEBOOKS)}}).execute()
    printed = "".join(o.get("text", "") for cell in nb.cells for o in cell.get("outputs", []))
    assert "made_up.csv: 246 rows" in printed
