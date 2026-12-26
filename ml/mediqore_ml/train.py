"""M4 FE-1, FE-2: train, choose, explain and export the maternal risk models (BO-2).

    python -m mediqore_ml.train            # writes the app's files, the test vectors and the metrics
    python -m mediqore_ml.train --check    # trains and reports, writes nothing

The protocol: clean and deduplicate, keep related rows together, set aside a
stratified 20% hold-out set, compare Logistic Regression, Random Forest and
Gradient Boosting in five stratified folds of the rest with SMOTE and scaling
fitted inside each training fold, choose the model and its high-risk threshold
on the validation folds alone, and score the hold-out set once.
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

from . import dataset, evaluate, explain, export

SEED = 42
FOLDS = 5
MODEL_VERSION = "1.0"
REPO = dataset.ML_ROOT.parent
APP_ASSETS = REPO / "mobile" / "assets" / "risk"
TEST_VECTORS = REPO / "mobile" / "test" / "risk" / "model-vectors.json"
METRICS = dataset.ML_ROOT / "reports" / "metrics.json"

# Made-up visits that differ in blood pressure only.
EVERYDAY_VISITS = [
    {"SystolicBP": s, "DiastolicBP": d, "BodyTemp": 98.6, "HeartRate": 80, "Age": 25, "FastingGlucose": 4.8}
    for s, d in [(100, 65), (110, 70), (115, 75), (120, 80), (130, 85), (140, 90), (150, 96), (165, 105)]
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


def out_of_fold(model: Pipeline, x: pd.DataFrame, y: np.ndarray, folds) -> np.ndarray:
    """Each training row's probabilities from the model that did not see it."""
    result = np.zeros((len(x), len(dataset.CLASSES)))
    for fit, check in folds:
        result[check] = clone(model).fit(x.iloc[fit], y[fit]).predict_proba(x.iloc[check])
    return result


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


def train_input_set(train: pd.DataFrame, test: pd.DataFrame, features: list[str], models: dict[str, Pipeline]):
    x, y, folds = train[features], labels(train), folds_of(train)
    selections = {name: evaluate.choose_threshold(y, out_of_fold(m, x, y, folds)) for name, m in models.items()}
    name = max(selections, key=lambda n: evaluate.rank(selections[n]))
    threshold = selections[name]["threshold"]
    model = clone(models[name]).fit(x, y)

    # From here on nothing is chosen any more, so the hold-out set may be read.
    onnx = export.to_onnx(model, len(features))
    difference = max(
        export.parity(model, onnx, test[features]),
        export.parity(model, onnx, _through_the_app(test)[features]),
    )
    if difference > export.PARITY_TOLERANCE:
        raise RuntimeError(f"ONNX and Python differ by {difference}")
    explained, values = explain.shap_values(model, x, SEED)
    holdout = evaluate.metrics(labels(test), model.predict_proba(test[features]), threshold)
    recall = holdout["per_class"]["high"]["recall"]
    return Trained(
        features=features,
        name=name,
        model=model,
        threshold=threshold,
        clip={f: [float(x[f].min()), float(x[f].max())] for f in features},
        onnx=onnx,
        parity=difference,
        reasons=explain.reasons(explained, values, SEED),
        report={
            "chosen": name,
            "high_risk_threshold": threshold,
            "cross_validation": selections,
            "holdout": holdout,
            "recall_target": evaluate.RECALL_TARGET,
            "recall_target_reached_on_holdout": recall >= evaluate.RECALL_TARGET,
            "recall_shortfall_on_holdout": round(max(0.0, evaluate.RECALL_TARGET - recall), 4),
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


def clinical_probe(trained: Trained) -> list[dict]:
    """What the model says about made-up visits at everyday readings.

    A check the metrics cannot give: they only describe rows like the dataset's.
    """
    frame = _clipped(pd.DataFrame(EVERYDAY_VISITS)[trained.features], trained.clip)
    p = trained.model.predict_proba(frame)
    predicted = evaluate.classes_from_probabilities(p, trained.threshold)
    return [
        {
            "blood_pressure": f"{v['SystolicBP']}/{v['DiastolicBP']}",
            "class": dataset.CLASSES[c],
            "p_high": round(float(q[2]), 3),
        }
        for v, c, q in zip(EVERYDAY_VISITS, predicted, p, strict=True)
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
        rows += [{f: v[f] for f in t.features} for v in EVERYDAY_VISITS]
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
    trained = {
        set_id: train_input_set(train, test, features, models or candidates())
        for set_id, features in dataset.INPUT_SETS.items()
    }
    report = {
        "model_version": MODEL_VERSION,
        "dataset": {"doi": dataset.DOI, "sha256": dataset.file_sha256(csv), **cleaning},
        "class_balance": dataset.class_balance(df)["rows"].to_dict(),
        "split": {"seed": SEED, "training_rows": len(train), "holdout_rows": len(test), "folds": FOLDS},
        "input_sets": {
            set_id: t.report | {"check_on_everyday_readings": clinical_probe(t)} for set_id, t in trained.items()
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
