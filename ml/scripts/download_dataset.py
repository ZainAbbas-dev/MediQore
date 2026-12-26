"""M4 FE-1: download the Mendeley Maternal health risk data (P0-10).

    python scripts/download_dataset.py                       # download from Mendeley Data
    python scripts/download_dataset.py --from-file PATH.csv  # use a copy you downloaded yourself

Saves the CSV to ml/data/raw/Mathernal_Risk.csv (git-ignored, the file has
names), checks its columns and labels, and compares its SHA-256 with the value
Mendeley publishes for the file.

Source: https://data.mendeley.com/datasets/ckhgtgdg4f/1 (CC BY 4.0). Cite it in the report.
"""

from __future__ import annotations

import argparse
import hashlib
import io
import sys
import urllib.request
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from mediqore_ml.dataset import DEFAULT_CSV, class_balance, clean, load  # noqa: E402

URL = "https://data.mendeley.com/public-api/zip/ckhgtgdg4f/download/1"
# Published by Mendeley for version 1 of the file (6,103 rows).
EXPECTED_SHA256 = "2d5b35af3c401329ce3dfd8ef0fb48057f66570e7bae24f6f40c970cb012ae0b"


def extract_csv(archive: bytes) -> bytes:
    """Returns the single CSV file inside the Mendeley zip archive."""
    with zipfile.ZipFile(io.BytesIO(archive)) as zf:
        names = [n for n in zf.namelist() if n.lower().endswith(".csv") and not n.startswith("__MACOSX")]
        if len(names) != 1:
            raise ValueError(f"expected one CSV in the archive, found {names}")
        return zf.read(names[0])


def save(data: bytes, target: Path) -> str:
    """Writes the CSV, checks it and returns its SHA-256."""
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data)
    try:
        load(target)
    except ValueError:
        target.unlink()
        raise
    return hashlib.sha256(data).hexdigest()


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--from-file", type=Path, help="CSV you already downloaded (from the Mendeley page)")
    parser.add_argument("--out", type=Path, default=DEFAULT_CSV, help=f"where to save it (default {DEFAULT_CSV})")
    args = parser.parse_args(argv)

    if args.from_file:
        data = args.from_file.read_bytes()
    else:
        print(f"Downloading {URL}")
        with urllib.request.urlopen(URL, timeout=60) as response:  # noqa: S310 (fixed https URL)
            data = extract_csv(response.read())

    digest = save(data, args.out)
    df, report = clean(load(args.out))
    print(f"Saved {args.out} ({report['raw_rows']} rows, {report['clean_rows']} after cleaning)")
    print(class_balance(df).to_string())
    if digest == EXPECTED_SHA256:
        print("SHA-256 matches the value published by Mendeley.")
    else:
        print(f"Note: SHA-256 {digest} differs from the published value ({EXPECTED_SHA256}).")
        print("The data may have changed; re-run the notebook and compare its numbers.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
