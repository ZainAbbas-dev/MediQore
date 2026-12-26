"""Class decisions, metrics and threshold selection (M4 FE-1, BO-2)."""

from __future__ import annotations

import numpy as np
from sklearn.metrics import confusion_matrix, f1_score, precision_recall_fscore_support, recall_score, roc_auc_score

from .dataset import CLASSES

LOW, MID, HIGH = range(3)
RECALL_TARGET = 0.90  # BO-2
THRESHOLDS = np.round(np.arange(0.05, 0.96, 0.01), 2)


def classes_from_probabilities(probabilities: np.ndarray, high_threshold: float) -> np.ndarray:
    """High from the threshold on, otherwise the likelier of low and mid, mid on a tie.

    The app decides the same way (RiskModel.levelOf in mobile/lib/risk/risk_model.dart).
    """
    p = np.asarray(probabilities)
    return np.where(p[:, HIGH] >= high_threshold, HIGH, np.where(p[:, MID] >= p[:, LOW], MID, LOW))


def choose_threshold(y: np.ndarray, probabilities: np.ndarray) -> dict[str, float]:
    """The threshold with the best macro-F1 among those that reach the recall target.

    When none does, the one with the best recall. ``y`` and ``probabilities``
    are always out-of-fold validation results, never the hold-out set.
    """
    scored = []
    for threshold in THRESHOLDS:
        predicted = classes_from_probabilities(probabilities, threshold)
        recall = recall_score(y, predicted, labels=[HIGH], average="macro", zero_division=0)
        f1 = f1_score(y, predicted, average="macro", zero_division=0)
        scored.append({"threshold": float(threshold), "high_recall": float(recall), "macro_f1": float(f1)})
    reaching = [s for s in scored if s["high_recall"] >= RECALL_TARGET]
    if reaching:
        return max(reaching, key=lambda s: (s["macro_f1"], s["threshold"]))
    return max(scored, key=lambda s: (s["high_recall"], s["macro_f1"]))


def rank(selection: dict[str, float]) -> tuple:
    """Sorts candidates: those that reach the recall target first, then by macro-F1."""
    reaches = selection["high_recall"] >= RECALL_TARGET
    return (reaches, selection["macro_f1"] if reaches else selection["high_recall"], selection["macro_f1"])


def metrics(y: np.ndarray, probabilities: np.ndarray, high_threshold: float) -> dict:
    predicted = classes_from_probabilities(probabilities, high_threshold)
    precision, recall, f1, support = precision_recall_fscore_support(y, predicted, labels=[0, 1, 2], zero_division=0)
    return {
        "rows": int(len(y)),
        "roc_auc_ovr_macro": round(float(roc_auc_score(y, probabilities, multi_class="ovr", average="macro")), 4),
        "macro_f1": round(float(f1.mean()), 4),
        "accuracy": round(float((predicted == y).mean()), 4),
        "per_class": {
            name: {
                "precision": round(float(precision[i]), 4),
                "recall": round(float(recall[i]), 4),
                "f1": round(float(f1[i]), 4),
                "rows": int(support[i]),
            }
            for i, name in enumerate(CLASSES)
        },
        "confusion_matrix": {
            "rows_are_true_columns_are_predicted": CLASSES,
            "counts": confusion_matrix(y, predicted, labels=[0, 1, 2]).tolist(),
        },
    }
