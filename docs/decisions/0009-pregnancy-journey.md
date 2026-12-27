# 0009. Pregnancy journey: what the scope leaves open

- **Status:** Built this way by the team on 27 December 2026. The clinical numbers wait for the Clinical Advisor.
- **Date:** 2026-12-27
- **Scope:** M6 FE-1 to FE-4, LI-9, LI-12

## Clinical numbers (Clinical Rules Table 0.4.0, pending clinical review)

The scope and WHO give the ANC weeks, but not how to count or score them. These are proposals of the team. They are read from the table, so the advisor can change them without a change to the program:

| Rule | Proposal |
|---|---|
| Which visit counts for a contact | From 7 days before its date until the next contact's window opens |
| Missed contact | Its date has passed without such a visit; a later visit inside the window completes it late |
| Reminder | 2 days before the date |
| Treatment compliance score | Folic acid 30%, iron 30%, ANC attendance 40%; a part with nothing recorded is left out |
| Rising trend, "close to" the threshold | Systolic 10 and diastolic 5 mmHg, temperature 0.5 °C, pulse 5 /min below it |
| Birth weight the form accepts | 0.3 to 7 kg (typing errors only) |

Weight and blood sugar have no approved threshold in the table. They get a graph, never a warning.

The advisor's checklist for these rules is [`review-checklist-v0.4.0-additions.pdf`](../../clinical-rules/review-checklist-v0.4.0-additions.pdf).

## Iron and folic acid

The LHW asks at most once a day whether the woman takes each one daily. The percentage is the share of these answers that were yes. Tablets are not counted.

## Report pictures

- The app reads the printed text on the phone, without internet. Only Latin script is read (LI-9). Every value waits for the LHW's check, and a value read with low confidence must be confirmed or corrected before saving.
- The picture is stored inside the phone's encrypted database (AES-256, key wrapped by the Android Keystore), goes up after the data rows, and never enters the gallery.
- The server keeps pictures as files in `DOCUMENTS_DIR`. **On staging they are lost at every restart**, because Render's free plan has no permanent disk. The values stay in the database. A real deployment needs a permanent disk.

## Progress report

The server makes the PDF in Urdu and English, so it needs the internet. The journey screen shows the same facts offline. `share_plus` opens Android's own share window for the PDF. It is not in the Tools table, because the roadmap asks for sharing (M6 FE-3) without naming a package.
