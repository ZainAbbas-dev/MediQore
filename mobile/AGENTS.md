# mobile/: LHW Android app

Flutter app with Modules 1–9, fully offline, in Urdu by default with an English option (M3 FE-3). Supervisors get emergency alerts through the portal's web push, SMS and calls; there is no separate supervisor app (M5 FE-2). Follow the [repository-wide guidance](../AGENTS.md) as well.

> **Phase 1 revision.** Modules 1–3 follow the updated scope: activation code, offline six-digit PIN with progressive delays and supervisor reply-code reset, lock-screen emergency call, a random database key wrapped by the Android Keystore; the four-step registration wizard, obstetric risk-factor flags from the Clinical Rules Table, nearest-first sorting, and the final design of the home, list and file; the three-step visit with the pulse counter, blood sugar unit, date and source, and the danger-sign checklist. Voice guidance is removed (LI-6).

## Stack (updated scope Tools table)

| Tool | Version | Purpose |
|---|---|---|
| Flutter | 3.x; this project needs 3.47 or newer (`pubspec.yaml`) | Android app with Urdu and English UI and offline support (Android only, LI-1) |
| SQLite via Drift | Latest | Offline local storage |
| SQLite3MultipleCiphers via Drift NativeDatabase (`sqlite3` package) | Latest | AES-256 encryption (SQLCipher-compatible cipher) of the local database (M3 FE-2, decision 0006) |
| flutter_secure_storage (Android Keystore) | Latest (11.x) | Keeps the random database key, the activation secret, the refresh token and the PIN check wrapped by a non-exportable Keystore key; the database key is never derived from the password or PIN (M1 FE-2, M3 FE-2, LI-8) |
| flutter_localizations + intl | Latest | Urdu and English ARB files, the language switch in Settings, RTL for Urdu and LTR for English, bidirectional text |
| ONNX Runtime (`onnxruntime_v2`) | 1.23 (pinned) | Runs the bundled risk models on the phone, offline (M4 FE-1) |
| Jameel Noori Nastaleeq (bundled asset) | N/A | Urdu Nastaliq font for all Urdu text |
| Flutter Directionality widget | N/A | RTL context for Urdu, with numeric vitals left to right |
| onnxruntime | Latest | On-device inference of the five- and six-feature risk models |
| JSON lookup table (asset) | N/A | SHAP-derived explanations in Urdu and English, bundled at build time |
| fl_chart | Latest | Vital trend graphs |
| Dart (on-device) | - | Trend slope of each vital over the last three visits against the Clinical Rules Table (M6 FE-3) |
| google_mlkit_text_recognition | Latest | Offline OCR of printed Latin-script hospital reports (LI-9) |
| camera + image_picker | Latest | Report capture from camera or gallery |
| image | Latest | Grayscale and contrast preprocessing before OCR |
| Custom Dart regex engine | - | Clinical value extraction from OCR text |
| flutter_local_notifications | Latest | Local emergency notifications on the LHW app (Layer 1 web push belongs to the portal) |
| own Android channel (`EmergencyChannel.kt`, A5) + flutter_phone_direct_caller + permission_handler + url_launcher | Latest | Layer 2 SMS and Layer 3 call without internet; url_launcher opens the SMS app pre-filled if the SMS permission is denied (LI-4) |
| connectivity_plus + workmanager | Latest (7.3.1, 0.10.x) | Emergency alert record sync in the background; in Phase 1 all records sync in the background (M3 FE-2), and the open app syncs as soon as the network returns |

In the app but not in the Tools table:

| Tool | Purpose |
|---|---|
| share_plus | Shares the PDF progress report (M6 FE-3, decision 0009) |
| shared_preferences | Device settings readable before sign-in: the language (decision 0005), the installation ID and the saved account; never patient data |
| geolocator | Household GPS (roadmap M2 FE-3) |
| crypto (dart.dev) | HMAC-SHA256: the PIN's slow hash (PBKDF2), the PIN-reset reply code, and the earlier versions' password key (read once to move an old database to the new key) |

From the roadmap:

- url_launcher (in the Tools table for Layer 2 and 3 alerts) already opens the dialer for the lock screen's emergency call (M1 FE-2).
- geolocator is used for household GPS (M2 FE-3), behind `LocationService` (`lib/location/location_service.dart`). It needs the location permissions in `AndroidManifest.xml`; GPS works without the internet, but a first fix can take a minute.
- Tests use flutter_test (unit and widget).
- The app is distributed as a signed APK, not through the Play Store.

## Key rules

- No visible string in Dart code: every label goes in the ARB files, with an Urdu and an English entry. Users see both (M1 FE-4).
- The language comes from `AppSettings` (`services.settings`): Urdu by default, English selectable.
  - Test every new screen in both languages, including on a 320 × 640 phone.
  - Don't hard-code a font family or text direction; the theme and locale set them. The exception is text that must stay in one script, such as اردو on the language switch, and numbers, which stay left to right.
- No audio guidance (LI-6): the app relies on written labels, large icons, pictures and colours.
- shared_preferences holds device settings only: the language, the installation ID, the number of waiting records and the account the phone is activated for (profile and area supervisors' names and numbers; never a password, token, key or patient data).
- Secrets go only in the Keystore-backed `SecureStore` (`SecureKeys`): the database key, the activation secret, the refresh token, the PIN verifier and the wrong-PIN count. The access token stays in memory; a locked app forgets it and closes the database.
- The database is encrypted and the app opens it only when the PIN unlocks it (M3 FE-2): use `services.db`, `services.patients` and so on only while the app is unlocked; they throw while it is locked. Background sync opens it briefly on its own, with the same Keystore key, while the app is locked or closed.
- Every write goes to its local table and to the outbox in the same transaction.
- Generate record IDs as UUID v4 on the device; order by `server_seq`, never by device clock.
- Read every clinical rule (ranges, danger signs, flags, EPI, MUAC, IMCI) from the Clinical Rules Table, never hard-code it. The app bundles an exact copy of `clinical-rules/clinical-rules.json` as `assets/clinical/clinical-rules.json` (`test/clinical_rules_test.dart` checks the copy); store the table's `version` with each result. The server reads the same file, so its vital bounds match the app's `allowed` ranges.
- Records sync on their own while the app is unlocked and holds a working refresh token (`AutoSync`), and in the background with WorkManager while it is locked or closed (`BackgroundSync`): every 15 minutes with a network, and as soon as the network returns when records were left waiting. The app and background sync never sync at the same time (`SyncGate`).
- The server address is fixed at build time (`API_BASE_URL`), and release builds are HTTPS-only (M1 FE-2). The one exception is the test APK (`testBuild` in `lib/build_flags.dart`, set with `--dart-define=MEDIQORE_TEST_BUILD=true` by `.github/workflows/apk.yml`):
  - pressing and holding the logo on its activation screen changes the server address (`ActivationScreen.showServerSetting`, saved as `AppSettings.serverAddress`); nothing about the server shows on that screen, and the settings show the address in use;
  - it allows plain HTTP, because the workflow sets `MEDIQORE_ALLOW_HTTP=true` for `android/app/build.gradle.kts`;
  - it shows the Phase 0 checks in the settings.
  Never ship a test build to LHWs.
- Build screens from the shared pieces (`lib/widgets/app_cards.dart`, `curved_header.dart`, the theme). Keep the structure from the [Phase 1 screens](../docs/design/phase1-screens.md) and use current shared colour tokens for headers, white `SectionCard`s and the screen background. Use `InfoRow` for labels and values, `SyncStatusChip` for record sync state and `NoticeCard` for messages. Data entry screens have `LiveStatusBar` at the top.

- Emergencies (Module 5):
  - `VisitRepository.record` saves the alert in the visit's transaction (`EmergencyRepository.raise`). Only the rules make an Emergency, never the model.
  - `lib/emergency/emergency_controller.dart` (`AppServices.emergencies`) does everything else: the options, the timer, the acknowledgement and closing. Screens only show it.
  - An option is confirmed by the server's receipt, Android's SMS report or her own tap; until then the alert shows "not yet delivered". Nothing is sent, and the secondary contact is never contacted, without a tap.
  - Outbox rows with `urgentPriority` go first. Her earlier unsent visits go with the alert, because visits are ordered by the server's number.

- Pregnancy journey (Module 6):
  - `AppServices.updateJourneys` plans the ANC contacts and first TT dose of a new pregnancy, completes contacts from visits and sets the reminders. It runs after a registration, a visit and every sync. A pregnancy pulled from the server is planned only after a full sync, so a second phone never makes a second plan.
  - Windows, weights, margins and boundaries come from `ClinicalRules.pregnancy` (`lib/clinical/pregnancy_rules.dart`).
  - A report's picture lives only in the encrypted database (`ReportImages`) until it is uploaded. Never write it to a file. Values are saved only after the LHW's check.
  - Hb gives a separate flag and never changes the risk colour.

## Scoped guidance

Use the [application layout guide](lib/AGENTS.md) for shared Dart code and [the test guide](test/AGENTS.md) when running or changing Flutter tests.

## Android integration and assets

- `android/app/build.gradle.kts` sets the manifest's `usesCleartextTraffic` placeholder: plain HTTP to a development server in debug builds, and in a release build only when `MEDIQORE_ALLOW_HTTP=true` (the test APK). Other release builds are HTTPS-only.
- `.github/workflows/apk.yml` builds the test APK after each push to `dev` that changes `mobile/`, or on **Run workflow** with a starting server address, and attaches it to the run.
- `android/app/src/main/AndroidManifest.xml` declares the `tel:` dialer query for the emergency call on Android 11 and later, and turns Android backup off so the encrypted database and the Keystore-wrapped keys never go into a cloud backup.
- `android/app/src/main/kotlin/org/mediqore/mediqore/EmergencyChannel.kt` (M5 FE-2, `org.mediqore/emergency`): sends the SMS and reports sent, delivered or failed from Android's own result code, says whether the phone has a cellular network, and rings the alarm. Never replace it with a package that hides the result code ([decision 0008](../docs/decisions/0008-emergency-sms.md)). The time-limit notification is an exact alarm, so it also comes when the app is closed; its text never names the patient.
- `android/app/proguard-rules.pro` (M6 FE-2): lets the release build leave out the text recognition scripts the app does not bundle (LI-9). The manifest removes the microphone and storage permissions that the camera package asks for.
- `assets/risk/`: the risk models, their manifest and the explanation phrases (M4 FE-1, FE-2), written by `python -m mediqore_ml.train` in `ml/`. Never edit them by hand: the app refuses a file whose SHA-256 is not the manifest's.
- `assets/fonts/JameelNooriNastaleeq.ttf`: the bundled Urdu font, declared in `pubspec.yaml` as family `JameelNooriNastaleeq`.

## Commands

`test/risk/onnx_parity_test.dart` runs the real models and needs the desktop library of the `onnxruntime_v2` package on the library path (Linux only; both workflows set it, elsewhere the test is skipped):

```bash
export LD_LIBRARY_PATH="$HOME/.pub-cache/hosted/pub.dev/onnxruntime_v2-1.23.2+2/linux"
flutter test test/risk
```

Run from `mobile/`:

```powershell
flutter pub get             # also generates AppLocalizations from the ARB files
dart run build_runner build # regenerate Drift code after changing lib/data tables
flutter analyze             # lint (CI)
flutter test                # unit and widget tests (CI)

# Run against the API on your laptop (find its Wi-Fi address with ipconfig):
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api/v1   # real phone, same Wi-Fi
flutter run                                                              # emulator: defaults to http://10.0.2.2:3000/api/v1

# The test APK, as .github/workflows/apk.yml builds it (needs the Android SDK; bash):
MEDIQORE_ALLOW_HTTP=true flutter build apk --release --dart-define=MEDIQORE_TEST_BUILD=true --dart-define=API_BASE_URL=http://192.168.1.10:3000/api/v1
```
