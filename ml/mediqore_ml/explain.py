"""The offline explanation lookup from SHAP (M4 FE-2).

SHAP runs here, during training, never on the phone. For each risk class it
finds the ranges of each input that push the model towards that class; every
range gets a phrase in Urdu and English. The app picks the ranges a visit falls
in. The phrases say what the model links with a risk level, not a diagnosis.
"""

from __future__ import annotations

import numpy as np
import pandas as pd
import shap
from sklearn.tree import DecisionTreeRegressor

from .dataset import CLASSES

BACKGROUND_ROWS = 60
EXPLAINED_ROWS = 400
MIN_EFFECT = 0.02  # a range that moves the probability by less than 2 points explains nothing
MIN_SPLIT_GAIN = 2e-4  # a split that hardly changes the effect only cuts one range in two

_READING = {
    "SystolicBP": ("Blood pressure {bp}", "بلڈ پریشر {bp}", "upper", "اوپر والی"),
    "DiastolicBP": ("Blood pressure {bp}", "بلڈ پریشر {bp}", "lower", "نیچے والی"),
    "BodyTemp": ("Temperature {temperature}", "درجہ حرارت {temperature}", None, None),
    "HeartRate": ("Pulse {pulse}", "نبض {pulse}", None, None),
    "Age": ("Age {age}", "عمر {age}", None, None),
    "FastingGlucose": ("Fasting blood sugar {glucose}", "خالی پیٹ شوگر {glucose}", None, None),
}
_RISK = {"low": ("low risk", "کم خطرے"), "mid": ("medium risk", "درمیانے خطرے"), "high": ("high risk", "زیادہ خطرے")}
_SIDE = {"above": ("a high", "زیادہ"), "below": ("a low", "کم"), "between": ("this", "اس")}
_NAMES = {
    "SystolicBP": "systolic_bp",
    "DiastolicBP": "diastolic_bp",
    "BodyTemp": "temperature",
    "HeartRate": "pulse",
    "Age": "age",
    "FastingGlucose": "fasting_glucose",
}


def phrase(level: str, feature: str, side: str) -> dict[str, str]:
    reading_en, reading_ur, part_en, part_ur = _READING[feature]
    risk_en, risk_ur = _RISK[level]
    side_en, side_ur = _SIDE[side]
    value_en = f"{part_en} value" if part_en else "value"
    value_ur = f"{part_ur} ریڈنگ" if part_ur else ("عمر" if feature == "Age" else "ریڈنگ")
    if feature == "Age":
        value_en = "age"
        side_en = {"above": "an older", "below": "a younger", "between": "this"}[side]
    return {
        "en": f"{reading_en}: the model links {side_en} {value_en} with {risk_en}.",
        "ur": f"{reading_ur}: ماڈل {side_ur} {value_ur} کو {risk_ur} سے جوڑتا ہے۔",
    }


def _general(level: str) -> dict[str, str]:
    risk_en, risk_ur = _RISK[level]
    return {
        "en": f"Taken together, the readings of this visit point to {risk_en}.",
        "ur": f"اس وزٹ کی تمام ریڈنگز مل کر {risk_ur} کی طرف اشارہ کرتی ہیں۔",
    }


def shap_values(model, frame: pd.DataFrame, seed: int) -> tuple[pd.DataFrame, np.ndarray]:
    """The explained rows and their SHAP values: rows x features x classes."""
    background = frame.sample(min(BACKGROUND_ROWS, len(frame)), random_state=seed)
    explained = frame.sample(min(EXPLAINED_ROWS, len(frame)), random_state=seed + 1)
    columns = list(frame.columns)

    def predict(values: np.ndarray) -> np.ndarray:
        return model.predict_proba(pd.DataFrame(values, columns=columns))

    explainer = shap.explainers.Permutation(predict, background.to_numpy(float), seed=seed)
    return explained, explainer(explained.to_numpy(float), max_evals=2 * len(columns) + 1).values


def reasons(explained: pd.DataFrame, values: np.ndarray, seed: int) -> dict[str, list[dict]]:
    """Per class, the input ranges that raise its probability, the strongest first.

    A range holds for min < value <= max; null means no limit on that side.
    """
    found: dict[str, list[dict]] = {}
    for index, level in enumerate(CLASSES):
        ranges = []
        for column, feature in enumerate(explained.columns):
            x = explained[[feature]].to_numpy(float)
            effect = values[:, column, index]
            tree = DecisionTreeRegressor(
                max_leaf_nodes=4,
                min_samples_leaf=max(5, len(x) // 40),
                min_impurity_decrease=MIN_SPLIT_GAIN,
                random_state=seed,
            )
            tree.fit(x, effect)
            edges = sorted(t for t, f in zip(tree.tree_.threshold, tree.tree_.feature, strict=True) if f >= 0)
            for low, high in zip([None, *edges], [*edges, None], strict=True):
                inside = (x[:, 0] > (low if low is not None else -np.inf)) & (
                    x[:, 0] <= (high if high is not None else np.inf)
                )
                strength = float(effect[inside].mean())
                if strength < MIN_EFFECT:
                    continue
                side = "above" if high is None else "below" if low is None else "between"
                if low is None and high is None:
                    continue
                ranges.append(
                    {
                        "key": f"{level}.{_NAMES[feature]}_{side}",
                        "feature": feature,
                        "min": None if low is None else round(float(low), 4),
                        "max": None if high is None else round(float(high), 4),
                        "effect": round(strength, 4),
                    }
                )
        found[level] = sorted(ranges, key=lambda r: -r["effect"])
    return found


NORMAL_MARGIN = 0.05  # half of the smallest step a reading is recorded in
NEAR_NORMAL = {"BodyTemp": 0.5}  # a split this close above the normal range starts at the range's end


def outside_normal(found: dict[str, list[dict]], normal: dict[str, tuple[float, float]]) -> dict[str, list[dict]]:
    """Medium- and high-risk reasons only for readings outside the normal range.

    Otherwise a fever visit could be explained by its normal blood pressure. A
    visit with no reason left gets the general phrase.
    """
    result = {"low": found["low"]}
    for level in ("mid", "high"):
        kept = []
        for r in found[level]:
            low, high = normal[r["feature"]]
            start = -np.inf if r["min"] is None else r["min"]
            end = np.inf if r["max"] is None else r["max"]
            name = _NAMES[r["feature"]]
            if start < low - NORMAL_MARGIN:
                stop = round(min(end, low - NORMAL_MARGIN), 4)
                kept.append(r | {"key": f"{level}.{name}_below", "max": stop})
            if end > high + NORMAL_MARGIN:
                begin = max(start, high + NORMAL_MARGIN)
                if begin - high <= NEAR_NORMAL.get(r["feature"], 0):
                    begin = high + NORMAL_MARGIN
                kept.append(r | {"key": f"{level}.{name}_above", "min": round(begin, 4)})
        result[level] = kept
    return result


def matching(lookup: list[dict], level: str, features: dict[str, float]) -> list[str]:
    """The phrase keys for one visit, like RiskExplanations.matching in the app."""
    keys = [
        r["key"]
        for r in lookup
        if (r["min"] is None or features[r["feature"]] > r["min"])
        and (r["max"] is None or features[r["feature"]] <= r["max"])
    ]
    return keys or [f"{level}.general"]


def all_phrases() -> dict[str, dict[str, str]]:
    phrases = {f"{level}.general": _general(level) for level in CLASSES}
    for level in CLASSES:
        for feature, name in _NAMES.items():
            for side in _SIDE:
                phrases[f"{level}.{name}_{side}"] = phrase(level, feature, side)
    return phrases
