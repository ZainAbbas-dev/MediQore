"""The made-up training rows follow the Clinical Rules Table (amendment A4)."""

import numpy as np

from mediqore_ml import dataset, synthetic


def test_the_limits_come_from_the_clinical_rules_table():
    at = synthetic.limits()
    assert (at.systolic, at.diastolic, at.pulse) == ((90, 139), (60, 89), (60, 100))
    assert (at.raised, at.severe, at.age) == ((140, 90), (160, 110), (18, 34))
    assert at.fever_f == 100.4


def test_healthy_rows_are_inside_every_normal_range():
    at, rows = synthetic.limits(), synthetic.check_rows(5)["healthy"]
    for column, (low, high) in {
        "SystolicBP": at.systolic, "DiastolicBP": at.diastolic, "HeartRate": at.pulse, "Age": at.age,
        "FastingGlucose": synthetic.PROPOSED["fasting_glucose_normal_mmol_l"],
    }.items():  # fmt: skip
        assert rows[column].between(low, high).all(), column
    assert rows["BodyTemp"].between(at.temperature_f[0] - 0.05, at.temperature_f[1] + 0.05).all()
    assert (rows["SystolicBP"] < 120).mean() > 0.5, "the readings the dataset lacks"


def test_danger_rows_are_where_their_rule_starts():
    at, rows = synthetic.limits(), synthetic.check_rows(5)
    assert (rows["low_bp"]["SystolicBP"] < at.systolic[0]).all()
    raised = rows["raised_bp"]
    assert (raised["SystolicBP"].between(at.raised[0], at.severe[0] - 1)).all()
    assert (raised["DiastolicBP"].between(at.raised[1], at.severe[1] - 1)).all()
    edge = rows["just_raised_bp"]
    assert (edge["SystolicBP"].min(), edge["DiastolicBP"].min()) == at.raised
    assert (rows["healthy_under_18"]["Age"] < at.age[0]).all()
    assert (rows["healthy_35_or_older"]["Age"] > at.age[1]).all()
    assert (rows["severe_bp"]["SystolicBP"] >= at.severe[0]).all()
    assert (rows["fever"]["BodyTemp"] >= at.fever_f).all()
    assert (rows["fast_pulse"]["HeartRate"] > at.pulse[1]).all()
    for name, made in rows.items():
        assert not dataset.implausible(made).any().any(), name
        assert not made.isna().any().any(), name


def test_training_rows_are_repeatable_and_differ_from_the_check_rows():
    first, again = synthetic.training_rows(80, 1), synthetic.training_rows(80, 1)
    assert first.equals(again)
    assert first[dataset.TARGET].value_counts().to_dict() == {"low": 100, "mid": 80, "high": 20}
    assert not first["SystolicBP"].head(80).equals(synthetic.check_rows(2)["healthy"]["SystolicBP"].head(80))


def test_a_danger_scenario_may_be_overcalled_but_never_undercalled():
    predicted = np.array([0, 1, 2, 2])
    assert synthetic.right_share("healthy", predicted) == 0.25
    assert synthetic.right_share("fever", predicted) == 0.75
    assert synthetic.right_share("low_bp", predicted) == 0.5
