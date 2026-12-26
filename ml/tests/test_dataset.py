"""Loading, cleaning and grouping the training data (M4 FE-1, P0-10)."""

import pandas as pd
import pytest

from mediqore_ml import dataset


def rewritten(raw, tmp_path, **columns):
    path = tmp_path / "changed.csv"
    raw.assign(**columns).to_csv(path, index=False)
    return path


def test_loads_short_names_and_labels(csv):
    df = dataset.load(csv)
    assert set(df[dataset.TARGET]) == {"low", "mid", "high"}
    assert set(dataset.MEASUREMENTS) <= set(df.columns)


def test_the_input_sets_leave_out_identifiers_bmi_and_hba1c():
    five, six = dataset.INPUT_SETS["five_feature"], dataset.INPUT_SETS["six_feature"]
    assert six == [*five, "FastingGlucose"]
    assert not {"PatientID", "Name", "BMI", "HbA1c"} & set(six)


def test_refuses_another_file(tmp_path):
    path = tmp_path / "other.csv"
    path.write_text("a,b\n1,2\n")
    with pytest.raises(ValueError, match="columns"):
        dataset.load(path)


@pytest.mark.parametrize(
    ("columns", "message"),
    [
        ({"Status": "very high"}, "unknown"),
        ({"Age": None}, "missing"),
        ({"Heart rate(bpm)": "fast"}, "non-numeric"),
        ({"Blood Glucose(Fasting hour-mg/dl)": 95.0}, "mmol/L"),
    ],
)
def test_refuses_bad_values(raw, tmp_path, columns, message):
    with pytest.raises(ValueError, match=message):
        dataset.load(rewritten(raw, tmp_path, **columns))


def test_a_missing_file_names_the_download_script(tmp_path):
    with pytest.raises(FileNotFoundError, match="download_dataset"):
        dataset.load(tmp_path / "none.csv")


def test_cleaning_drops_impossible_and_repeated_rows_and_counts_them(csv):
    df, report = dataset.clean(dataset.load(csv))
    assert report["raw_rows"] == 246
    assert report["dropped_implausible"] == 4
    assert report["dropped: age outside 10 to 60"] == 1
    assert report["dropped: temperature outside 90 to 110 °F"] == 1
    assert report["dropped: diastolic BP below 30"] == 1
    assert report["dropped: diastolic BP not below systolic BP"] == 1
    assert report["dropped_duplicates"] == 1
    assert report["clean_rows"] == len(df) == 241
    assert dataset.class_balance(df)["rows"].sum() == 241


def test_rows_of_one_person_or_with_the_same_readings_share_a_group():
    vitals = {"SystolicBP": 120, "DiastolicBP": 80, "BodyTemp": 98.6, "HeartRate": 80}
    df = pd.DataFrame(
        [
            {"Name": "A One", "Age": 20, **vitals},
            {"Name": "a  one", "Age": 25, **vitals},  # the same name
            {"Name": "B Two", "Age": 25, **vitals},  # the same readings as the row above
            {"Name": "C Three", "Age": 30, **vitals},
        ]
    )
    groups = dataset.groups(df).tolist()
    assert groups[0] == groups[1] == groups[2] != groups[3]
