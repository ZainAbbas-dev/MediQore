# 0007. Training on the Mendeley dataset

- **Status:** Part 1 **Accepted** (decided by the finalized SRS and the roadmap revision of 27 November 2026, amendment A3). Part 2 **Accepted** by the team on 27 December 2026 (option 3, amendment A4); the supervisor's confirmation and the Clinical Advisor's review of the row ranges are open.
- **Date:** 2026-12-26
- **Scope:** BO-2, M4 FE-1, FE-2, LI-2, LI-5

## Part 1: what is built

- The data is M. M. Hossain, "Maternal health risk data", Mendeley Data, V1, 2025, doi 10.17632/ckhgtgdg4f.1 (CC BY 4.0), checked against the SHA-256 Mendeley publishes.
- BMI, HbA1c, the name and the patient ID are not model inputs. The name only keeps rows of one person on one side of a split.
- The column headed "mg/dl" holds mmol/L (3.5 to 8.9), so the app divides mg/dL by 18 as planned.
- The glucose is **fasting** glucose. A random reading would be read wrongly, so the visit form asks "Was she fasting?" (optional). Without a yes, the five-feature model runs.
- Rows with impossible values are dropped, not corrected. Rows with identical readings and different labels are kept, always on the same side of a split.

Scores on the hold-out set are in `ml/reports/metrics.json`. Both input sets reach the 90% high-risk recall of BO-2.

## Part 2: normal low blood pressure is read as high risk

**The finding.** No low-risk row in the dataset has a systolic BP below 120 mmHg; 666 medium-risk and 797 high-risk rows do. The first models (version 1.0) learnt that. For a made-up visit of a 25-year-old with a pulse of 80 and 98.6 °F:

| Blood pressure | Five features | Six features (4.8 mmol/L) |
|---|---|---|
| 100/65 | high | high |
| 110/70 | high | high |
| 115/75 | mid | mid |
| 120/80 | low | low |
| 130/85 | low | low |
| 140/90 | low (the rules raise it to Yellow) | low (the rules raise it to Yellow) |
| 150/96 | mid | mid |
| 165/105 | high (the rules make it an Emergency) | high (the rules make it an Emergency) |

A blood pressure of 110/70 is common and healthy in pregnancy. In use, many healthy women would get a Red result and a referral, and LHWs would stop trusting the colour. The hold-out scores do not show this, because the hold-out set has the same gap.

The danger-sign rules are not affected: they never lower a result and they still catch every sign in the table.

**Options considered**

1. Leave the models as they are and report the limitation.
2. Limit what the model may do on its own when no rule fires and the readings are normal. This changes M4 FE-4.
3. Add training data that has low-risk women with normal low pressures, and train again.

**Decision: option 3**, in model version 1.2.

### What was added

`ml/mediqore_ml/synthetic.py` makes 2,000 rows, no real person among them:

| Scenario | Rows | Label | Readings |
|---|---|---|---|
| Healthy | 800 | low | every reading inside the `normal` ranges of the Clinical Rules Table, age 18 to 34 |
| Healthy, under 18 | 100 | low | as above, age 15 to 17: the table shows a flag and leaves the level alone |
| Healthy, 35 or older | 100 | low | as above, age 35 to 45: also only a flag |
| Low BP | 200 | high | systolic BP 70 to 89 (WHO PCPNC: below 90 is a sign of shock) |
| Raised BP | 200 | mid | from 140/90 to below 160/110 |
| Just raised BP | 200 | mid | 140 to 143 over 90 to 93; the dataset labels many rows at exactly 140/90 low |
| Fever | 200 | mid | from 38 °C |
| Fast pulse | 200 | mid | 111 to 150 beats/min |

The danger rows are needed: without the fever rows, trial models called 26% to 89% of the made-up fever visits low risk.

**Pending clinical review**, because the table has no such value: the labels above, fasting sugar 3.6 to 5.0 mmol/L as normal and from 7.0 as at least medium risk, the fast-pulse range, the ages 15 and 45 as limits, and 70 mmHg as the lowest systolic BP.

### How it is kept honest

- The made-up rows are only fitted on. Validation folds and the hold-out set hold real rows alone.
- Fresh made-up rows (other seeds) and 28 fixed visits check the scenarios. Those results are reported apart: they show that the model follows our ranges, not that the ranges are clinically right.
- No real row was changed or dropped. In the training rows 293 real ones have normal readings with a systolic BP below 120 and are labelled medium (203) or high (90); the model now goes against some of them.
- The hold-out set was also read for version 1.0 and in one early trial of this idea, which used other rows. Versions 1.1 and 1.2 were chosen on the validation folds, but their hold-out scores are not a first look.

### Result

Version 1.1 had the first set of made-up rows. Version 1.2 is what ships: it adds the age rows and the rows just above 140/90, and a reason for medium or high risk may no longer name a normal reading.

| Hold-out, real rows only | 1.0, five | 1.1, five | **1.2, five** | 1.0, six | 1.1, six | **1.2, six** |
|---|---|---|---|---|---|---|
| High-risk recall | 0.908 | 0.929 | **0.932** | 0.919 | 0.929 | **0.921** |
| High-risk precision | 0.832 | 0.803 | **0.801** | 0.897 | 0.874 | **0.884** |
| Macro-F1 | 0.897 | 0.885 | **0.884** | 0.927 | 0.920 | **0.921** |
| ROC-AUC | 0.983 | 0.979 | **0.979** | 0.990 | 0.988 | **0.987** |

Fresh healthy rows called low: about 3% (five) and 6% (six) with version 1.0's algorithm and threshold, 98.5% and 99.8% with version 1.2. Every danger scenario of version 1.2 reaches at least its level in all fresh rows. With 381 high-risk rows in the hold-out set, the recall is uncertain by about 0.03 either way, so the differences between versions are not proof that one is better.

### What is still open

- A pulse of 55 at otherwise normal readings is high. It is outside the normal range of 60 to 100 that the Clinical Advisor confirmed, and every real training row below 60 is labelled high, so the model was not changed. The Clinical Advisor decides whether this should be Yellow.
- No list of scenarios is complete. The danger-sign rules stay the main safeguard, and performance on Pakistani women is unknown (LI-2).

## Sign-off

| Name | Role | Decision | Date |
|---|---|---|---|
| Muhammad Zain Abbas | Team (ML owner) | | |
| Zain Ali | Team | | |
| | Supervisor | | |
| | Clinical Advisor | | |
