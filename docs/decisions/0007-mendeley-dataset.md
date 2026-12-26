# 0007. Training on the Mendeley dataset

- **Status:** Part 1 **Accepted** (decided by the finalized SRS and the roadmap revision of 27 November 2026, amendment A3). Part 2 **Proposed**: people have to choose.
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

**The finding.** No low-risk row in the dataset has a systolic BP below 120 mmHg; 666 medium-risk and 797 high-risk rows do. The models learnt that. For a made-up visit of a 25-year-old with a pulse of 80 and 98.6 °F:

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

**Options**

1. **Leave the models as they are** for the prototype on synthetic data, and report the limitation in the thesis and the demo. This is what is built now, because the SRS asks for exactly this.
2. **Limit what the model may do on its own**, for example Yellow at most when no danger-sign rule fires and the readings are inside the normal ranges of the Clinical Rules Table. This changes M4 FE-4 (final level = the higher of the two), so it needs an amendment and the Clinical Advisor.
3. **Add or change training data** that has low-risk women with normal low pressures (for example the earlier UCI set, after a check of its labels), and train again.

**Recommendation:** option 1 until the supervisor and the Clinical Advisor have seen this table, then option 2 before any field use.

## Sign-off

| Name | Role | Decision | Date |
|---|---|---|---|
| Muhammad Zain Abbas | Team (ML owner) | | |
| Zain Ali | Team | | |
| | Supervisor | | |
| | Clinical Advisor | | |
