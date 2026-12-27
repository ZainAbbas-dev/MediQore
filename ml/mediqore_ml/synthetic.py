"""Made-up training rows for readings the Mendeley data lacks, and scenario checks (M4 FE-1, amendment A4).

The dataset has no low-risk woman with a systolic BP below 120 mmHg and nobody
below 90, so a model trained on it alone calls a healthy 110/70 high risk
(decision 0007). The rows made here fill that gap. They hold no real person
(LI-10), take part in training only and never in a score of the real data.

Every range that exists in the Clinical Rules Table is read from it. The others
are in PROPOSED: they wait for the Clinical Advisor, like the table itself.
"""

from __future__ import annotations

import json
from dataclasses import dataclass

import numpy as np
import pandas as pd

from . import dataset

RULES = dataset.ML_ROOT.parent / "clinical-rules" / "clinical-rules.json"

# Not in the Clinical Rules Table; pending clinical review.
PROPOSED = {
    "fasting_glucose_normal_mmol_l": [3.6, 5.0],  # WHO 2013: gestational diabetes from 5.1
    "fasting_glucose_diabetes_mmol_l": 7.0,  # WHO 2013: diabetes in pregnancy
    "low_systolic_bp_floor_mmhg": 70,
    "fast_pulse_bpm": [111, 150],
    "youngest_age": 15,
    "oldest_age": 45,
}


@dataclass(frozen=True)
class Limits:
    """The table's values, in the units of the training data."""

    systolic: tuple[int, int]
    diastolic: tuple[int, int]
    temperature_f: tuple[float, float]
    pulse: tuple[int, int]
    age: tuple[int, int]
    raised: tuple[int, int]
    severe: tuple[int, int]
    fever_f: float


def _values(condition: dict, field: str) -> list[float]:
    """Every value ``field`` is compared with inside a rule's condition."""
    if "field" in condition:
        return [condition["value"]] if condition["field"] == field else []
    return [v for part in (*condition.get("any", []), *condition.get("all", [])) for v in _values(part, field)]


def limits() -> Limits:
    table = json.loads(RULES.read_text("utf-8"))
    vitals = {name: v.get("normal") for name, v in table["visit_entry_checks"]["vitals"].items()}
    rules = {r["id"]: r["when"] for r in table["maternal_risk"]["rules"]}
    flags = {f["id"]: f["when"] for f in table["obstetric_history_flags"]["flags"]}

    def pressure(rule: str) -> tuple[int, int]:
        return (_values(rules[rule], "systolicBpMmhg")[0], _values(rules[rule], "diastolicBpMmhg")[0])

    return Limits(
        systolic=tuple(vitals["systolicBpMmhg"]),
        diastolic=tuple(vitals["diastolicBpMmhg"]),
        temperature_f=tuple(_fahrenheit(c) for c in vitals["temperatureC"]),
        pulse=tuple(vitals["pulseBpm"]),
        age=(flags["adolescent_pregnancy"]["value"], flags["advanced_maternal_age"]["value"] - 1),
        raised=pressure("raised_bp"),
        severe=pressure("severe_hypertension"),
        fever_f=_fahrenheit(_values(rules["high_fever_with_danger_sign"], "temperatureC")[0]),
    )


def normal_ranges() -> dict[str, tuple[float, float]]:
    """The normal range of each model input."""
    at = limits()
    return {
        "SystolicBP": at.systolic,
        "DiastolicBP": at.diastolic,
        "BodyTemp": at.temperature_f,
        "HeartRate": at.pulse,
        "Age": at.age,
        "FastingGlucose": tuple(PROPOSED["fasting_glucose_normal_mmol_l"]),
    }


def _fahrenheit(celsius: float) -> float:
    return round(celsius * 9 / 5 + 32, 2)


def _around(rng, centre: float, spread: float, low: float, high: float, n: int) -> np.ndarray:
    """Normally distributed values, drawn again until they lie inside the range."""
    values = rng.normal(centre, spread, n)
    while (outside := (values < low) | (values > high)).any():
        values[outside] = rng.normal(centre, spread, int(outside.sum()))
    return values


def healthy(rng, n: int, at: Limits) -> pd.DataFrame:
    """All readings inside the normal ranges of the table, most of them near the middle."""
    systolic = _around(rng, 110, 10, *at.systolic, n).round()
    diastolic = np.minimum(_around(rng, 70, 6, *at.diastolic, n).round(), systolic - 20)
    return pd.DataFrame(
        {
            "SystolicBP": systolic,
            "DiastolicBP": np.maximum(diastolic, at.diastolic[0]),
            "BodyTemp": _around(rng, 98.4, 0.5, *at.temperature_f, n).round(1),
            "HeartRate": _around(rng, 80, 9, *at.pulse, n).round(),
            "Age": rng.integers(at.age[0], at.age[1] + 1, n),
            "FastingGlucose": _around(rng, 4.5, 0.3, *PROPOSED["fasting_glucose_normal_mmol_l"], n).round(1),
        }
    ).astype(float)


def low_bp(rng, n: int, at: Limits) -> pd.DataFrame:
    """Systolic BP below the normal range: WHO PCPNC reads it as a sign of shock."""
    systolic = rng.integers(PROPOSED["low_systolic_bp_floor_mmhg"], at.systolic[0], n)
    return healthy(rng, n, at).assign(
        SystolicBP=systolic,
        DiastolicBP=systolic - rng.integers(25, 41, n),
        HeartRate=rng.integers(at.pulse[0], 131, n),
    )


def raised_bp(rng, n: int, at: Limits) -> pd.DataFrame:
    """At or above the raised BP of the table, below its severe BP."""
    return healthy(rng, n, at).assign(
        SystolicBP=rng.integers(at.raised[0], at.severe[0], n),
        DiastolicBP=rng.integers(at.raised[1], at.severe[1], n),
    )


def just_raised_bp(rng, n: int, at: Limits) -> pd.DataFrame:
    """The first readings that count as raised. The dataset labels many rows at exactly 140/90 low."""
    return healthy(rng, n, at).assign(
        SystolicBP=at.raised[0] + rng.integers(0, 4, n),
        DiastolicBP=at.raised[1] + rng.integers(0, 4, n),
    )


def under_age(rng, n: int, at: Limits) -> pd.DataFrame:
    """Healthy readings below the usual age. The table shows a flag for it and leaves the level alone."""
    return healthy(rng, n, at).assign(Age=rng.integers(PROPOSED["youngest_age"], at.age[0], n))


def older(rng, n: int, at: Limits) -> pd.DataFrame:
    """Healthy readings from the age that the table flags; the flag does not change the level."""
    return healthy(rng, n, at).assign(Age=rng.integers(at.age[1] + 1, PROPOSED["oldest_age"] + 1, n))


def severe_bp(rng, n: int, at: Limits) -> pd.DataFrame:
    return healthy(rng, n, at).assign(
        SystolicBP=rng.integers(at.severe[0], at.severe[0] + 30, n),
        DiastolicBP=rng.integers(at.raised[1] + 5, at.severe[1] + 15, n),
    )


def fever(rng, n: int, at: Limits) -> pd.DataFrame:
    return healthy(rng, n, at).assign(BodyTemp=rng.uniform(at.fever_f, at.fever_f + 3.5, n).round(1))


def fast_pulse(rng, n: int, at: Limits) -> pd.DataFrame:
    low, high = PROPOSED["fast_pulse_bpm"]
    return healthy(rng, n, at).assign(HeartRate=rng.integers(low, high + 1, n))


def high_sugar(rng, n: int, at: Limits) -> pd.DataFrame:
    return healthy(rng, n, at).assign(
        FastingGlucose=rng.uniform(PROPOSED["fasting_glucose_diabetes_mmol_l"], 12, n).round(1)
    )


@dataclass(frozen=True)
class Scenario:
    make: callable
    level: str  # the label of a training row; for a check, the lowest level that is right
    share: float = 0.0  # training rows per healthy row; 0 = the real data covers it, so it is only checked
    needs: str | None = None  # a feature the scenario is about


SCENARIOS = {
    "healthy": Scenario(healthy, "low", 1.0),
    "healthy_under_18": Scenario(under_age, "low", 0.125),
    "healthy_35_or_older": Scenario(older, "low", 0.125),
    "low_bp": Scenario(low_bp, "high", 0.25),
    "raised_bp": Scenario(raised_bp, "mid", 0.25),
    "just_raised_bp": Scenario(just_raised_bp, "mid", 0.25),
    "severe_bp": Scenario(severe_bp, "high"),
    "fever": Scenario(fever, "mid", 0.25),
    "fast_pulse": Scenario(fast_pulse, "mid", 0.25),
    "high_fasting_sugar": Scenario(high_sugar, "mid", needs="FastingGlucose"),
}


def training_rows(healthy_rows: int, seed: int) -> pd.DataFrame:
    """The made-up rows to add to a training set: ``healthy_rows`` and the matching danger rows."""
    rng, at = np.random.default_rng(seed), limits()
    parts = [
        s.make(rng, round(healthy_rows * s.share), at).assign(**{dataset.TARGET: s.level})
        for s in SCENARIOS.values()
        if s.share
    ]
    return pd.concat(parts, ignore_index=True)


def check_rows(seed: int, n: int = 400) -> dict[str, pd.DataFrame]:
    """Fresh rows of every scenario. The seed must differ from the training seed."""
    rng, at = np.random.default_rng(seed), limits()
    return {name: s.make(rng, n, at) for name, s in SCENARIOS.items()}


def right_share(name: str, predicted: np.ndarray) -> float:
    """Healthy rows must be low; a danger scenario must reach at least its level."""
    level = dataset.CLASSES.index(SCENARIOS[name].level)
    right = predicted == level if level == 0 else predicted >= level
    return round(float(right.mean()), 4)
