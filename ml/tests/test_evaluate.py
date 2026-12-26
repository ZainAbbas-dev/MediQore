"""The class decision, the metrics and the choice of model and threshold (BO-2)."""

import numpy as np

from mediqore_ml import evaluate


def test_high_from_the_threshold_on_then_the_likelier_of_the_others():
    p = np.array([[0.5, 0.1, 0.4], [0.5, 0.11, 0.39], [0.2, 0.45, 0.35], [0.31, 0.31, 0.38]])
    assert evaluate.classes_from_probabilities(p, 0.4).tolist() == [2, 0, 1, 1]


def test_the_threshold_reaches_the_recall_target_before_it_looks_at_f1():
    y = np.array([0] * 10 + [2] * 10)
    high = np.r_[np.full(8, 0.05), 0.25, 0.25, np.full(8, 0.9), 0.3, 0.2]  # nine of ten need a threshold of 0.3
    chosen = evaluate.choose_threshold(y, np.c_[1 - high, np.zeros(20), high])
    assert chosen["high_recall"] >= evaluate.RECALL_TARGET
    assert 0.25 < chosen["threshold"] <= 0.3


def test_candidates_that_reach_the_target_come_first():
    reaches = {"high_recall": 0.91, "macro_f1": 0.6}
    misses = {"high_recall": 0.89, "macro_f1": 0.95}
    assert evaluate.rank(reaches) > evaluate.rank(misses)
    assert evaluate.rank({"high_recall": 0.9, "macro_f1": 0.7}) > evaluate.rank(reaches)


def test_metrics_report_every_class():
    p = np.eye(3)[[0, 1, 2, 1]]
    result = evaluate.metrics(np.array([0, 1, 2, 2]), p, 0.5)
    assert result["per_class"]["high"]["recall"] == 0.5
    assert result["confusion_matrix"]["counts"] == [[1, 0, 0], [0, 1, 0], [0, 1, 1]]
