// M5 FE-2, FE-4, FE-5: the emergency alerts that are still open, for the
// emergency screen and the banner. It sends through the option the LHW taps,
// logs every attempt, runs the escalation timer on the phone from the moment
// the alert was made, and asks the server every 30 seconds whether the
// supervisor has acknowledged it. It never contacts anyone on its own.
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../auth/session.dart';
import '../clinical/clinical_rules.dart';
import '../clinical/maternal_rules.dart';
import '../data/area_contacts.dart';
import '../data/emergency_repository.dart';
import '../data/local_data.dart';
import '../data/visit_repository.dart';
import '../l10n/app_localizations.dart';
import '../location/location_service.dart';
import '../phone/phone_dialer.dart';
import '../risk/risk_assessor.dart';
import '../settings/app_settings.dart';
import '../sync/auto_sync.dart';
import '../sync/sync_api.dart';
import '../widgets/clinical_text.dart';
import 'alert_channels.dart';

/// Who an SMS or call goes to.
enum AlertRecipient { supervisor, secondary }

/// Why an SMS or call did not start.
enum AlertProblem { noNumber, failed }

class EmergencyController extends ChangeNotifier {
  EmergencyController({
    required this._session,
    required this._autoSync,
    required this._settings,
    required this._channels,
    required this._dialer,
    required this._location,
    required this._risk,
    required this._rules,
    this.enabled = true,
    this.checkEvery = const Duration(seconds: 30),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _channels.onSmsReport = _onSmsReport;
    _session.addListener(_onSession);
    _autoSync.addListener(_onSync);
    _onSession();
  }

  final Session _session;
  final AutoSync _autoSync;
  final AppSettings _settings;
  final AlertChannels _channels;
  final PhoneDialer _dialer;
  final LocationService _location;
  final RiskAssessor _risk;
  final Future<ClinicalRules> Function() _rules;
  final DateTime Function() _clock;

  /// With false (tests), nothing runs on a timer.
  final bool enabled;

  /// The time between two status checks.
  final Duration checkEvery;

  LocalData? _data;
  List<EmergencyCase> _open = const [];
  AreaContacts _contacts = const AreaContacts();
  Timer? _poll;
  Timer? _limit;
  bool _disposed = false;
  bool _checking = false;
  final Set<String> _sending = {};
  final Map<String, LocationFix> _fixes = {};
  final Map<String, SmsReport> _lateReports = {};
  final Set<int> _scheduled = {};
  String? _visible;

  /// The open alerts, the latest first.
  List<EmergencyCase> get open => _open;
  AreaContacts get contacts => _contacts;

  /// False when the phone surely has no SIM or network.
  bool get hasCellular => _cellular;
  bool _cellular = true;

  /// False when the phone surely has no internet.
  bool get hasInternet => !_autoSync.isKnownOffline;

  /// Whether the Internet option is waiting for the server's receipt.
  bool isSending(String alertId) => _sending.contains(alertId);

  EmergencyCase? find(String alertId) => _open.where((c) => c.alert.id == alertId).firstOrNull;

  /// The alert whose screen is showing; the banner hides itself for it.
  String? get visible => _visible;
  set visible(String? alertId) {
    _visible = alertId;
    // The screen sets it while the tree is being built or taken down.
    scheduleMicrotask(_changed);
  }

  DateTime now() => _clock();
  Duration elapsed(EmergencyCase emergency) {
    final since = _clock().difference(emergency.alert.raisedAt);
    return since.isNegative ? Duration.zero : since;
  }

  /// The time limit has passed and nobody has acknowledged (M5 FE-5).
  bool isOverdue(EmergencyCase emergency) =>
      emergency.acknowledgement == null && elapsed(emergency) >= _contacts.escalation.limit;

  /// The supervisor's number: the area's escalation contact, or else the
  /// supervisor saved at the last sign-in.
  String? numberOf(AlertRecipient recipient) => switch (recipient) {
    AlertRecipient.supervisor => _contacts.escalation.supervisorPhone ?? _session.supervisors.firstOrNull?.phone,
    AlertRecipient.secondary => _contacts.escalation.secondaryPhone,
  };

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  void _onSession() {
    final data = _session.isUnlocked ? _session.data : null;
    if (identical(data, _data)) return;
    _data = data;
    if (data == null) {
      _stop();
      _open = const [];
      _fixes.clear();
      _changed();
      return;
    }
    if (enabled) unawaited(refresh().then((_) => checkNow()));
  }

  void _onSync() {
    if (enabled && _data != null) unawaited(refresh().then((_) => checkNow()));
  }

  /// Rereads the open alerts and what the last sync brought, then sets the timers.
  Future<void> refresh() => _guard((data) async {
    for (final MapEntry(:key, :value) in Map.of(_lateReports).entries) {
      _lateReports.remove(key);
      await _saveReport(data, key, value);
    }
    final contacts = await AreaContacts.read(data.db);
    var open = await data.emergencies.open();
    if (!identical(data, _data)) return;
    _contacts = contacts;
    for (final emergency in open) {
      if (isOverdue(emergency) && emergency.alert.escalationPromptedAt == null) {
        await data.emergencies.markPrompted(emergency.alert.id, emergency.alert.raisedAt.add(contacts.escalation.limit));
      }
    }
    open = await data.emergencies.open();
    final cellular = open.isEmpty || await _channels.hasCellular();
    if (!identical(data, _data)) return;
    _open = open;
    _cellular = cellular;
    await _setTimers();
    _changed();
  });

  // Lock or sign-out can close the database during a read or a write.
  Future<void> _guard(Future<void> Function(LocalData data) action) async {
    final data = _data;
    if (data == null) return;
    try {
      await action(data);
    } catch (_) {
      if (!_disposed && identical(data, _data)) rethrow;
    }
  }

  static int _notificationId(String alertId) => int.parse(alertId.replaceAll('-', '').substring(0, 7), radix: 16);

  Future<void> _setTimers() async {
    final waiting = _open.where((c) => c.acknowledgement == null).toList();
    final l10n = lookupAppLocalizations(_settings.locale);
    final wanted = <int>{};
    DateTime? next;
    for (final emergency in waiting) {
      final at = emergency.alert.raisedAt.add(_contacts.escalation.limit);
      if (!at.isAfter(_clock())) continue;
      final id = _notificationId(emergency.alert.id);
      wanted.add(id);
      if (next == null || at.isBefore(next)) next = at;
      if (_scheduled.contains(id)) continue;
      // No name or ID: a notification shows on the locked phone (LI-8).
      await _channels.notifyAt(id, at, title: l10n.emergencyLimitTitle, body: l10n.emergencyLimitBody);
    }
    // An alert answered, closed or made on another day needs no notification.
    for (final id in {..._scheduled, for (final c in _open) _notificationId(c.alert.id)}.difference(wanted)) {
      await _channels.cancelNotification(id);
    }
    _scheduled
      ..clear()
      ..addAll(wanted);
    if (!enabled) return;
    _limit?.cancel();
    _limit = next == null ? null : Timer(next.difference(_clock()) + const Duration(seconds: 1), refresh);
    if (waiting.isEmpty) {
      _poll?.cancel();
      _poll = null;
    } else {
      _poll ??= Timer.periodic(checkEvery, (_) => checkNow());
    }
  }

  void _stop() {
    _poll?.cancel();
    _limit?.cancel();
    _poll = null;
    _limit = null;
    _scheduled.clear(); // the notifications themselves stay set while the app is locked
  }

  /// The alert of a visit that was just saved: sounds the alarm, starts the
  /// timer and finds the position for the SMS. Null when it has none.
  Future<String?> start(String visitId) async {
    final id = await _data?.emergencies.openFor(visitId);
    if (id == null) return null;
    unawaited(_channels.startAlarm());
    await refresh();
    unawaited(_locate(id));
    return id;
  }

  Future<void> stopAlarm() => _channels.stopAlarm();

  // Her home's saved position goes into the SMS. Without one, the phone's own
  // position is looked up in the background; the buttons never wait for it.
  Future<void> _locate(String alertId) async {
    final home = find(alertId)?.household;
    if (home?.latitude != null && home?.longitude != null) return;
    try {
      if ((await _location.current()).fix case final fix?) _fixes[alertId] = fix;
    } on Object catch (error) {
      debugPrint('No position for the emergency SMS: ${error.runtimeType}');
    }
  }

  /// The position of an emergency: her home, or the phone when it was found.
  (double, double)? positionOf(EmergencyCase emergency) {
    final home = emergency.household;
    if (home?.latitude case final lat? when home?.longitude != null) return (lat, home!.longitude!);
    final fix = _fixes[emergency.alert.id];
    return fix == null ? null : (fix.latitude, fix.longitude);
  }

  /// The SMS (M5 FE-2): the patient ID, never her name, with the LHW, the area,
  /// the danger signs and a map link where there is a position.
  Future<String> smsText(EmergencyCase emergency) async {
    final l10n = lookupAppLocalizations(_settings.locale);
    final user = _session.user!;
    final position = positionOf(emergency);
    final text = [
      l10n.emergencySmsTitle,
      l10n.emergencySmsPatient(emergency.woman?.patientCode ?? '–'),
      l10n.emergencySmsLhw(user.displayName(urdu: _settings.isUrdu), user.areaName ?? '–'),
      l10n.emergencySmsSigns(emergencySigns(l10n, await _rules(), emergency.assessment, emergency.visit).join(', ')),
      if (position != null) 'https://maps.google.com/?q=${position.$1.toStringAsFixed(6)},${position.$2.toStringAsFixed(6)}',
    ].join('\n');
    // The marks that order text on a screen would double the length of an English SMS.
    return text.replaceAll(RegExp('[\u2066-\u2069]'), '');
  }

  /// The Internet option: sends the alert to the server first of all and waits
  /// for its receipt. With [onlyIfUsable] (Send all), a phone without internet
  /// logs "not available" instead of trying.
  Future<void> sendByInternet(String alertId, {bool onlyIfUsable = false}) async {
    if (_sending.contains(alertId) || _data == null) return;
    final at = _clock();
    var status = 'sent';
    AlertStatus? answer;
    if (onlyIfUsable && !hasInternet) {
      status = 'not_available';
    } else {
      _sending.add(alertId);
      _changed();
      try {
        answer = await _session.raiseAlert(alertId).timeout(const Duration(seconds: 30));
      } on Object catch (error) {
        debugPrint('The Internet option failed: ${error.runtimeType}');
        status = hasInternet ? 'failed' : 'not_available';
      } finally {
        _sending.remove(alertId);
      }
    }
    await _guard((data) async {
      await data.emergencies.logAttempt(
        alertId,
        channel: 'internet',
        recipient: AlertRecipient.supervisor.name,
        status: status,
        confirmation: status == 'sent' ? 'automatic' : null,
        at: at,
      );
      if (answer != null) {
        await data.emergencies.saveStatus(alertId, receivedAt: answer.receivedAt, acknowledgement: answer.acknowledgement);
      }
    });
    await refresh();
  }

  /// The SMS option, from her own SIM or through the phone's SMS app.
  Future<AlertProblem?> sendBySms(
    String alertId, {
    AlertRecipient to = AlertRecipient.supervisor,
    bool onlyIfUsable = false,
  }) async {
    final emergency = find(alertId);
    final data = _data;
    if (emergency == null || data == null) return null;
    final number = _digits(numberOf(to));
    if (number == null || (onlyIfUsable && !_cellular)) {
      await _log(alertId, 'sms', to, 'not_available');
      return number == null ? AlertProblem.noNumber : null;
    }
    // Logged first, so a report that comes at once finds its attempt. "Sent"
    // without a confirmation is not yet a delivery (M5 FE-4 d).
    final id = await data.emergencies.logAttempt(alertId, channel: 'sms', recipient: to.name, status: 'sent');
    final handover = await _channels.sendSms(id, number, await smsText(emergency));
    if (handover == SmsHandover.failed) await _guard((data) => data.emergencies.updateAttempt(id, status: 'failed'));
    if (handover == SmsHandover.smsApp) _byHand.add(id);
    await refresh();
    return handover == SmsHandover.failed ? AlertProblem.failed : null;
  }

  // SMS attempts Android will not report on.
  final Set<String> _byHand = {};

  /// Whether the last SMS waits for the phone's own report.
  bool isWaitingForReport(String attemptId) => !_byHand.contains(attemptId);

  /// The Call option. Without the permission the dialer opens with the number.
  Future<AlertProblem?> call(
    String alertId, {
    AlertRecipient to = AlertRecipient.supervisor,
    bool onlyIfUsable = false,
  }) async {
    final number = _digits(numberOf(to));
    if (number == null || (onlyIfUsable && !_cellular)) {
      await _log(alertId, 'call', to, 'not_available');
      return number == null ? AlertProblem.noNumber : null;
    }
    final started = await _channels.call(number) || await _dialer.dial(number);
    // Android does not say whether a call was answered: the LHW does.
    await _log(alertId, 'call', to, started ? 'sent' : 'failed');
    return started ? null : AlertProblem.failed;
  }

  static String? _digits(String? number) {
    final digits = number?.replaceAll(RegExp('[^0-9+]'), '') ?? '';
    return digits.isEmpty ? null : digits;
  }

  Future<void> _log(String alertId, String channel, AlertRecipient to, String status) async {
    await _guard((data) => data.emergencies.logAttempt(alertId, channel: channel, recipient: to.name, status: status));
    await refresh();
  }

  /// "Send all" (M5 FE-2): every option that is usable now. The call comes last,
  /// because it covers the screen.
  Future<AlertProblem?> sendAll(String alertId) async {
    _cellular = await _channels.hasCellular();
    unawaited(sendByInternet(alertId, onlyIfUsable: true));
    final sms = await sendBySms(alertId, onlyIfUsable: true);
    final call = await this.call(alertId, onlyIfUsable: true);
    return sms ?? call;
  }

  void _onSmsReport(String id, SmsReport report) {
    if (_data == null) {
      _lateReports[id] = report; // saved at the next unlock
      return;
    }
    unawaited(_guard((data) => _saveReport(data, id, report)).then((_) => refresh()));
  }

  static Future<void> _saveReport(LocalData data, String id, SmsReport report) => data.emergencies.updateAttempt(
    id,
    status: report.name,
    confirmation: report == SmsReport.failed ? null : 'automatic',
  );

  /// "SMS sent" after the phone's own SMS app (SRS FR5.6).
  Future<void> confirmSms(String attemptId) async {
    await _guard((data) => data.emergencies.updateAttempt(attemptId, confirmation: 'manual'));
    await refresh();
  }

  /// "Supervisor reached": counts as an acknowledgement and stops the timer.
  Future<void> supervisorReached(String alertId) async {
    await _guard((data) => data.emergencies.supervisorReached(alertId));
    await refresh();
  }

  Future<void> confirmValues(String alertId) async {
    await _guard((data) => data.emergencies.confirmValues(alertId));
    await refresh();
  }

  Future<void> close(String alertId, CloseReason reason) async {
    await _guard((data) async {
      if (reason == CloseReason.supervisorReached && find(alertId)?.acknowledgement == null) {
        await data.emergencies.supervisorReached(alertId);
      }
      await data.emergencies.close(alertId, reason);
    });
    await stopAlarm();
    await refresh();
  }

  /// Saves corrected values, checks the visit again and closes the alert with
  /// [reason] when it no longer is an Emergency (M5 FE-4). Returns whether it closed.
  Future<bool> correct(String alertId, VisitInput input, CloseReason reason) async {
    final emergency = find(alertId);
    final data = _data;
    if (emergency == null || data == null) return false;
    final profile = await data.patients.riskProfile(input.pregnancyId);
    final risk = await _risk.assess(
      input,
      rules: await _rules(),
      visitedAt: emergency.visit.visitedAt,
      ageAtRegistration: profile?.age,
      registeredAt: profile?.registeredAt,
      history: profile?.history,
    );
    await data.visits.correct(emergency.visit, input, risk);
    if (risk.ruleResult != RuleResult.emergency) {
      await close(alertId, reason);
      return true;
    }
    await confirmValues(alertId);
    return false;
  }

  /// The status check of M5 FE-5. Offline, the last known status stays.
  Future<void> checkNow() async {
    if (_checking || _data == null || !hasInternet) return;
    // The server can only answer for an alert it already has.
    final waiting = [
      for (final c in _open)
        if (c.acknowledgement == null && (c.alert.receivedAt != null || c.alert.serverSeq != null)) c.alert.id,
    ];
    if (waiting.isEmpty) return;
    _checking = true;
    try {
      for (final id in waiting) {
        final status = await _session.alertStatus(id).timeout(const Duration(seconds: 20));
        await _guard(
          (data) => data.emergencies.saveStatus(id, receivedAt: status.receivedAt, acknowledgement: status.acknowledgement),
        );
      }
    } on Object catch (error) {
      debugPrint('No alert status: ${error.runtimeType}');
    } finally {
      _checking = false;
    }
    await refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    _channels.onSmsReport = null;
    _session.removeListener(_onSession);
    _autoSync.removeListener(_onSync);
    _stop();
    super.dispose();
  }
}
