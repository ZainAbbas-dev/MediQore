"""Tests for scripts/download_dataset.py without the network."""

import importlib.util
import io
import zipfile
from pathlib import Path

import pytest

SCRIPT = Path(__file__).parent.parent / "scripts" / "download_dataset.py"
spec = importlib.util.spec_from_file_location("download_dataset", SCRIPT)
download_dataset = importlib.util.module_from_spec(spec)
spec.loader.exec_module(download_dataset)


def zip_of(files):
    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, "w") as zf:
        for name, data in files.items():
            zf.writestr(name, data)
    return buffer.getvalue()


def test_extracts_the_csv_from_the_archive():
    archive = zip_of({"Maternal health risk data/Mathernal_Risk.csv": b"a,b", "readme.txt": b"x"})
    assert download_dataset.extract_csv(archive) == b"a,b"


def test_refuses_an_archive_without_exactly_one_csv():
    with pytest.raises(ValueError, match="one CSV"):
        download_dataset.extract_csv(zip_of({"readme.txt": b"x"}))


def test_from_file_saves_and_checks_the_copy(csv, tmp_path, capsys):
    out = tmp_path / "raw" / "copy.csv"
    assert download_dataset.main(["--from-file", str(csv), "--out", str(out)]) == 0
    assert out.read_bytes() == csv.read_bytes()
    printed = capsys.readouterr().out
    assert "246 rows, 241 after cleaning" in printed
    assert "differs from the published value" in printed  # the made-up file is not the real one
    assert "Test Person" not in printed


def test_an_invalid_file_is_not_kept(tmp_path):
    bad = tmp_path / "bad.csv"
    bad.write_text("a,b\n1,2\n")
    out = tmp_path / "raw" / "copy.csv"
    with pytest.raises(ValueError):
        download_dataset.main(["--from-file", str(bad), "--out", str(out)])
    assert not out.exists()
