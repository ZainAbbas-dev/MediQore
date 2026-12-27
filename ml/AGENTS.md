# ml/: model training

Python pipeline for the Module 4 risk models (training, SHAP explanation lookup, ONNX export). Module 6 trends run on the phone in Dart (M6 FE-3), so there is no server analytics worker. Follow the [repository-wide guidance](../AGENTS.md) as well.

## Stack (scope Tools table)

| Tool | Version | Purpose |
|---|---|---|
| Python | 3.11 | Training runtime |
| scikit-learn | 1.4 | Logistic Regression, Random Forest, Gradient Boosting |
| imbalanced-learn (SMOTE) | Latest | Class balancing |
| SHAP | Latest | Feature-threshold-to-risk-class mappings, exported as a JSON lookup for the app |
| skl2onnx | Latest | Export of the chosen models to ONNX for on-device inference |

Supporting tools, not in the scope Tools table (exact versions pinned in `requirements*.txt`):

| Tool | Version | Purpose |
|---|---|---|
| pandas + matplotlib | 2.2 / 3.9 | The exploratory notebook the roadmap asks for (P0-10). SHAP depends on pandas anyway. |
| Jupyter kernel (ipykernel) | 6.29 | Runs the notebooks, in VS Code's Jupyter extension or `jupyter` |
| pytest | 8.3 | Tests (roadmap) |
| nbclient + nbformat | 0.10 / 5.10 | The test that runs each notebook end to end |
| ruff | 0.6 | Lint and format (CI) |

The pins in `requirements.txt` belong together: scikit-learn 1.4 needs SciPy 1.13, and onnx 1.16 breaks on newer protobuf versions. Never edit `mobile/assets/risk/` by hand: `train.py` writes it.

Data sources:

- Mendeley "Maternal health risk data" (M. M. Hossain, V1, 2025, doi 10.17632/ckhgtgdg4f.1, CC BY 4.0: cite it), used for training (amendment A3, decision 0007).
  - `scripts/download_dataset.py` saves it to `ml/data/raw/`, which is git-ignored. Never commit the CSV: it has a name and a patient ID in every row. Never print or save those two columns.
  - The audit is in `notebooks/01_dataset_exploration.ipynb`.
- PDHS 2017–18, used for domain validation only (LI-2).

## Key rules

- Read the dataset only through `mediqore_ml.dataset.load()` and `clean()`: they check columns, labels and units and drop impossible and repeated rows.
- Rows with the same name or identical default readings form one group (`groups()`); a group never crosses the hold-out split or a fold.
- The stratified 20% hold-out set is scored once, after the model and its threshold are chosen on out-of-fold results of the training rows.
- SMOTE and scaling are fitted inside each training fold only. Trees get raw readings: a scaler in front of them breaks the ONNX parity at split points.
- Two input sets, trained and reported separately (M4 FE-1, BO-2): five features (SystolicBP, DiastolicBP, BodyTemp in °F, HeartRate, Age) and six with **fasting** glucose in mmol/L.
- Selection: at least 90% high-risk recall first, then macro-F1; report a shortfall.
- The class rule (`classes_from_probabilities`) and the clip ranges are also in the app (`mobile/lib/risk/risk_model.dart`). Change both together.
- Raise `MODEL_VERSION` in `train.py` with every retrained model that ships; the app stores it on each result. After training, run the mobile tests: they compare Dart with `mobile/test/risk/model-vectors.json`.
- Tests use the made-up rows of `tests/conftest.py`, never the real file, so CI needs no download.
- The dataset has no low-risk woman with a systolic BP below 120, so `synthetic.py` adds made-up rows (amendment A4, decision 0007). They are only fitted on: never put one in a validation fold or the hold-out set, and report the scenario checks apart from the scores on real rows.
- Made-up ranges come from the Clinical Rules Table. A value it lacks goes into `synthetic.PROPOSED`, pending clinical review. Train again when the table changes.

## Layout

- `mediqore_ml/`: the Python package.
  - `dataset.py`: loading, units, cleaning, groups, class balance.
  - `synthetic.py`: the made-up training rows and the scenario checks (A4).
  - `evaluate.py`: class rule, metrics, threshold and candidate selection.
  - `explain.py`: SHAP ranges per class and their Urdu and English phrases (M4 FE-2).
  - `export.py`: ONNX with a plain `probabilities` output, and the parity check.
  - `train.py`: the whole protocol. Writes `mobile/assets/risk/` (two `.onnx` files, `risk-model.json`, `risk-explanations.json`), `mobile/test/risk/model-vectors.json` and `reports/metrics.json`.
- `scripts/download_dataset.py`: downloads the dataset, or takes a copy with `--from-file`, and compares its SHA-256 with the published one.
- `notebooks/01_dataset_exploration.ipynb`: the P0-10 audit, committed with its outputs (summaries only).
- `tests/`: pytest; `test_notebook.py` runs the notebook on made-up rows. Add a test like it for each new notebook.
- `pyproject.toml`: package, pytest and ruff settings. `requirements-dev.txt` installs the package in editable mode (`-e .`).

## Commands

Run from `ml/` with Python 3.11 (Windows PowerShell):

```powershell
py -3.11 -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements-dev.txt    # runtime + dev tools + the mediqore_ml package
python scripts/download_dataset.py     # or: python scripts/download_dataset.py --from-file <downloaded.csv>
python -m mediqore_ml.train            # about 3 minutes; --check writes nothing
ruff check .                           # lint (CI)
ruff format .                          # format
pytest                                 # tests (CI); uses the fixture, no download needed
```

Open the notebooks in VS Code (Python and Jupyter extensions) and choose the `.venv` kernel.
