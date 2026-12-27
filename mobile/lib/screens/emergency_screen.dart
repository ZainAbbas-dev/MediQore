// M5 FE-2, FE-4, FE-5: the emergency screen (SRS Mockup M5, FR5.1 to FR5.12). It
// opens by itself, with an alarm, when a danger-sign rule makes a visit an
// Emergency. The three alert options are equal and independent, and nothing is
// sent until she taps one. Going back only minimises it to the banner; it closes
// with a reason.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../clinical/clinical_rules.dart';
import '../data/app_database.dart';
import '../data/emergency_repository.dart';
import '../emergency/emergency_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../widgets/app_cards.dart';
import '../widgets/clinical_text.dart';
import '../widgets/curved_header.dart';
import '../widgets/large_button.dart';
import '../widgets/value_check_dialog.dart';
import 'referral_screen.dart';
import 'risk_result_screen.dart';

/// "06:12", or "1:06:12" after an hour, left to right in both languages.
String elapsedText(Duration elapsed) {
  String two(int n) => '$n'.padLeft(2, '0');
  final minutes = two(elapsed.inMinutes % 60), seconds = two(elapsed.inSeconds % 60);
  return '\u2066${elapsed.inHours > 0 ? '${elapsed.inHours}:' : ''}$minutes:$seconds\u2069';
}

/// The acknowledgement status of an alert (SRS FR5.7), without the elapsed time.
String acknowledgementText(AppLocalizations l10n, EmergencyController alerts, EmergencyCase emergency) {
  final acknowledgement = emergency.acknowledgement;
  if (acknowledgement == null) {
    return alerts.isOverdue(emergency) ? l10n.emergencyNotAcknowledged : l10n.emergencyWaiting;
  }
  final time = clockTime(acknowledgement.acknowledgedAt);
  return acknowledgement.method == 'supervisor_reached' ? l10n.emergencyReachedAt(time) : l10n.emergencyAcknowledgedAt(time);
}

String clockTime(DateTime at) => '\u2066${DateFormat.Hm().format(at.toLocal())}\u2069';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key, required this.services, required this.alertId});

  final AppServices services;
  final String alertId;

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  ClinicalRules? _rules;
  EmergencyCase? _case;
  Timer? _clock;
  bool _busy = false;

  EmergencyController get _alerts => widget.services.emergencies;

  @override
  void initState() {
    super.initState();
    _case = _alerts.find(widget.alertId);
    _alerts.visible = widget.alertId;
    _alerts.addListener(_onAlerts);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    _loadRules();
  }

  @override
  void dispose() {
    _clock?.cancel();
    _alerts.removeListener(_onAlerts);
    if (_alerts.visible == widget.alertId) _alerts.visible = null;
    unawaited(_alerts.stopAlarm());
    super.dispose();
  }

  // A closed alert stays on the screen while the screen leaves.
  void _onAlerts() {
    if (mounted) setState(() => _case = _alerts.find(widget.alertId) ?? _case);
  }

  Future<void> _loadRules() async {
    final rules = widget.services.clinicalRules ?? await ClinicalRules.load();
    if (mounted) setState(() => _rules = rules);
  }

  void _tell(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _send(Future<AlertProblem?> Function() action, {AlertRecipient to = AlertRecipient.supervisor}) async {
    final l10n = AppLocalizations.of(context);
    final problem = await action();
    if (!mounted || problem == null) return;
    final number = _alerts.numberOf(to);
    _tell(switch (problem) {
      AlertProblem.noNumber => to == AlertRecipient.supervisor ? l10n.emergencyNoNumber : l10n.emergencyNoSecondary,
      AlertProblem.failed => number == null ? l10n.emergencyFailed : l10n.emergencyCallFailed('\u2066$number\u2069'),
    });
  }

  Set<String> _firedFields(EmergencyCase emergency) => {
    for (final id in emergencyRules(_rules!, emergency.assessment)) ..._rules!.maternal.fieldsOf(id),
  };

  Future<void> _recheck(EmergencyCase emergency, CloseReason reason) async {
    final l10n = AppLocalizations.of(context);
    final input = await showValueCheck(
      context,
      visit: emergency.visit,
      fields: _firedFields(emergency),
      ranges: _rules!.visitRanges,
      withSigns: reason == CloseReason.falseAlarm,
    );
    if (input == null || !mounted) return;
    setState(() => _busy = true);
    final bool closed;
    try {
      closed = await _alerts.correct(widget.alertId, input, reason);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    if (!closed) {
      _tell(l10n.emergencyStillEmergency);
      return;
    }
    _tell(l10n.emergencyClosed);
    // The new result of the corrected visit takes this screen's place.
    unawaited(Navigator.of(context).pushReplacement(
      AppRoutes.form<void>(RiskResultScreen(services: widget.services, visitId: emergency.visit.id, title: _patient(emergency))),
    ));
  }

  Future<void> _close(EmergencyCase emergency) async {
    final l10n = AppLocalizations.of(context);
    final reason = await showModalBottomSheet<CloseReason>(
      context: context,
      sheetAnimationStyle: AppMotion.sheet,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.emergencyCloseTitle, style: Theme.of(context).textTheme.titleMedium),
              ),
              for (final (value, icon, label) in [
                (CloseReason.referralDone, Icons.local_hospital, l10n.emergencyCloseReferral),
                (CloseReason.supervisorReached, Icons.support_agent, l10n.emergencyConfirmReached),
                (CloseReason.falseAlarm, Icons.fact_check_outlined, l10n.emergencyCloseFalseAlarm),
              ])
                ListTile(
                  leading: Icon(icon, color: AppColors.primary),
                  title: Text(label),
                  onTap: () => Navigator.of(context).pop(value),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (reason == null || !mounted) return;
    if (reason == CloseReason.falseAlarm) return _recheck(emergency, reason);
    if (reason == CloseReason.referralDone) {
      // "Referral done" means there is a referral to follow up (M5 FE-3).
      final data = widget.services.session.data;
      final made = await data?.referrals.forVisit(emergency.visit.id) != null || (mounted && await _refer(emergency));
      if (!made || !mounted) return;
    }
    await _alerts.close(widget.alertId, reason);
    if (!mounted) return;
    _tell(l10n.emergencyClosed);
    Navigator.of(context).pop();
  }

  Future<bool> _refer(EmergencyCase emergency) async =>
      await Navigator.of(context).push<bool>(
        AppRoutes.form(
          ReferralScreen(
            services: widget.services,
            visitId: emergency.visit.id,
            title: _patient(emergency),
            position: _alerts.positionOf(emergency),
          ),
        ),
      ) ??
      false;

  String _patient(EmergencyCase emergency) => [
    ?emergency.woman?.name,
    if (emergency.woman?.patientCode case final code?) '\u2066$code\u2069',
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final emergency = _case;
    final rules = _rules;
    if (emergency == null || rules == null) {
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [CurvedHeader(title: l10n.emergencyTitle, color: AppColors.riskRed)],
        ),
      );
    }
    final theme = Theme.of(context);
    final white = theme.textTheme.bodyMedium?.copyWith(color: Colors.white);
    final fields = _firedFields(emergency);
    final check = fields.contains('systolicBpMmhg')
        ? l10n.emergencyCheckBp(bpText(emergency.visit))
        : fields.contains('temperatureC')
        ? l10n.emergencyCheckTemperature(temperatureText(l10n, emergency.visit))
        : null;
    const gap = SizedBox(height: 12);

    // Any touch means she has noticed: the alarm stops.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _alerts.stopAlarm(),
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            CurvedHeader(
              title: l10n.emergencyTitle,
              titleLeading: const Icon(Icons.emergency, color: Colors.white, size: 32),
              color: AppColors.riskRed,
              showBack: false,
              actions: [
                HeaderIconButton(
                  icon: const Icon(Icons.minimize),
                  tooltip: l10n.emergencyMinimise,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text([_patient(emergency), ?emergency.household?.village].join(' · '), style: white),
                  const SizedBox(height: 10),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final sign in emergencySigns(l10n, rules, emergency.assessment, emergency.visit))
                            Text(
                              sign,
                              style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          Text(l10n.emergencyRuleSource, style: theme.textTheme.bodySmall?.copyWith(color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (check != null && !emergency.alert.valuesConfirmed) ...[
                    _CheckBar(
                      text: check,
                      onCorrect: () => _alerts.confirmValues(widget.alertId),
                      onEdit: _busy ? null : () => _recheck(emergency, CloseReason.valueCorrected),
                    ),
                    gap,
                  ],
                  if (!_alerts.hasInternet && !_alerts.hasCellular) ...[
                    NoticeCard(text: l10n.emergencyNoCoverage, tone: NoticeTone.problem, icon: Icons.signal_cellular_off),
                    gap,
                  ] else if (!emergency.isDelivered) ...[
                    NoticeCard(text: l10n.emergencyNotDelivered, tone: NoticeTone.problem),
                    gap,
                  ],
                  _options(l10n, emergency),
                  gap,
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.riskRed),
                    onPressed: () => _send(() => _alerts.sendAll(widget.alertId)),
                    icon: const Icon(Icons.send, size: 28),
                    label: Text(l10n.emergencySendAll),
                  ),
                  if (emergency.last('sms') case final sms?
                      when sms.status == 'sent' && sms.confirmation == null && !_alerts.isWaitingForReport(sms.id)) ...[
                    gap,
                    LargeButton(
                      label: l10n.emergencyConfirmSms,
                      icon: Icons.mark_chat_read_outlined,
                      secondary: true,
                      onPressed: () => _alerts.confirmSms(sms.id),
                    ),
                  ],
                  if (emergency.acknowledgement == null &&
                      (emergency.last('call') ?? emergency.last('sms'))?.status != null) ...[
                    gap,
                    LargeButton(
                      label: l10n.emergencyConfirmReached,
                      icon: Icons.support_agent,
                      secondary: true,
                      onPressed: () => _alerts.supervisorReached(widget.alertId),
                    ),
                  ],
                  gap,
                  _AnswerCard(
                    alerts: _alerts,
                    emergency: emergency,
                    onSms: () => _send(
                      () => _alerts.sendBySms(widget.alertId, to: AlertRecipient.secondary),
                      to: AlertRecipient.secondary,
                    ),
                    onCall: () => _send(
                      () => _alerts.call(widget.alertId, to: AlertRecipient.secondary),
                      to: AlertRecipient.secondary,
                    ),
                  ),
                  gap,
                  LargeButton(
                    label: l10n.riskReferButton,
                    icon: Icons.local_hospital,
                    secondary: true,
                    onPressed: () => _refer(emergency),
                  ),
                  gap,
                  const _Protocol(),
                  gap,
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: AppColors.statusProblem, minimumSize: const Size(0, 48)),
                    onPressed: _busy ? null : () => _close(emergency),
                    child: Text(l10n.emergencyClose),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The three equal options, side by side.
  Widget _options(AppLocalizations l10n, EmergencyCase emergency) {
    final options = [
      (
        Icons.wifi,
        l10n.emergencyInternet,
        _status(l10n, emergency.last('internet'), usable: _alerts.hasInternet, sending: _alerts.isSending(widget.alertId)),
        () => _alerts.sendByInternet(widget.alertId),
      ),
      (
        Icons.sms,
        l10n.emergencySms,
        _status(l10n, emergency.last('sms'), usable: _alerts.hasCellular),
        () => _send(() => _alerts.sendBySms(widget.alertId)),
      ),
      (
        Icons.call,
        l10n.emergencyCall,
        _status(l10n, emergency.last('call'), usable: _alerts.hasCellular),
        () => _send(() => _alerts.call(widget.alertId)),
      ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (icon, label, status, onTap)) in options.indexed) ...[
            if (index > 0) const SizedBox(width: 8),
            Expanded(child: _OptionCard(icon: icon, label: label, status: status, onTap: onTap)),
          ],
        ],
      ),
    );
  }

  (String, _Tone) _status(AppLocalizations l10n, LocalAlertAttempt? last, {required bool usable, bool sending = false}) {
    if (sending) return (l10n.emergencySending, _Tone.waiting);
    return switch (last) {
      null => usable ? (l10n.emergencyNotTried, _Tone.idle) : (l10n.emergencyNotAvailable, _Tone.idle),
      LocalAlertAttempt(status: 'not_available') => (l10n.emergencyNotAvailable, _Tone.idle),
      LocalAlertAttempt(status: 'failed') => (l10n.emergencyFailed, _Tone.failed),
      LocalAlertAttempt(confirmation: null) => (l10n.emergencyUnconfirmed, _Tone.waiting),
      LocalAlertAttempt(channel: 'internet') => (l10n.emergencyReceived, _Tone.confirmed),
      LocalAlertAttempt(channel: 'call') => (l10n.emergencyReached, _Tone.confirmed),
      LocalAlertAttempt(status: 'delivered') => (l10n.emergencyDelivered, _Tone.confirmed),
      _ => (l10n.emergencySent, _Tone.confirmed),
    };
  }
}

enum _Tone { idle, waiting, confirmed, failed }

class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.icon, required this.label, required this.status, required this.onTap});

  final IconData icon;
  final String label;
  final (String, _Tone) status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (text, tone) = status;
    final (foreground, background) = switch (tone) {
      _Tone.idle => (AppColors.statusOffline, AppColors.statusOfflineBackground),
      _Tone.waiting => (AppColors.statusPending, AppColors.statusPendingBackground),
      _Tone.confirmed => (AppColors.statusSynced, AppColors.statusSyncedBackground),
      _Tone.failed => (AppColors.statusProblem, AppColors.statusProblemBackground),
    };
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: foreground.withValues(alpha: 0.4), width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 36, color: AppColors.riskRed),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                DecoratedBox(
                  decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: foreground, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckBar extends StatelessWidget {
  const _CheckBar({required this.text, required this.onCorrect, required this.onEdit});

  final String text;
  final VoidCallback onCorrect;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = OutlinedButton.styleFrom(
      minimumSize: const Size(64, 48),
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.statusPending,
      textStyle: Theme.of(context).textTheme.labelLarge,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.statusPendingBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.statusPending.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.statusPending)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(style: style, onPressed: onCorrect, child: Text(l10n.emergencyCheckCorrect)),
                OutlinedButton(style: style, onPressed: onEdit, child: Text(l10n.emergencyCheckEdit)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Whether the supervisor has answered, the time that has passed, and the
/// secondary contact (SRS FR5.7 to FR5.9).
class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.alerts, required this.emergency, required this.onSms, required this.onCall});

  final EmergencyController alerts;
  final EmergencyCase emergency;
  final VoidCallback onSms;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final answered = emergency.acknowledgement != null;
    final overdue = alerts.isOverdue(emergency);
    final contact = alerts.contacts.escalation;
    final elapsed = alerts.elapsed(emergency);
    final checked = emergency.alert.statusCheckedAt;
    final (colour, icon) = answered
        ? (AppColors.statusSynced, Icons.check_circle)
        : overdue
        ? (AppColors.statusProblem, Icons.notification_important)
        : (AppColors.statusPending, Icons.hourglass_top);
    final muted = theme.textTheme.bodySmall?.copyWith(color: AppColors.mutedText);
    const gap = SizedBox(height: 10);
    final secondary = [?contact.secondaryName, if (contact.secondaryPhone case final phone?) '\u2066$phone\u2069'].join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: colour),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    acknowledgementText(l10n, alerts, emergency),
                    style: theme.textTheme.titleMedium?.copyWith(color: colour, fontWeight: FontWeight.w700),
                  ),
                ),
                if (!answered)
                  Text(
                    elapsedText(elapsed),
                    style: theme.textTheme.titleLarge?.copyWith(color: colour, fontWeight: FontWeight.w800),
                  ),
              ],
            ),
            if (!answered) ...[
              gap,
              Text(checked == null ? l10n.emergencyNoCheckYet : l10n.emergencyLastCheck(clockTime(checked)), style: muted),
              gap,
              LinearProgressIndicator(
                value: (elapsed.inSeconds / contact.limit.inSeconds).clamp(0, 1),
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                color: overdue ? AppColors.riskRed : AppColors.riskYellow,
                backgroundColor: AppColors.statusOfflineBackground,
              ),
              gap,
              Text(overdue ? l10n.emergencyLimitPassed(contact.minutes) : l10n.emergencyLimitNote(contact.minutes)),
            ],
            gap,
            // Filled once the limit has passed; she may use them earlier.
            LargeButton(label: l10n.emergencySmsSecondary, icon: Icons.sms, secondary: !overdue, onPressed: onSms),
            const SizedBox(height: 8),
            LargeButton(label: l10n.emergencyCallSecondary, icon: Icons.call, secondary: !overdue, onPressed: onCall),
            gap,
            Text(secondary.isEmpty ? l10n.emergencyNoSecondary : l10n.emergencySecondaryContact(secondary), style: muted),
          ],
        ),
      ),
    );
  }
}

/// The emergency protocol, step by step (SRS FR5.10). The ticks only help her
/// keep her place; they are not a record.
class _Protocol extends StatefulWidget {
  const _Protocol();

  @override
  State<_Protocol> createState() => _ProtocolState();
}

class _ProtocolState extends State<_Protocol> {
  final Set<int> _done = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SectionCard(
      title: l10n.emergencyProtocol,
      icon: Icons.checklist,
      spacing: 0,
      children: [
        for (final (index, step) in [
          l10n.emergencyStepStay,
          l10n.emergencyStepTreat,
          l10n.emergencyStepTransport,
          l10n.emergencyStepContact,
        ].indexed)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _done.contains(index),
            onChanged: (done) => setState(() => done! ? _done.add(index) : _done.remove(index)),
            title: Text(step),
          ),
        Text(
          l10n.emergencyProtocolPending,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
        ),
      ],
    );
  }
}
