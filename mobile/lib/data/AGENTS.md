# Flutter database and repositories

Follow the [application layout guidance](../AGENTS.md) and the rules inherited from the Android app and repository.

- `lib/data/`:
  - `app_database.dart`: the Drift database. Version 5 covered `households`, `women`, `pregnancies`, `obstetric_history` (M2), `visits` (M3), `outbox` and `sync_state`. Version 6 added the child register, polio visits and separate vaccination histories (M7) through `FieldRecordStore`. Version 7 added `risk_assessments`, `risk_flags` and `visits.blood_sugar_fasting` (M4).
    - Every synced table has the base columns, including `areaId` (the area the record was made in, M1 FE-3), `createdBy` and `version` (the server's version, sent back as `baseVersion` with an edit, M3 FE-2). Households, women, pregnancies and obstetric history also have `conflictId`.
    - No foreign keys between synced tables: a pulled woman can arrive before her household.
    - `enqueue(payload)` adds or replaces a record's outbox entry; `setServerSeq`, `clearAreaData` and `clearAllData` work on every synced table.
    - The patient counter: `raisePatientCounter` (from the server's `lastPatientNumber` at sign-in) and `takePatientNumber`.
    - `app_database.g.dart` is generated and committed. After changing tables, run `dart run build_runner build`, bump `schemaVersion` and add the step to `migration` (see `test/data/migration_test.dart`).
    - On the phone it is opened only through `database_opener.dart` (M3 FE-2, decision 0006): `EncryptedDatabaseOpener` sets AES-256 in the SQLCipher format with the raw random key, refuses a wrong key (`WrongDatabaseKey`), encrypts an older unencrypted database in place and `rekey`s an earlier version's database to the new key.
    - `local_data.dart`: the open database with its repositories and sync service, which exist only while the app is unlocked.
  - `household_repository.dart`: every write saves the record and its outbox entry in one transaction, with a UUID v4 made on the device. `setLocation` adds GPS later.
  - `patient_repository.dart` (M2 FE-1–3):
    - `register` saves the household (or reuses a registered woman's home), the woman, her pregnancy file and her obstetric history with their outbox entries in one transaction, parents first.
    - The patient ID is `[LHW code]-[activation number, 2 digits]-[sequence, 4 digits]`, for example `LHW-00001-03-0007` (M2 FE-1): the activation number comes with every session (`SessionUser.activationNumber`, `patientCodePrefix`), and `takePatientNumber` keeps a counter per prefix. Without a number (an older server) it falls back to `LHW-00001-0007`.
    - The pregnancy is dated by the month, the LMP or the EDD on her card (`EddBasis`); `lib/clinical/gestational_age.dart` works out the EDD and the weeks from the table's `gestational_age` section. `sameWoman(name:, age:)` finds a likely duplicate before registering.
    - `list(search:, near:)` sorts by village, then name; with `near` (the LHW's position) by the estimated straight-line distance to the home (`lib/location/distance.dart`, haversine), homes without GPS last, each with `distanceKm` (M2 FE-3). `file(id)` gives the whole pregnancy file. Both report whether the woman is synced, waiting or refused.
  - `risk_repository.dart` (M4): the risk results and their flags. `save` runs inside the transaction of `VisitRepository.record(risk:)`, so a visit and its result are saved and queued together; `forVisit` gives the stored result with the levels up to that visit, in server order.
  - `visit_repository.dart` (M3 FE-1): `record` saves a visit and its outbox entry in one transaction; `recent(limit)` gives the home screen's latest visits with their woman; `forPregnancy` lists the visits, latest first by server number, then the unsynced ones in the order saved (never by phone clock), each with its `SyncStatus` (synced, waiting, refused or held). Vitals are stored in one unit each: mmHg, kg, °C, beats per minute; blood sugar as typed, with its unit (`bloodSugarValue`, `bloodSugarUnit`).
  - `journey_repository.dart` (M6): `update` plans and completes the ANC contacts; `of` reads a pregnancy's journey for the screen; `recordDose`, `recordSupplements`, `saveReport`, `recordOutcome` and `recordChildDeath` save each step with its outbox entries in one transaction. Version 9 of the database added its records (in `child_field_records`) and `ReportImages`.
