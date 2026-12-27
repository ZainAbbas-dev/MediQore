"""M4 FE-1, FE-2: train, choose, explain and export the maternal risk models (BO-2).

    python -m mediqore_ml.train            # writes the app's files, the test vectors and the metrics
    python -m mediqore_ml.train --check    # trains and reports, writes nothing

The protocol: clean and deduplicate, keep related rows together, set aside a
stratified 20% hold-out set, compare Logistic Regression, Random Forest and
Gradient Boosting in five stratified folds of the rest with SMOTE and scaling
fitted inside each training fold, choose the model and its high-risk threshold
on the validation folds alone, and score the hold-out set once.

Made-up rows for readings the dataset lacks (synthetic.py, amendment A4) are
added to what a model is fitted on, never to a validation fold or the hold-out
set. Fresh made-up rows check the scenarios, reported apart from the real scores.
"""

from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass
from pathlib import Path

import numpy as np
import pandas as pd
from imblearn.over_sampling import SMOTE
from imblearn.pipeline import Pipeline
from sklearn.base import clone
from sklearn.ensemble import GradientBoostingClassifier, RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import StratifiedGroupKFold
from sklearn.preprocessing import StandardScaler

from . import dataset, evaluate, explain, export, synthetic

SEED = 42
FOLDS = 5
MODEL_VERSION = "1.2"
HEALTHY_ROWS = 800  # made-up healthy rows; synthetic.SCENARIOS adds the danger rows in proportion
SCENARIO_SEEDS = {"training": 7, "selection": 1001, "report": 2002}
SCENARIO_TARGET = 0.95  # share of each scenario's fresh rows that must come out right
REPO = dataset.ML_ROOT.parent
APP_ASSETS = REPO / "mobile" / "assets" / "risk"
TEST_VECTORS = REPO / "mobile" / "test" / "risk" / "model-vectors.json"
METRICS = dataset.ML_ROOT / "reports" / "metrics.json"

# Made-up visits, each with the lowest level that is right; a "low" visit must be low.
# The shipped files are checked against them in CI (tests/test_train.py).
_EVERYDAY = {"SystolicBP": 110, "DiastolicBP": 70, "BodyTemp": 98.6, "HeartRate": 80, "Age": 25, "FastingGlucose": 4.6}
_BP = {
    "low": [(95, 62), (100, 65), (110, 70), (115, 75), (120, 80), (130, 84)],
    "mid": [(140, 90), (150, 96), (145, 80), (125, 95)],
    "high": [(165, 105), (160, 110), (85, 55), (75, 45)],
}
VISITS = [
    ({**_EVERYDAY, "SystolicBP": s, "DiastolicBP": d}, level) for level, pairs in _BP.items() for s, d in pairs
] + [
    ({**_EVERYDAY, **change}, level)
    for change, level in [
        ({"BodyTemp": 97.7}, "low"),
        ({"HeartRate": 65}, "low"),
        ({"HeartRate": 95}, "low"),
        ({"Age": 19}, "low"),
        ({"Age": 33}, "low"),
        ({"Age": 16}, "low"),
        ({"Age": 38}, "low"),
        ({"Age": 42}, "low"),
        ({"BodyTemp": 100.4}, "mid"),
        ({"BodyTemp": 100.6}, "mid"),
        ({"BodyTemp": 103.1}, "mid"),
        ({"HeartRate": 125}, "mid"),
        ({"FastingGlucose": 7.5}, "mid"),
        ({"FastingGlucose": 11.0}, "mid"),
    ]
]


def candidates(seed: int = SEED) -> dict[str, Pipeline]:
    """The three algorithms of BO-2 with a few sizes each, all small enough for a phone."""

    def pipeline(model) -> Pipeline:
        # Trees split on raw readings: scaling adds nothing, and its rounding makes
        # the ONNX file take the other branch at a threshold.
        scale = [("scale", StandardScaler())] if isinstance(model, LogisticRegression) else []
        return Pipeline([("smote", SMOTE(random_state=seed)), *scale, ("model", model)])

    found = {
        f"logistic_regression C={c}": LogisticRegression(C=c, max_iter=2000, random_state=seed) for c in (0.1, 1, 10)
    }
    found |= {
        f"random_forest leaf={leaf}": RandomForestClassifier(
            n_estimators=150, min_samples_leaf=leaf, random_state=seed, n_jobs=-1
        )
        for leaf in (2, 5, 10)
    }
    found |= {
        f"gradient_boosting depth={depth}": GradientBoostingClassifier(
            n_estimators=150, max_depth=depth, learning_rate=0.1, random_state=seed
        )
        for depth in (2, 3, 4)
    }
    return {name: pipeline(model) for name, model in found.items()}


def labels(df: pd.DataFrame) -> np.ndarray:
    return df[dataset.TARGET].map(dataset.CLASSES.index).to_numpy()


def split(df: pd.DataFrame, seed: int = SEED) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Training rows and the 20% hold-out set, stratified, with every group on one side."""
    folds = StratifiedGroupKFold(n_splits=5, shuffle=True, random_state=seed)
    train, test = next(folds.split(df, labels(df), dataset.groups(df)))
    return df.iloc[train].reset_index(drop=True), df.iloc[test].reset_index(drop=True)


def folds_of(train: pd.DataFrame, seed: int = SEED) -> list[tuple[np.ndarray, np.ndarray]]:
    splitter = StratifiedGroupKFold(n_splits=FOLDS, shuffle=True, random_state=seed)
    return list(splitter.split(train, labels(train), dataset.groups(train)))


def out_of_fold(model: Pipeline, x: pd.DataFrame, y: np.ndarray, folds, extra: pd.DataFrame) -> np.ndarray:
    """Each real training row's probabilities from the model that did not see it.

    ``extra`` holds the made-up rows: every fold is fitted with them, none is scored.
    """
    result = np.zeros((len(x), len(dataset.CLASSES)))
    for fit, check in folds:
        fitted = clone(model).fit(*_with(x.iloc[fit], y[fit], extra))
        result[check] = fitted.predict_proba(x.iloc[check])
    return result


def _with(x: pd.DataFrame, y: np.ndarray, extra: pd.DataFrame) -> tuple[pd.DataFrame, np.ndarray]:
    return pd.concat([x, extra[list(x.columns)]], ignore_index=True), np.concatenate([y, labels(extra)])


def scenario_scores(model: Pipeline, threshold: float, features: list[str], seed: int) -> dict[str, float]:
    """The share of fresh made-up rows of each scenario that the model gets right."""
    return {
        name: synthetic.right_share(
            name, evaluate.classes_from_probabilities(model.predict_proba(rows[features]), threshold)
        )
        for name, rows in synthetic.check_rows(seed).items()
        if synthetic.SCENARIOS[name].needs in (None, *features)
    }


def _rank(selection: dict) -> tuple:
    """Candidates that get every scenario right first, then BO-2: high-risk recall, then macro-F1."""
    return (min(selection["scenarios"].values()) >= SCENARIO_TARGET, *evaluate.rank(selection))


@dataclass
class Trained:
    """One finished input set."""

    features: list[str]
    name: str
    model: Pipeline
    threshold: float
    clip: dict[str, list[float]]
    onnx: bytes
    parity: float
    reasons: dict[str, list[dict]]
    report: dict


def train_input_set(
    train: pd.DataFrame, test: pd.DataFrame, features: list[str], models: dict[str, Pipeline], extra: pd.DataFrame
):
    x, y, folds = train[features], labels(train), folds_of(train)
    fit_x, fit_y = _with(x, y, extra)
    fitted, selections = {}, {}
    for name, m in models.items():
        chosen = evaluate.choose_threshold(y, out_of_fold(m, x, y, folds, extra))
        fitted[name] = clone(m).fit(fit_x, fit_y)
        scenarios = scenario_scores(fitted[name], chosen["threshold"], features, SCENARIO_SEEDS["selection"])
        selections[name] = chosen | {"scenarios": scenarios}
    name = max(selections, key=lambda n: _rank(selections[n]))
    threshold, model = selections[name]["threshold"], fitted[name]

    # From here on nothing is chosen any more, so the hold-out set may be read.
    onnx = export.to_onnx(model, len(features))
    difference = max(
        export.parity(model, onnx, test[features]),
        export.parity(model, onnx, _through_the_app(test)[features]),
    )
    if difference > export.PARITY_TOLERANCE:
        raise RuntimeError(f"ONNX and Python differ by {difference}")
    explained, values = explain.shap_values(model, fit_x, SEED)
    holdout = evaluate.metrics(labels(test), model.predict_proba(test[features]), threshold)
    recall = holdout["per_class"]["high"]["recall"]
    return Trained(
        features=features,
        name=name,
        model=model,
        threshold=threshold,
        clip={f: [float(fit_x[f].min()), float(fit_x[f].max())] for f in features},
        onnx=onnx,
        parity=difference,
        reasons=explain.outside_normal(explain.reasons(explained, values, SEED), synthetic.normal_ranges()),
        report={
            "chosen": name,
            "high_risk_threshold": threshold,
            "cross_validation": selections,
            "holdout": holdout,
            "recall_target": evaluate.RECALL_TARGET,
            "recall_target_reached_on_holdout": recall >= evaluate.RECALL_TARGET,
            "recall_shortfall_on_holdout": round(max(0.0, evaluate.RECALL_TARGET - recall), 4),
            "scenario_target": SCENARIO_TARGET,
            "scenarios_right_on_fresh_made_up_rows": scenario_scores(
                model, threshold, features, SCENARIO_SEEDS["report"]
            ),
            "onnx_largest_difference": difference,
        },
    )


def _through_the_app(df: pd.DataFrame) -> pd.DataFrame:
    """The rows as the app stores and converts them back: °C with one decimal, glucose in mg/dL."""
    celsius = ((df["BodyTemp"] - 32) * 5 / 9).round(1)
    return df.assign(
        BodyTemp=celsius * 9 / 5 + 32,
        FastingGlucose=(df["FastingGlucose"] * 18).round() / 18,
    )


def visit_checks(features: list[str], clip: dict[str, list[float]], threshold: float, predict) -> list[dict]:
    """What a model says about ``VISITS``.

    A check the metrics cannot give: they only describe rows like the dataset's.
    """
    visits = [
        (v, level) for v, level in VISITS if "FastingGlucose" in features or v["FastingGlucose"] == 4.6
    ]  # without the sugar those visits are all the same
    p = predict(_clipped(pd.DataFrame([v for v, _ in visits])[features], clip))
    found = evaluate.classes_from_probabilities(p, threshold)
    return [
        {
            "visit": {f: v[f] for f in features},
            "expected": "mid or high" if level == "mid" else level,
            "class": dataset.CLASSES[c],
            "right": bool(c == 0 if level == "low" else c >= dataset.CLASSES.index(level)),
            "p_high": round(float(q[2]), 3),
        }
        for (v, level), c, q in zip(visits, found, p, strict=True)
    ]


def _clipped(frame: pd.DataFrame, clip: dict[str, list[float]]) -> pd.DataFrame:
    return pd.DataFrame({f: frame[f].astype(float).clip(*clip[f]) for f in frame.columns})


def vectors(trained: dict[str, Trained]) -> list[dict]:
    """Made-up inputs with the answers of the exported files, for the Dart parity test.

    They cover the usual range, both sides of the explanation ranges and values
    outside the training data. No row of the dataset is copied.
    """
    rng = np.random.default_rng(SEED)
    result = []
    for set_id, t in trained.items():
        middle = {f: round((low + high) / 2, 1) for f, (low, high) in t.clip.items()}
        rows = [
            middle,
            {f: low - 5 for f, (low, _) in t.clip.items()},
            {f: high + 5 for f, (_, high) in t.clip.items()},
        ]
        rows += [{f: v[f] for f in t.features} for v, _ in VISITS]
        rows += [{f: round(float(rng.uniform(*t.clip[f])), 1) for f in t.features} for _ in range(30)]
        for reason in {(r["feature"], r["max"]) for level in t.reasons.values() for r in level if r["max"] is not None}:
            rows += [middle | {reason[0]: reason[1] + step} for step in (0, 0.1)]
        frame = pd.DataFrame(rows)[t.features]
        clipped = _clipped(frame, t.clip)
        p = export.onnx_probabilities(t.onnx, clipped.to_numpy())
        for raw, used, q, c in zip(
            frame.to_dict("records"),
            clipped.to_dict("records"),
            p,
            evaluate.classes_from_probabilities(p, t.threshold),
            strict=True,
        ):
            level = dataset.CLASSES[c]
            result.append(
                {
                    "input_set": set_id,
                    "features": raw,
                    "probabilities": [round(float(v), 6) for v in q],
                    "level": level,
                    "explanation": explain.matching(t.reasons[level], level, used)[0],
                }
            )
    return sorted(result, key=lambda v: json.dumps(v, sort_keys=True))


def run(csv: Path | None = None, models: dict[str, Pipeline] | None = None) -> tuple[dict[str, Trained], dict]:
    csv = Path(csv) if csv else dataset.csv_path()
    df, cleaning = dataset.clean(dataset.load(csv))
    train, test = split(df)
    extra = synthetic.training_rows(HEALTHY_ROWS, SCENARIO_SEEDS["training"])
    trained = {
        set_id: train_input_set(train, test, features, models or candidates(), extra)
        for set_id, features in dataset.INPUT_SETS.items()
    }
    report = {
        "model_version": MODEL_VERSION,
        "dataset": {"doi": dataset.DOI, "sha256": dataset.file_sha256(csv), **cleaning},
        "class_balance": dataset.class_balance(df)["rows"].to_dict(),
        "split": {"seed": SEED, "training_rows": len(train), "holdout_rows": len(test), "folds": FOLDS},
        "made_up_training_rows": {
            "note": "Added to training only; never part of a validation fold or the hold-out set (amendment A4).",
            "per_scenario": {n: round(HEALTHY_ROWS * s.share) for n, s in synthetic.SCENARIOS.items() if s.share},
            "values_pending_clinical_review": synthetic.PROPOSED,
        },
        "input_sets": {
            set_id: t.report
            | {"check_on_made_up_visits": visit_checks(t.features, t.clip, t.threshold, t.model.predict_proba)}
            for set_id, t in trained.items()
        },
    }
    return trained, report


def write(trained: dict[str, Trained], report: dict, assets: Path, vectors_path: Path, metrics_path: Path) -> None:
    for folder in (assets, vectors_path.parent, metrics_path.parent):
        folder.mkdir(parents=True, exist_ok=True)
    manifest = {
        "version": MODEL_VERSION,
        "dataset": {"doi": dataset.DOI, "sha256": report["dataset"]["sha256"]},
        "classes": dataset.CLASSES,
        "glucose_window_days": 0,
        "input_sets": {},
    }
    for set_id, t in trained.items():
        name = f"{set_id}.onnx"
        (assets / name).write_bytes(t.onnx)
        manifest["input_sets"][set_id] = {
            "file": name,
            "sha256": hashlib.sha256(t.onnx).hexdigest(),
            "algorithm": t.name,
            "features": t.features,
            "clip": t.clip,
            "high_risk_threshold": t.threshold,
        }
    used = {r["key"] for t in trained.values() for level in t.reasons.values() for r in level}
    phrases = {k: v for k, v in explain.all_phrases().items() if k in used or k.endswith(".general")}
    lookup = {
        "model_version": MODEL_VERSION,
        "input_sets": {set_id: t.reasons for set_id, t in trained.items()},
        "phrases": phrases,
    }
    for path, content in (
        (assets / "risk-model.json", manifest),
        (assets / "risk-explanations.json", lookup),
        (vectors_path, {"model_version": MODEL_VERSION, "vectors": vectors(trained)}),
        (metrics_path, report),
    ):
        path.write_text(json.dumps(content, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true", help="train and report without writing files")
    args = parser.parse_args(argv)
    trained, report = run()
    if not args.check:
        write(trained, report, APP_ASSETS, TEST_VECTORS, METRICS)
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
