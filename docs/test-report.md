# MediQore test report

Short notes per module, as the roadmap's Definition of done asks ("Short note added to the user guide and test report"). Every run uses synthetic data only (LI-10). The full regression run and the field tests of Phase 4 are added later.

## How the tests run

| Part | Tool | Command | Where it runs |
|---|---|---|---|
| `mobile/` | flutter_test (unit and widget) | `flutter analyze`, `flutter test` | CI on every pull request and push |
| `mobile/` end to end | flutter_test against a real API | `flutter test test/e2e/sync_e2e_test.dart --dart-define=E2E_API_BASE_URL=…` | By hand, against a local API with `seed:demo` |
| `api/` | Jest + Supertest | `npm run lint`, `npm test` | CI, against a migrated `*_test` database |
| `web/` | Jest + Testing Library | `npm run lint`, `npm test`, `npm run build` | CI |
| `db/` | node:test | migrations up, down and up; `npm test` | CI |
| `clinical-rules/` | node:test | `node --test` | CI |

## Phase 1 run, 16 October 2026 (`dev`)

| Suite | Result |
|---|---|
| Mobile unit and widget tests | 205 passed, 5 skipped (the end-to-end tests, which need a real API); `flutter analyze` clean. Rerun after the design pass and the motion of 17 October: 208 passed (3 new motion tests: entrance off with "Remove animations", wizard steps mirrored in Urdu, wrong-PIN shake), every screen on a 320 × 640 phone in Urdu and English |
| Mobile end to end against the local API | 5 passed: Phase 0 record path, M1 activation and PIN-reset reply code, M2 registration, M3 visit with a same-day conflict decided on the portal, background sync |
| API | 191 passed; lint clean |
| Portal | 66 passed; lint and production build clean |
| Database | 32 passed; every migration up, down and up again |
| Clinical Rules Table | 84 passed |

### Module 1: activation and access

- Covered by tests: activation code (format, 48 hours, single use, stored hashed, revoked by a new code or a deactivation), sign-in rate limiting, refresh tokens (rotation; a token whose answer was lost on a weak network accepted once more while its replacement is unused; also days later, until the replacement is used; refused after sign-out, deactivation, password reset or expiry), the remaining-attempt messages after the first two PIN failures and the 30 s wait after the third and each later failure (including behavior after restart, a clock rollback and successful unlock), PIN reset with the reply code (shared test vector between the API and the app), the lock-screen emergency call, the call action between the reset code and reply field while offline, auto-lock, deactivation at the next connection, sign-in again after a password reset with the records and PIN kept, area reassignment, and every screen on a 320 × 640 phone in Urdu and English.
- On a real phone: a test APK was activated on the staging server with an activation code from the portal (October 2026).

### Module 2: registration

- Covered by tests: the four-step wizard with its checks, the offline patient ID, the pregnancy file, the obstetric history and its risk-factor flags from the Clinical Rules Table, GPS capture and the nearest-first list, sync of the whole registration (parents first, a resend is harmless, refusals such as a patient ID already used), and the portal's **Registered women** page.

### Module 3: visits and sync

- Covered by tests: the three-step visit (required pulse, the 30-second pulse counter, blood sugar with unit, date and source and its mg/dL conversion, the six danger-sign questions, range checks from the Clinical Rules Table), the encrypted database (wrong key refused, older databases moved to the random key), and sync:
  - outbox push in batches with priority, pull by server number, idempotent resend;
  - edits made on an older version and possible duplicate women held for the supervisor's Conflict Review, and the decision reaching the phone;
  - refused records kept on the phone, counted on the home screen and sent again at every sync;
  - tokens refreshed at every sync, with the newest stored token;
  - the open app syncing after a save, when the network returns, while records wait and every 10 minutes otherwise;
  - background sync with the app locked or closed: records sent with the Keystore key, skipped while the app is open, retried later without a network, stopping when the sign-in has expired, and only pushing after an area change;
  - the daily sync reminder and the last-sync time on the home screen (LI-8).
- To check on a real phone in airplane mode: background sync on Android after the network returns (Android picks the moment, usually within minutes), with the app locked and with it closed.

### Module 10 base: the portal

- Covered by tests: dashboard cards (registered women, visits this week, LHWs synced today, conflicts) and LHW activity, all filtered by district, Union Council and LHW, an LHW whose last sync is 2 days old highlighted, the map and its period filter, the 5-minute refresh, a woman's visits, LHW accounts with the activation code banner, supervisor and admin accounts, geography, hospitals and referral centres, roles and the audit log, role checks and area scoping on every route.
- Checked in a browser at desktop and phone width (no sideways scroll), on synthetic data.

## Phase 1 roadmap check, 22 October 2026 (`dev`)

Cross-check of Modules 1, 2, 3 and 10 against the roadmap of 22 Oct 2026, and the new transitions.

| Suite | Result |
|---|---|
| Mobile unit and widget tests | 225 passed, 5 skipped (the end-to-end tests); `flutter analyze` clean; every screen on a 320 × 640 phone in Urdu and English |
| Mobile end to end against the local API | 5 passed: Phase 0 record path, M1 activation and PIN-reset reply code, M2 registration with each phone's activation number in the Patient ID, M3 visits from two phones on the same day (both stored) and an edit made on an older version decided on the portal, background sync |
| API | 217 passed; lint clean |
| Portal | 73 passed; lint and production build clean |
| Database | 34 passed; the new migration up, down and up again |
| Clinical Rules Table | 89 passed |

What the new tests cover:

- record versions: an accepted edit raises `version`; a resend is never a conflict; an edit made on an older version waits for **Keep the server's version** or **Use the phone's edit**, for households and pregnancies;
- possible duplicate women (same name, husband's name and household): stored, listed, and merged only after a confirmation;
- the Patient ID with the activation number, and the app's duplicate warning before registering;
- the pregnancy dated by month, LMP or card EDD, the EDD and weeks, and the fetal-movement question only from 22 weeks (first felt at 16–22 weeks, confirmed by the Clinical Advisor; Rules Table 0.3.0, to be signed);
- vitals outside the normal range flagged in amber; blood sugar stored in the unit it was recorded in;
- `GET /sync/config` and a newer downloaded Clinical Rules Table on the phone; area reassignment clears the old area only when nothing waits;
- role permissions edited on the portal, followed by the routes and the portal's pages at once; the tehsil filter;
- transitions: 150–250 ms, linear or ease-out; screens fade, forms slide up, cards expand into their screen; none with "Remove animations".

## Module 10 portal verification, 27 November 2026 (`dev`)

| Check | Result |
|---|---|
| API and access controls | 276 passed on PostgreSQL 15 with Chromium enabled. The suite covers area assignment, dashboard totals, late sync, alerts and acknowledgement, notification routing with a mock sender, child analytics, scoped administration and report retries and downloads. |
| Portal | 87 passed. Lint and the production build passed. |
| Database and rules | 35 database tests passed. Migrations applied, rolled back and reapplied. The rules loader succeeded and 90 Clinical Rules Table tests passed. |
| Production container | Chromium smoke at 1440 px and 390 px exercised the dashboard and alerts, including acknowledgement, and opened the activity, child, polio, reports and configuration pages. The scheduler produced PDF and Excel files. The PDF embedded Jameel Noori Nastaleeq and the Excel archive passed validation. |
| Load smoke | Synthetic dataset with 1,200 households and 1,293 visits. PostgreSQL used the visit area/date index for a scoped 30-day visit count. The browser loaded the supervisor views against the same dataset. |

Field acceptance still requires live Firebase delivery to an installed portal and the offline mobile-to-portal flows for Modules 4–9, including acknowledgement reaching the LHW's phone. The checks above used synthetic data.

## Module 4 run, 26 December 2026 (`dev`)

| Suite | Result |
|---|---|
| Mobile unit and widget tests | 325 passed, 8 skipped (the end-to-end tests, run separately below); `flutter analyze` clean |
| Mobile end to end against the local API | 8 passed, with the new M4 path: results with five features, six features, without the model and from a danger sign reach the server and a second phone |
| API | 315 passed; lint clean |
| Portal | 98 passed; lint and production build clean |
| Database | 39 passed; the new migration up, down and up again |
| Clinical Rules Table | 90 passed |
| Model training | 30 passed; ruff clean |

Run locally on Node.js 22 and PostgreSQL 16; CI uses Node.js 24 and PostgreSQL 15.

### Model scores (BO-2)

Data: Mendeley Maternal health risk data, 6,103 raw rows, 22 impossible and 1 repeated row dropped, 6,080 left; 4,873 for training and 1,207 held out. Chosen on five validation folds: Random Forest with a high-risk threshold of 0.45 for both input sets. Hold-out scores:

| Input set | High-risk recall (target 0.90) | High-risk precision | Macro-F1 | ROC-AUC |
|---|---|---|---|---|
| Five features | 0.908 | 0.832 | 0.897 | 0.983 |
| Six features | 0.919 | 0.897 | 0.927 | 0.990 |

All scores, every candidate and the confusion matrices are in [`ml/reports/metrics.json`](../ml/reports/metrics.json). Python and ONNX differ by less than 0.000001 on every hold-out row, also after the app's unit conversion. The Dart app gives the same answers on fixed made-up inputs.

These are the scores of model version 1.0, which called a normal 110/70 high risk. Version 1.2 below replaces it.

### What the tests cover

- every danger-sign rule and the final level, against the shared cases of the Clinical Rules Table;
- °C to °F and mg/dL to mmol/L; the six-feature model only with a fasting reading of the same day; no result from the model when an input is missing or a model file is missing, damaged or failing;
- the visit, its result and its flags saved together or not at all, and synced parents first;
- the trend, the flags beside the colour, the reason, the decision-support note and the versions on the result screen, in Urdu and English on a small phone without overflow;
- upgrading a phone from database version 6 without losing visits or waiting records.

### Not done yet

- Speed on the lowest-spec test phone (target under 1 second) and the whole flow in airplane mode on a real phone.
- SRS FR4.8 and the emergency screen: the referral form (M5 FE-1) and the emergency screen (M5 FE-2) do not exist yet. Until then a Red result shows a notice, and an Emergency shows the emergency call button.
- Review of the Urdu and English explanation phrases by the Clinical Advisor, and the signature on the Clinical Rules Table.

## Module 4 models 1.2, 27 December 2026 (`dev`)

Trained again with 2,000 made-up rows for readings the dataset lacks (amendment A4, [decision 0007](decisions/0007-mendeley-dataset.md)). Same split; Random Forest chosen for both sets, with thresholds 0.45 and 0.49. Scores on the 1,207 real hold-out rows, which hold no made-up row. The hold-out set was also read for versions 1.0 and 1.1, so this is not a first look:

| Input set | High-risk recall (target 0.90) | High-risk precision | Macro-F1 | ROC-AUC |
|---|---|---|---|---|
| Five features | 0.932 | 0.801 | 0.884 | 0.979 |
| Six features | 0.921 | 0.884 | 0.921 | 0.987 |

Scenario checks on fresh made-up rows, which test our ranges and not clinical truth: healthy visits are low in 98% to 99.8%; low, raised, just raised and severe BP, fever, fast pulse and high fasting sugar always reach at least their level. All 28 fixed visits are right, 140/90 included. CI repeats these checks on the shipped files, and the app's tests check the final colour with the real models and the rules together.

| Suite | Result |
|---|---|
| Model training | 37 passed; ruff clean |
| Mobile unit and widget tests | 326 passed, 8 skipped (the end-to-end tests need an API; not run again, no sync code changed); `flutter analyze` clean |
| API | 316 passed; lint clean |

**Staging.** Every deployment from the first Module 4 push failed: the API loads `clinical-rules/conditions.js`, which the Docker image did not have. The file is now copied, the deployment succeeds, and `api/tests/docker-image.test.js` fails in CI when the image misses a file the server loads. The upgrade of a database with data from the earlier version was run locally.

The scores describe this dataset only and say nothing about patients in Pakistan (LI-2).

## Module 5 run, 27 December 2026 (`dev`)

| Suite | Result |
|---|---|
| Mobile unit and widget tests | 353 passed; `flutter analyze` clean |
| Mobile end to end against the local API | 9 passed, with the new M5 path: alert, receipt, acknowledgement on the portal, SMS report, referral with outcome and closing all reach the server and a second phone |
| API | 322 passed; lint clean |
| Portal | 99 passed; lint and production build clean |
| Database | 39 passed; the new migration up, down and up again |
| Clinical Rules Table | 90 passed |

Run locally on PostgreSQL 16; CI uses Node.js 24 and PostgreSQL 15. SMS, calls, the alarm and notifications are replaced by a stand-in in every test.

**What the tests cover:** the alert saved with its visit or not at all; the alert sent before older records; each option alone, failing, repeated and unavailable; SMS sent, delivered and failed, also while the app is locked; the time limit, its notification and that nothing is sent without a tap; both ways of acknowledging; every closing reason and running the rules again; the referral to the nearest hospital and its outcome; the small-phone layout in Urdu and English; upgrading a phone from earlier database versions, 1 and 7 included.

**Found and fixed on the way:**

- A phone with the first database version could not be upgraded.
- An emergency visit sent ahead of the same woman's older unsent visits got an earlier number than they did, which would have turned her risk trend around. They now go together.
- The recent-visit card on Home overflowed on a small phone in Urdu.

**Not done yet:**

- On a real phone: SMS with one and two SIMs, a direct call, the alarm, the time-limit notification with the app closed, and the whole flow in airplane mode.
- Web push on staging, which needs the Firebase settings.
- The Clinical Advisor's review of the safety steps, and the supervisor's confirmation of A5.

## Module 6 run, 27 December 2026 (`dev`)

| Suite | Result |
|---|---|
| Mobile unit and widget tests | 385 passed; `flutter analyze` clean |
| Mobile end to end against the local API | 10 passed, with the new M6 path: plan, TT dose, supplements, report with its picture, PDF, twins and a second phone |
| API | 342 passed; lint clean |
| Portal | 100 passed; lint and production build clean |
| Database | 40 passed |
| Clinical Rules Table | 113 passed |

Run locally on PostgreSQL 16; CI uses Node.js 24 and PostgreSQL 15. The camera, text recognition and reminders are replaced by a stand-in in every test, so the tests check how recognised text is read, not how well the phone recognises it.

**What the tests cover:** the ANC windows, missed and late contacts; no second plan on another phone; TT intervals; supplement answers and the compliance score; values read from printed reports and the ones that must be confirmed; pictures uploaded after the data and again after a failure; the anaemia flag, which never changes the colour; trends near a threshold; every outcome, stillbirth or miscarriage at the table's boundary, twins and a maternal death for review; the small-phone layout in Urdu and English; upgrading a phone from database version 8.

**Not done yet:**

- On a real phone: the camera, text recognition on printed reports, the reminder with the app closed, sharing the PDF, and the whole flow in airplane mode.
- The Clinical Advisor's review of the numbers proposed in version 0.4.0 ([decision 0009](decisions/0009-pregnancy-journey.md)).
- The immunisation schedule of a newborn child record is part of Module 8.

## Module 10 completion run, 28 December 2026 (`dev`)

| Suite | Result |
|---|---|
| Mobile unit and widget tests | 390 passed; `flutter analyze` clean |
| Mobile end to end against the local API | 10 passed |
| API | 346 passed; lint clean |
| Portal | 105 passed; lint and production build clean |
| Database | 40 passed; the new migration up, down and up again |
| Clinical Rules Table | 113 passed |
| Load check | 2,400 synthetic households, 995 women and 2,473 visits: every dashboard request answered in under 50 ms on the development machine |
| Browser check | Dashboard, Registered women, LHW activity and LHW accounts at 1360 px and 390 px, without sideways scroll or script errors |

Run locally on PostgreSQL 16; CI uses Node.js 24 and PostgreSQL 15. Synthetic data only.

**Added:** referral completion and overdue follow-ups per LHW; polio and nutrition panels and maternal deaths to review on the dashboard; every emergency alert in the weekly and monthly reports; paging of long lists; indexes for the per-LHW counts; and the app's name written under the logo when the app opens.

**Found and fixed on the way:** the map loaded only the latest 200 households, so an older household with a Red case could be missing from the high-risk layer. It now loads up to 2,000, Red cases first. Cluster circles could also cover each other.

**Not done yet:**

- Web push on staging, which needs the Firebase settings, and an installed portal on a real phone.
- Field data for the immunisation and nutrition views, which comes with Modules 8 and 9 on the phone.
- The opening animation on a real phone.

## Open items

- Real-phone checks in airplane mode for every Phase 1 FE, in both languages, before Phase 1 is signed off (Definition of done).
- Review and merge by the other team member.
