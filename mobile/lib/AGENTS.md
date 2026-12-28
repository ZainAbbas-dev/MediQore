# Flutter application layout

Follow the [Android app guidance](../AGENTS.md). Paths beginning with `lib/` or `test/` in this tree are relative to `mobile/`.

## Scoped guidance

- [Authentication](auth/AGENTS.md)
- [Local database and repositories](data/AGENTS.md)
- [Sync](sync/AGENTS.md)
- [Screens](screens/AGENTS.md)
- [Theme and motion](theme/AGENTS.md)
- [Shared widgets](widgets/AGENTS.md)

## App entry points and shared services

- `lib/main.dart` → `lib/app.dart`:
  - `main()` reads the saved settings (`AppSettings.load()`) and the Clinical Rules Table (`ClinicalRules.load()`) before the first frame.
  - `MediQoreApp` rebuilds `MaterialApp` whenever the language changes. Its locale and theme follow `AppSettings`: Urdu right to left, English left to right.
  - `BrandSplash` (`lib/screens/brand_splash.dart`), on only from `main.dart`, continues Android's splash when the app opens: the same logo at the same place and size, with the name written under it (2.2 s; a tap skips it; with animations removed the finished name shows for 0.9 s). The app builds underneath.
  - It shows the screen for `Session.stage`: `ActivationScreen`, then `PinCreateScreen` (after activation), `LockScreen` while locked and `HomeScreen` while open. Every change of stage closes the screens opened on top.
  - `InactivityLock` (`lib/widgets/inactivity_lock.dart`) wraps every screen and locks the session after `autoLockAfter` (5 minutes) without a touch (M1 FE-2).
- `lib/settings/app_settings.dart`: `AppSettings` (M3 FE-3, M1 FE-2), with the language, the saved choice and the installation ID (`deviceId`, a UUID v4; sign-out makes a new one with `newDeviceId()`, because the server ties each ID to one account).
  - Saved through `SharedPreferencesStore`; only the keys in `AppSettings.storedKeys`.
  - Tests use `MemorySettingsStore`.
- `lib/phone/phone_dialer.dart`: `PhoneDialer`; `UrlLauncherDialer` opens the dialer with a `tel:` link.
- `lib/l10n/app_en.arb` (template, with descriptions) and `lib/l10n/app_ur.arb` hold every visible string. Add new keys to both files.
  - `AppLocalizations` is generated from them by `flutter pub get` into `lib/l10n/app_localizations*.dart`, which is git-ignored.
  - Use it as `AppLocalizations.of(context).key`.
- `lib/app_services.dart`: the settings, secure store, dialer, database, API client, repositories, sync service, session, automatic sync and the Clinical Rules Table, created once in `main()`. Tests build them with an in-memory database and secure store, Urdu settings kept in memory, a fast PIN hash, a fake dialer and no automatic sync (`testServices()` in `test/helpers.dart`).
- `lib/clinical/` (P0-11): the bundled Clinical Rules Table.
  - `clinical_rules.dart`: `ClinicalRules` (`version`, `status`, `visitRanges`, `obstetricFlags(history)` for M2 FE-2), loaded once in `main()` and kept in `AppServices.clinicalRules`.
  - `conditions.dart`: `conditionHolds`, the table's condition language (all, any, comparisons, in, present), the Dart twin of `clinical-rules/conditions.js`; `test/clinical_rules_test.dart` runs it on the shared `test-cases.json`.
- `lib/clinical/visit_ranges.dart` (M3 FE-1, P0-11): `VisitRanges` from the `visit_entry_checks` section of the bundled Clinical Rules Table, with the table's `version`. Per vital: `allowed` (outside it the value is impossible and cannot be saved), `plausible` (outside it the LHW confirms the value) and `decimals`. Also the pulse counter's `pulseCountSeconds` and `pulseMultiplier`, and `mmolLFromMgDl` (the table's `blood_sugar_conversion`, rounded to one decimal). The table is marked "pending clinical review" until the Clinical Advisor signs it (`clinical-rules/README.md`).
