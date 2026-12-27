import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart' show initializeDateFormatting;
import 'package:intl/intl.dart' show DateFormat;

import 'auth/pin.dart';
import 'auth/secure_store.dart';
import 'auth/session.dart';
import 'build_flags.dart';
import 'clinical/clinical_rules.dart';
import 'clinical/visit_ranges.dart';
import 'data/app_database.dart';
import 'data/database_opener.dart';
import 'data/household_repository.dart';
import 'data/local_data.dart';
import 'data/patient_repository.dart';
import 'data/visit_repository.dart';
import 'emergency/alert_channels.dart';
import 'emergency/emergency_controller.dart';
import 'l10n/app_localizations.dart';
import 'location/location_service.dart';
import 'phone/phone_dialer.dart';
import 'records/report_scanner.dart';
import 'risk/risk_assessor.dart';
import 'risk/risk_model.dart';
import 'settings/app_settings.dart';
import 'sync/auto_sync.dart';
import 'sync/background_sync.dart';
import 'sync/background_tasks.dart';
import 'sync/sync_api.dart';
import 'sync/sync_gate.dart';
import 'sync/sync_service.dart';

/// The app's long-lived objects, created once in main() and handed to the
/// screens that need them. Tests pass an in-memory database opener, a fake API,
/// a secure store in memory and, by default, settings that start in Urdu and
/// are not saved.
///
/// The database and everything that uses it exist only while the app is
/// unlocked (M3 FE-2): [db], [households], [patients], [visits] and [sync]
/// throw a [StateError] while it is locked. Screens that use them are closed on
/// lock.
class AppServices {
  /// With [autoSync] false (tests), records sync only when asked.
  AppServices({
    required this.opener,
    required this.api,
    required this.secureStore,
    AppSettings? settings,
    Duration? autoLockAfter,
    int? pinIterations,
    DateTime Function()? clock,
    this.location = const GeolocatorLocationService(),
    this.dialer = const UrlLauncherDialer(),
    bool autoSync = true,
    ClinicalRules? clinicalRules,
    RiskAssessor? risk,
    AlertChannels? alertChannels,
    ReportScanner? scanner,
    this.backgroundScheduler = const NoBackgroundScheduler(),
    SyncGate? syncGate,
    Stream<bool>? connectivity,
  }) : settings = settings ?? AppSettings(),
       risk = risk ?? RiskAssessor(loadModel: RiskModel.load),
       alertChannels = alertChannels ?? AndroidAlertChannels(),
       scanner = scanner ?? DeviceReportScanner(),
       _clock = clock ?? DateTime.now,
       _bundledRules = clinicalRules {
    session = Session(
      opener: opener,
      api: api,
      settings: this.settings,
      secure: secureStore,
      syncGate: syncGate,
      autoLockAfter: autoLockAfter ?? Session.defaultAutoLockAfter,
      pinIterations: pinIterations ?? PinVerifier.defaultIterations,
      clock: clock,
    );
    session.afterSync = (_) => updateJourneys(afterSync: true);
    this.autoSync = AutoSync(
      session: session,
      enabled: autoSync,
      settings: this.settings,
      gate: syncGate,
      scheduler: backgroundScheduler,
      connectivity: connectivity,
    );
    emergencies = EmergencyController(
      session: session,
      autoSync: this.autoSync,
      settings: this.settings,
      channels: this.alertChannels,
      dialer: dialer,
      location: location,
      risk: this.risk,
      rules: () async => this.clinicalRules ?? await ClinicalRules.load(),
      enabled: autoSync,
      clock: clock,
    );
  }

  /// Real services on the phone. [settings] come from [AppSettings.load] and
  /// [clinicalRules] from [ClinicalRules.load]. A test build uses the server address
  /// saved on the activation screen, if any.
  factory AppServices.onDevice({required AppSettings settings, required ClinicalRules clinicalRules}) => AppServices(
    opener: EncryptedDatabaseOpener(),
    api: SyncApi(baseUrl: apiAddressFor(settings)),
    secureStore: KeystoreSecureStore(),
    settings: settings,
    clinicalRules: clinicalRules,
    backgroundScheduler: const WorkmanagerScheduler(),
    syncGate: FileSyncGate(),
    connectivity: Connectivity().onConnectivityChanged.map(
      (results) => results.any((result) => result != ConnectivityResult.none),
    ),
  );

  final DateTime Function() _clock;
  final DatabaseOpener opener;
  final SyncApi api;
  final AppSettings settings;

  /// The Keystore-backed store for the database key, the activation secret,
  /// the refresh token and the PIN check (M1 FE-2, LI-8).
  final SecureStore secureStore;

  /// Opens the phone's dialer for the emergency call to the supervisor.
  final PhoneDialer dialer;

  /// The phone's GPS, for the home location (M2 FE-3).
  final LocationService location;

  /// The Clinical Rules Table bundled with the app, read at start (P0-11).
  final ClinicalRules? _bundledRules;

  /// The Clinical Rules Table in use: the one the server sent (M3 FE-2) when
  /// it is newer than the bundled copy, otherwise the bundled one. The screens
  /// that use it read the bundled file themselves when this is null.
  ClinicalRules? get clinicalRules {
    final downloaded = session.downloadedRules;
    final bundled = _bundledRules;
    if (downloaded != null && (bundled == null || downloaded.isNewerThan(bundled))) return downloaded;
    return bundled;
  }

  /// Works out the risk result of a visit on the phone (M4 FE-1, FE-4).
  final RiskAssessor risk;

  /// The visit form's range checks (M3 FE-1).
  VisitRanges? get visitRanges => clinicalRules?.visitRanges;

  /// Background sync with the app locked or closed (M3 FE-2); does nothing in tests.
  final BackgroundScheduler backgroundScheduler;

  /// Activation, the PIN lock, the tokens for sync (M1 FE-2) and the open database.
  late final Session session;

  /// Syncs on its own while the app is unlocked and online (M3 FE-2).
  late final AutoSync autoSync;

  /// The phone's SMS, call, alarm and notification (M5 FE-2, FE-4, FE-5).
  final AlertChannels alertChannels;

  /// The camera, the gallery and the text recognition for health reports (M6 FE-2).
  final ReportScanner scanner;

  /// The open emergency alerts, for the emergency screen and the banner (M5).
  late final EmergencyController emergencies;

  /// M6 FE-1: brings the ANC plans up to date after a registration, a visit or a
  /// sync, and sets the reminders of the coming contacts.
  Future<void> updateJourneys({bool afterSync = false}) async {
    final open = session.data;
    final user = session.user;
    if (open == null || user == null) return;
    try {
      final rules = clinicalRules ?? await ClinicalRules.load();
      await open.journeys.update(rules, user, afterSync: afterSync);
      if (user.areaId case final areaId?) await _setReminders(await open.journeys.upcoming(areaId), rules);
    } on Object {
      // Locking closes the database under a running update; the next one repeats it.
      if (identical(session.data, open)) rethrow;
    }
  }

  static const int _reminderHour = 8;
  static const int _reminderDays = 60;
  List<Reminder> _reminders = const [];

  Future<void> _setReminders(Map<DateTime, int> dueDays, ClinicalRules rules) async {
    final l10n = lookupAppLocalizations(settings.locale);
    await initializeDateFormatting(); // also before the first screen has loaded it
    final format = DateFormat.MMMMd(settings.locale.toLanguageTag());
    final now = _clock();
    final reminders = <Reminder>[
      for (final MapEntry(key: due, value: count) in dueDays.entries)
        if (DateTime(due.year, due.month, due.day - rules.pregnancy.reminderDaysBefore, _reminderHour) case final at
            when at.isAfter(now) && at.difference(now).inDays < _reminderDays)
          (
            id: firstReminderId + due.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
            at: at,
            title: l10n.ancReminderTitle,
            body: l10n.ancReminderBody(count, format.format(due)),
          ),
    ];
    if (listEquals(reminders, _reminders)) return;
    _reminders = reminders;
    await alertChannels.setReminders(reminders, channel: l10n.ancReminderTitle);
  }

  /// The open database and its repositories (M3 FE-2).
  LocalData get data => session.data ?? (throw StateError('The app is locked: unlock it to open the database'));

  AppDatabase get db => data.db;
  HouseholdRepository get households => data.households;

  /// Registered women and their pregnancy files (M2).
  PatientRepository get patients => data.patients;

  /// Home visits (M3 FE-1).
  VisitRepository get visits => data.visits;
  SyncService get sync => data.sync;

  /// The API address in use.
  String get serverAddress => api.baseUrl;

  /// Points the app at another server and remembers it on the phone. Only the
  /// activation screen of a test build offers this (see `testBuild`).
  Future<void> setServerAddress(String address) async {
    api.baseUrl = address;
    await settings.setServerAddress(address);
  }

  /// Locks the session and closes the database, for example at the end of a test.
  Future<void> dispose() async {
    emergencies.dispose();
    autoSync.dispose();
    session.lock(null);
    await session.closed;
    await opener.dispose();
  }
}
