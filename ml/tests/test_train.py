"""The training protocol end to end on made-up data (M4 FE-1, FE-2, BO-2)."""

import hashlib
import json

import numpy as np
import pandas as pd
import pytest
from imblearn.over_sampling import SMOTE

from mediqore_ml import dataset, evaluate, explain, export, synthetic, train


@pytest.fixture(scope="module")
def result(csv):
    """One quick candidate of each algorithm."""
    models = {}
    for name, model in train.candidates().items():
        models.setdefault(name.split()[0], model)
    for name in ("random_forest", "gradient_boosting"):
        models[name].set_params(model__n_estimators=15)
    return train.run(csv, models)


@pytest.fixture(scope="module")
def rows(csv):
    df, _ = dataset.clean(dataset.load(csv))
    return train.split(df)


def test_the_three_algorithms_are_compared():
    names = {name.split()[0] for name in train.candidates()}
    assert names == {"logistic_regression", "random_forest", "gradient_boosting"}


def test_no_group_crosses_the_holdout_or_a_fold(csv, rows):
    df, _ = dataset.clean(dataset.load(csv))
    training, holdout = rows
    group = dict(zip(df["PatientID"], dataset.groups(df), strict=True))
    of = lambda part: {group[i] for i in part["PatientID"]}  # noqa: E731
    assert not of(training) & of(holdout)
    assert 0.15 < len(holdout) / len(df) < 0.25
    for fit, check in train.folds_of(training):
        assert not of(training.iloc[fit]) & of(training.iloc[check])


def test_smote_sees_training_folds_only(rows, monkeypatch):
    seen = []
    original = SMOTE.fit_resample
    monkeypatch.setattr(SMOTE, "fit_resample", lambda self, x, y: seen.append(len(x)) or original(self, x, y))
    training, _ = rows
    features = dataset.INPUT_SETS["five_feature"]
    folds = train.folds_of(training)
    model = train.candidates()["logistic_regression C=1"]
    extra = synthetic.training_rows(40, 1)
    result = train.out_of_fold(model, training[features], train.labels(training), folds, extra)
    assert seen == [len(fit) + len(extra) for fit, _ in folds]
    assert len(result) == len(training), "made-up rows are never scored"


def test_both_input_sets_are_reported_and_reach_the_target_on_easy_data(result):
    trained, report = result
    assert list(trained) == ["five_feature", "six_feature"]
    for part in report["input_sets"].values():
        assert part["holdout"]["per_class"]["high"]["recall"] >= evaluate.RECALL_TARGET
        assert set(part["holdout"]) >= {"roc_auc_ovr_macro", "macro_f1", "per_class", "confusion_matrix"}
        assert part["holdout"]["rows"] == report["split"]["holdout_rows"], "real rows only"
        assert len(part["cross_validation"]) == 3


def test_a_missed_target_is_reported(csv, monkeypatch):
    monkeypatch.setattr(evaluate, "RECALL_TARGET", 1.01)
    monkeypatch.setattr(explain, "EXPLAINED_ROWS", 40)
    _, report = train.run(csv, {"lr": train.candidates()["logistic_regression C=1"]})
    part = report["input_sets"]["five_feature"]
    assert part["recall_target_reached_on_holdout"] is False
    assert part["recall_shortfall_on_holdout"] > 0


def test_onnx_agrees_with_python_on_every_test_row(rows):
    training, holdout = rows
    for features in dataset.INPUT_SETS.values():
        for name, model in train.candidates().items():
            if name.startswith(("random", "gradient")):
                model.set_params(model__n_estimators=15)
            model.fit(training[features], train.labels(training))
            onnx = export.to_onnx(model, len(features))
            for part in (holdout, train._through_the_app(holdout)):
                assert export.parity(model, onnx, part[features]) <= export.PARITY_TOLERANCE, name
            assert export.onnx_probabilities(onnx, holdout[features].to_numpy()).shape == (len(holdout), 3)


def test_the_app_conversion_gives_back_the_training_units(rows):
    _, holdout = rows
    converted = train._through_the_app(holdout)
    assert np.abs(converted["BodyTemp"] - holdout["BodyTemp"]).max() <= 0.1
    assert np.abs(converted["FastingGlucose"] - holdout["FastingGlucose"]).max() <= 0.03


def test_the_written_files_belong_together(result, tmp_path):
    trained, report = result
    assets, vectors, metrics = tmp_path / "risk", tmp_path / "t" / "v.json", tmp_path / "r" / "m.json"
    train.write(trained, report, assets, vectors, metrics)
    manifest = json.loads((assets / "risk-model.json").read_text("utf-8"))
    lookup = json.loads((assets / "risk-explanations.json").read_text("utf-8"))
    assert manifest["version"] == lookup["model_version"] == json.loads(vectors.read_text("utf-8"))["model_version"]
    for set_id, entry in manifest["input_sets"].items():
        assert entry["sha256"] == hashlib.sha256((assets / entry["file"]).read_bytes()).hexdigest()
        assert list(entry["clip"]) == entry["features"] == dataset.INPUT_SETS[set_id]
    for levels in lookup["input_sets"].values():
        for level, found in levels.items():
            assert f"{level}.general" in lookup["phrases"]
            for reason in found:
                assert set(lookup["phrases"][reason["key"]]) == {"en", "ur"}
    assert all(v["explanation"] in lookup["phrases"] for v in json.loads(vectors.read_text("utf-8"))["vectors"])
    everything = "".join(p.read_text("utf-8") for p in (vectors, metrics, assets / "risk-model.json"))
    assert "Test Person" not in everything


def test_an_explanation_range_is_open_below_and_closed_above():
    lookup = [{"key": "high.systolic_bp_above", "feature": "SystolicBP", "min": 150.0, "max": None}]
    assert explain.matching(lookup, "high", {"SystolicBP": 150.0}) == ["high.general"]
    assert explain.matching(lookup, "high", {"SystolicBP": 150.1}) == ["high.systolic_bp_above"]


def test_a_normal_reading_never_explains_a_raised_risk():
    def reason(low, high, feature="SystolicBP"):
        return {"key": "k", "feature": feature, "min": low, "max": high, "effect": 0.1}

    found = {
        "low": [reason(100, 130)],
        "mid": [reason(None, 118.5), reason(95, 130), reason(120, 150)],
        "high": [reason(100.6, None, "BodyTemp"), reason(103.0, None, "BodyTemp")],
    }
    kept = explain.outside_normal(found, synthetic.normal_ranges())
    assert kept["low"] == found["low"]
    assert [(r["key"], r["min"], r["max"]) for r in kept["mid"]] == [
        ("mid.systolic_bp_below", None, 89.95),
        ("mid.systolic_bp_above", 139.05, 150),
    ]
    assert [r["min"] for r in kept["high"]] == [100.27, 103.0]
    assert explain.matching(kept["mid"], "mid", {"SystolicBP": 110}) == ["mid.general"]


def test_shap_finds_the_input_that_raises_the_risk(rows):
    class ByPressure:
        def predict_proba(self, x: pd.DataFrame) -> np.ndarray:
            high = (x["SystolicBP"] > 150).astype(float).to_numpy()
            return np.c_[1 - high, np.zeros(len(x)), high]

    training, _ = rows
    explained, values = explain.shap_values(ByPressure(), training[dataset.INPUT_SETS["five_feature"]], 1)
    found = explain.reasons(explained, values, 1)
    assert {r["feature"] for r in found["high"]} == {"SystolicBP"}
    assert found["high"][0]["max"] is None and 145 < found["high"][0]["min"] < 155


def test_the_shipped_files_are_the_ones_in_the_saved_metrics():
    """The app's models reach BO-2, and nobody changed a file by hand."""
    report = json.loads(train.METRICS.read_text("utf-8"))
    manifest = json.loads((train.APP_ASSETS / "risk-model.json").read_text("utf-8"))
    assert manifest["version"] == report["model_version"] == train.MODEL_VERSION
    assert manifest["dataset"]["sha256"] == report["dataset"]["sha256"]
    vectors = json.loads(train.TEST_VECTORS.read_text("utf-8"))["vectors"]
    for set_id, entry in manifest["input_sets"].items():
        model = (train.APP_ASSETS / entry["file"]).read_bytes()
        assert hashlib.sha256(model).hexdigest() == entry["sha256"]
        assert report["input_sets"][set_id]["high_risk_threshold"] == entry["high_risk_threshold"]
        assert report["input_sets"][set_id]["holdout"]["per_class"]["high"]["recall"] >= evaluate.RECALL_TARGET
        own = [v for v in vectors if v["input_set"] == set_id]
        frame = train._clipped(pd.DataFrame([v["features"] for v in own])[entry["features"]], entry["clip"])
        answered = export.onnx_probabilities(model, frame.to_numpy())
        assert np.abs(answered - np.array([v["probabilities"] for v in own])).max() < 1e-5


def test_the_shipped_models_get_every_scenario_right():
    """Amendment A4: a healthy 110/70 is low, and a danger reading is never called low."""
    manifest = json.loads((train.APP_ASSETS / "risk-model.json").read_text("utf-8"))
    for set_id, entry in manifest["input_sets"].items():
        model = (train.APP_ASSETS / entry["file"]).read_bytes()

        def predict(x, model=model):
            return export.onnx_probabilities(model, x.to_numpy())

        rest = entry["features"], entry["clip"], entry["high_risk_threshold"]
        assert not [v for v in train.visit_checks(*rest, predict) if not v["right"]], set_id
        for name, rows in synthetic.check_rows(train.SCENARIO_SEEDS["report"]).items():
            if synthetic.SCENARIOS[name].needs not in (None, *entry["features"]):
                continue
            p = predict(train._clipped(rows[entry["features"]], entry["clip"]))
            found = evaluate.classes_from_probabilities(p, entry["high_risk_threshold"])
            assert synthetic.right_share(name, found) >= train.SCENARIO_TARGET, (set_id, name)
