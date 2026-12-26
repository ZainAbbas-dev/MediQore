"""Loading, auditing and cleaning the Mendeley Maternal health risk data (M4 FE-1, P0-10).

M. M. Hossain, "Maternal health risk data", Mendeley Data, V1, 2025,
doi 10.17632/ckhgtgdg4f.1, CC BY 4.0. ``scripts/download_dataset.py`` saves it to
``ml/data/raw/``; it is never committed. The CSV has a name and a patient ID in
every row: they are used here to keep one person's rows on one side of a split,
and nothing in this package prints or saves them.
"""

from __future__ import annotations

import hashlib
import os
from pathlib import Path

import pandas as pd

ML_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_CSV = ML_ROOT / "data" / "raw" / "Mathernal_Risk.csv"  # the name Mendeley serves
CSV_ENV_VAR = "MEDIQORE_RISK_CSV"  # overrides DEFAULT_CSV, e.g. for tests
DOI = "10.17632/ckhgtgdg4f.1"

_RENAMED = {
    "Patient ID": "PatientID",
    "Name": "Name",
    "Age": "Age",
    "Body Temperature(F)": "BodyTemp",
    "Heart rate(bpm)": "HeartRate",
    "Systolic Blood Pressure(mm Hg)": "SystolicBP",
    "Diastolic Blood Pressure(mm Hg)": "DiastolicBP",
    "BMI(kg/m 2)": "BMI",
    "Blood Glucose(HbA1c)": "HbA1c",
    "Blood Glucose(Fasting hour-mg/dl)": "FastingGlucose",
    "Status": "RiskLevel",
}
TARGET = "RiskLevel"
CLASSES = ["low", "mid", "high"]  # from the lowest to the highest; also the order of the model's output
MEASUREMENTS = ["Age", "SystolicBP", "DiastolicBP", "BodyTemp", "HeartRate", "BMI", "HbA1c", "FastingGlucose"]

# The two input sets of BO-2. BMI and HbA1c are left out: the LHW does not record them.
INPUT_SETS = {
    "five_feature": ["SystolicBP", "DiastolicBP", "BodyTemp", "HeartRate", "Age"],
    "six_feature": ["SystolicBP", "DiastolicBP", "BodyTemp", "HeartRate", "Age", "FastingGlucose"],
}

# Units after the audit in notebooks/01_dataset_exploration.ipynb. The file heads
# its fasting glucose "mg/dl", but every value lies between 3.5 and 8.9: that is
# mmol/L (63 to 160 mg/dL). HbA1c of 30 to 50 is mmol/mol.
UNITS = {
    "Age": "years",
    "SystolicBP": "mmHg",
    "DiastolicBP": "mmHg",
    "BodyTemp": "°F",
    "HeartRate": "beats/min",
    "BMI": "kg/m²",
    "HbA1c": "mmol/mol",
    "FastingGlucose": "mmol/L",
}
GLUCOSE_MMOL_L = (2.0, 35.0)  # a column outside this is in another unit


def csv_path() -> Path:
    """Where the dataset is read from: $MEDIQORE_RISK_CSV, else ml/data/raw/."""
    return Path(os.environ.get(CSV_ENV_VAR, DEFAULT_CSV))


def file_sha256(path: str | Path) -> str:
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def load(path: str | Path | None = None) -> pd.DataFrame:
    """Reads the CSV with short column names and labels low, mid and high.

    Raises ValueError if the file does not look like the Mendeley dataset.
    """
    path = Path(path) if path is not None else csv_path()
    if not path.exists():
        raise FileNotFoundError(f"{path} not found. Run: python scripts/download_dataset.py")
    df = pd.read_csv(path, encoding="utf-8-sig")
    df.columns = [str(c).strip() for c in df.columns]
    if list(df.columns) != list(_RENAMED):
        raise ValueError(f"expected columns {list(_RENAMED)}, got {list(df.columns)}")
    df = df.rename(columns=_RENAMED)
    if df.empty:
        raise ValueError("the dataset has no rows")
    if df[[*MEASUREMENTS, TARGET]].isna().any().any():
        raise ValueError("the dataset has missing values")
    not_numeric = [c for c in MEASUREMENTS if not pd.api.types.is_numeric_dtype(df[c])]
    if not_numeric:
        raise ValueError(f"non-numeric values in {not_numeric}")
    labels = df[TARGET].str.strip().str.lower()
    unknown = sorted(set(labels) - {f"{c} risk" for c in CLASSES})
    if unknown:
        raise ValueError(f"unknown {TARGET} values {unknown}")
    df[TARGET] = labels.str.removesuffix(" risk")
    low, high = GLUCOSE_MMOL_L
    if not df["FastingGlucose"].between(low, high).all():
        raise ValueError("fasting glucose is not in mmol/L")
    return df


def implausible(df: pd.DataFrame) -> pd.DataFrame:
    """One yes/no column per data-entry error. These describe the file, they are no clinical rules."""
    return pd.DataFrame(
        {
            "age outside 10 to 60": ~df["Age"].between(10, 60),
            "temperature outside 90 to 110 °F": ~df["BodyTemp"].between(90, 110),
            "diastolic BP below 30": df["DiastolicBP"] < 30,
            "diastolic BP not below systolic BP": df["DiastolicBP"] >= df["SystolicBP"],
        }
    )


def clean(df: pd.DataFrame) -> tuple[pd.DataFrame, dict[str, int]]:
    """Drops impossible rows, then rows whose measurements and label are all the same.

    Nothing is corrected or filled in. Returns the rows left and the counts.
    """
    problems = implausible(df)
    kept = df[~problems.any(axis=1)]
    unique = kept.drop_duplicates([*MEASUREMENTS, TARGET])
    report = {
        "raw_rows": len(df),
        **{f"dropped: {name}": int(problems[name].sum()) for name in problems},
        "dropped_implausible": int(problems.any(axis=1).sum()),
        "dropped_duplicates": len(kept) - len(unique),
        "clean_rows": len(unique),
    }
    return unique.reset_index(drop=True), report


def groups(df: pd.DataFrame) -> pd.Series:
    """A group number per row, so that related rows never sit on both sides of a split.

    Rows belong together when the five default measurements are identical (the
    model could not tell them apart) or when the name is the same (possibly one
    woman). Groups that share a row are joined.
    """
    parent = list(range(len(df)))

    def root(i: int) -> int:
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    names = df["Name"].fillna("").str.casefold().str.split().str.join(" ")
    vectors = pd.Series(list(df[INPUT_SETS["five_feature"]].itertuples(index=False, name=None)), index=df.index)
    for keys in (names[names != ""], vectors):
        first: dict = {}
        for label, key in keys.items():
            i = df.index.get_loc(label)
            if key in first:
                parent[root(i)] = root(first[key])
            else:
                first[key] = i
    return pd.Series([root(i) for i in range(len(df))], index=df.index, name="group")


def class_balance(df: pd.DataFrame) -> pd.DataFrame:
    """Rows per risk level, from low to high, with counts and shares."""
    counts = df[TARGET].value_counts().reindex(CLASSES, fill_value=0)
    return pd.DataFrame({"rows": counts, "share": (counts / counts.sum()).round(3)})


def duplicate_report(df: pd.DataFrame, features: list[str]) -> dict[str, int]:
    """How often the same ``features`` come back, and how often with another label."""
    labels = df.groupby(features)[TARGET].nunique()
    return {
        "rows": len(df),
        "repeated_rows": int(df.duplicated(features).sum()),
        "readings_with_more_than_one_label": int((labels > 1).sum()),
    }
