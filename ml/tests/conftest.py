"""A made-up dataset in the Mendeley file's format (LI-10), so the tests need no download."""

import numpy as np
import pandas as pd
import pytest

HEADERS = [
    "Patient ID", "Name", "Age", "Body Temperature(F) ", "Heart rate(bpm)", "Systolic Blood Pressure(mm Hg)",
    "Diastolic Blood Pressure(mm Hg)", "BMI(kg/m 2)", "Blood Glucose(HbA1c)", "Blood Glucose(Fasting hour-mg/dl)",
    "Status",
]  # fmt: skip
CENTRES = {
    "low": (24, 98.4, 78, 118, 76, 4.6),
    "mid": (29, 98.8, 88, 138, 89, 5.6),
    "high": (36, 100.2, 104, 162, 104, 7.2),
}
SPREAD = (3, 0.5, 6, 7, 4, 0.4)


def made_up_rows(per_class: int = 80, seed: int = 7) -> pd.DataFrame:
    rng = np.random.default_rng(seed)
    rows = []
    for status, centre in CENTRES.items():
        for _ in range(per_class):
            age, temperature, pulse, systolic, diastolic, glucose = rng.normal(centre, SPREAD)
            number = len(rows) + 1
            rows.append(
                [number, f"Test Person {number}", int(max(age, 15)), round(temperature, 1), int(pulse), int(systolic),
                 int(min(diastolic, systolic - 10)), round(rng.uniform(18, 27), 1), int(rng.integers(30, 45)),
                 round(max(glucose, 3), 1), f"{status} risk"]
            )  # fmt: skip
    return pd.DataFrame(rows, columns=HEADERS)


@pytest.fixture(scope="session")
def raw() -> pd.DataFrame:
    """240 made-up rows, then four impossible ones, one full repeat and one repeated name."""
    df = made_up_rows()
    bad = df.head(4).copy()
    bad["Patient ID"] = range(1001, 1005)
    bad["Name"] = [f"Impossible {i}" for i in range(4)]
    bad.iloc[0, 2] = 250
    bad.iloc[1, 3] = 39.6
    bad.iloc[2, 6] = 9
    bad.iloc[3, 6] = bad.iloc[3, 5] + 2
    repeat = df.iloc[[10]].assign(**{"Patient ID": 2001, "Name": "Repeated Row"})
    same_name = df.iloc[[100]].assign(**{"Patient ID": 2002, "Name": "test  PERSON 1"})
    same_name["Heart rate(bpm)"] += 1
    return pd.concat([df, bad, repeat, same_name], ignore_index=True)


@pytest.fixture(scope="session")
def csv(raw, tmp_path_factory):
    path = tmp_path_factory.mktemp("data") / "made_up.csv"
    raw.to_csv(path, index=False)
    return path
