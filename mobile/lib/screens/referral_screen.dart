// M5 FE-1: the one-tap referral of a Red result, filled in from the phone: the
// patient, her risk factors and the nearest registered hospital with its number.
// M5 FE-3: its outcome, whether she went and what happened there.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../data/app_database.dart';
import '../data/area_contacts.dart';
import '../data/patient_repository.dart';
import '../data/referral_repository.dart';
import '../data/risk_repository.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/app_cards.dart';
import '../widgets/clinical_text.dart';
import '../widgets/curved_header.dart';
import '../widgets/form_fields.dart';
import '../widgets/large_button.dart';
import '../widgets/sync_feedback.dart';

/// The words for a stored outcome (M5 FE-3).
String referralOutcomeText(AppLocalizations l10n, String? id) => switch (id) {
  'treated_sent_home' => l10n.referralOutcomeTreated,
  'admitted' => l10n.referralOutcomeAdmitted,
  'referred_onward' => l10n.referralOutcomeOnward,
  _ => l10n.referralOutcomeOther,
};

class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key, required this.services, required this.visitId, required this.title, this.position});

  final AppServices services;
  final String visitId;

  /// The woman's name and patient ID.
  final String title;

  /// Where she is, when it is already known; else her home, else the GPS.
  final (double, double)? position;

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  VisitRisk? _risk;
  PatientFile? _file;
  AreaContacts _contacts = const AreaContacts();
  late (double, double)? _position = widget.position;
  String? _hospitalId;
  bool _chosen = false;
  DateTime? _followUp;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = widget.services.session.data;
    if (data == null) return;
    bool isCurrent() => mounted && identical(widget.services.session.data, data);
    try {
      final risk = await data.risks.forVisit(widget.visitId);
      final contacts = await AreaContacts.read(data.db);
      final womanId = risk == null ? null : await data.patients.womanIdOf(risk.visit.pregnancyId);
      final file = womanId == null ? null : await data.patients.file(womanId);
      if (!isCurrent()) return;
      final home = file?.household;
      setState(() {
        _risk = risk;
        _contacts = contacts;
        _file = file;
        if (home?.latitude != null && home?.longitude != null) _position ??= (home!.latitude!, home.longitude!);
        _suggest();
      });
      if (_position == null && contacts.hospitals.length > 1) unawaited(_findPosition());
    } catch (_) {
      if (isCurrent()) rethrow;
    }
  }

  // The form is usable at once; the order changes if a position is found.
  Future<void> _findPosition() async {
    final fix = (await widget.services.location.current()).fix;
    if (fix == null || !mounted) return;
    setState(() {
      _position = (fix.latitude, fix.longitude);
      _suggest();
    });
  }

  List<ReferralFacility> get _hospitals => _contacts.nearestTo(_position?.$1, _position?.$2);

  void _suggest() {
    if (!_chosen) _hospitalId = _hospitals.firstOrNull?.id;
  }

  Future<void> _pickFollowUp() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _followUp ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 280)),
    );
    if (picked != null && mounted) setState(() => _followUp = picked);
  }

  Future<void> _save(AppLocalizations l10n) async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.services.data.referrals.refer(
        _risk!,
        by: widget.services.session.user!,
        hospitalId: _hospitalId,
        followUpDueOn: _followUp == null ? null : PatientRepository.calendarDate(_followUp!),
      );
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.referralSaveFailed)));
      if (mounted) setState(() => _saving = false);
      return;
    }
    if (!mounted) return;
    SyncFeedback.showQueuedSave(context);
    messenger.showSnackBar(SnackBar(content: Text(l10n.referralSaved)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final risk = _risk;
    final woman = _file?.woman;
    final hospitals = _hospitals;
    final hospital = hospitals.where((h) => h.id == _hospitalId).firstOrNull;
    final distance = hospital?.distanceFrom(_position?.$1, _position?.$2)?.toStringAsFixed(1);
    const gap = SizedBox(height: 12);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          CurvedHeader(title: l10n.referralTitle, subtitle: widget.title),
          if (risk != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionCard(
                    title: l10n.referralPatient,
                    icon: Icons.person_outline,
                    children: [
                      InfoRow(l10n.regName, woman?.name),
                      InfoRow(l10n.regAge, woman?.age?.toString(), ltr: true),
                      InfoRow(l10n.regHusbandName, woman?.husbandName),
                      InfoRow(l10n.regContactNumber, woman?.contactNumber, ltr: true),
                      InfoRow(l10n.regVillage, _file?.household?.village),
                    ],
                  ),
                  gap,
                  SectionCard(
                    title: l10n.referralFactors,
                    icon: Icons.warning_amber_rounded,
                    children: [
                      for (final factor in ReferralRepository.riskFactorsOf(risk)) Text('• ${riskFactorText(l10n, factor)}'),
                    ],
                  ),
                  gap,
                  SectionCard(
                    title: l10n.referralFacility,
                    icon: Icons.local_hospital,
                    children: [
                      if (hospital == null)
                        NoticeCard(text: l10n.referralNoFacility, tone: NoticeTone.attention)
                      else ...[
                        DropdownField<String>(
                          key: ValueKey(_hospitalId),
                          label: l10n.referralFacility,
                          value: hospital.id,
                          options: [
                            for (final h in hospitals)
                              DropdownOption(h.id, [h.name, ?h.type].join(' · ')),
                          ],
                          onChanged: (id) => setState(() {
                            _chosen = true;
                            _hospitalId = id;
                          }),
                        ),
                        if (distance != null)
                          Text(
                            hospital.id == hospitals.first.id
                                ? l10n.referralNearest('\u2066$distance\u2069')
                                : l10n.referralDistance('\u2066$distance\u2069'),
                          ),
                        InfoRow(l10n.regAddress, hospital.address),
                        InfoRow(l10n.regContactNumber, hospital.phone, ltr: true),
                        if (hospital.phone case final phone?)
                          LargeButton(
                            label: l10n.referralCallHospital,
                            icon: Icons.call,
                            secondary: true,
                            onPressed: () => widget.services.dialer.dial(phone),
                          ),
                      ],
                    ],
                  ),
                  gap,
                  SectionCard(
                    title: l10n.referralFollowUp,
                    icon: Icons.event_outlined,
                    children: [
                      LargeButton(
                        label: _followUp == null
                            ? l10n.referralPickDate
                            : DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag()).format(_followUp!),
                        icon: Icons.calendar_today_outlined,
                        secondary: true,
                        onPressed: _pickFollowUp,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LargeButton(label: l10n.referralSave, icon: Icons.check, onPressed: _saving ? null : () => _save(l10n)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A referral in the woman's file: where, when, and what became of it.
class ReferralCard extends StatelessWidget {
  const ReferralCard({super.key, required this.referral, required this.hospital, required this.onOutcome});

  final LocalReferral referral;
  final String? hospital;
  final VoidCallback onOutcome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final format = DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag());
    final due = DateTime.tryParse(referral.followUpDueOn ?? '');
    final (text, icon, foreground, background) = switch (referral.attended) {
      true => (
        referralOutcomeText(l10n, referral.outcome),
        Icons.check_circle_outline,
        AppColors.statusSynced,
        AppColors.statusSyncedBackground,
      ),
      false => (l10n.referralNotAttended, Icons.cancel_outlined, AppColors.statusProblem, AppColors.statusProblemBackground),
      null when due != null && !due.isAfter(DateTime.now()) => (
        l10n.referralOverdue,
        Icons.event_busy_outlined,
        AppColors.statusProblem,
        AppColors.statusProblemBackground,
      ),
      null => (l10n.referralWaiting, Icons.schedule, AppColors.statusPending, AppColors.statusPendingBackground),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(hospital ?? l10n.referralNoHospital, style: theme.textTheme.titleMedium),
        Text(format.format(referral.referredAt.toLocal()), style: theme.textTheme.bodySmall?.copyWith(color: AppColors.mutedText)),
        const SizedBox(height: 6),
        StatusPill(label: text, icon: icon, foreground: foreground, background: background),
        if (referral.outcomeNote case final note?) Text(note),
        if (referral.attended == null && due != null) Text('${l10n.referralFollowUp}: ${format.format(due)}'),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48), padding: EdgeInsets.zero),
          onPressed: onOutcome,
          child: Text(referral.attended == null ? l10n.referralOutcomeButton : l10n.referralOutcomeEdit),
        ),
      ],
    );
  }
}

class ReferralOutcomeScreen extends StatefulWidget {
  const ReferralOutcomeScreen({super.key, required this.services, required this.referral, required this.title});

  final AppServices services;
  final LocalReferral referral;
  final String title;

  @override
  State<ReferralOutcomeScreen> createState() => _ReferralOutcomeScreenState();
}

class _ReferralOutcomeScreenState extends State<ReferralOutcomeScreen> {
  late bool? _attended = widget.referral.attended;
  late String? _outcome = widget.referral.outcome;
  late final _note = TextEditingController(text: widget.referral.outcomeNote);
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(AppLocalizations l10n) async {
    setState(() => _saving = true);
    try {
      await widget.services.data.referrals.recordOutcome(
        widget.referral.id,
        attended: _attended!,
        outcome: _outcome,
        note: _note.text,
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.referralSaveFailed)));
      setState(() => _saving = false);
      return;
    }
    if (!mounted) return;
    SyncFeedback.showQueuedSave(context);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: 12);
    final complete = _attended == false || (_attended == true && _outcome != null);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          CurvedHeader(title: l10n.referralOutcomeTitle, subtitle: widget.title),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  title: l10n.referralAttendedQuestion,
                  isRequired: true,
                  children: [
                    SegmentedButton<bool>(
                      emptySelectionAllowed: true,
                      segments: [
                        ButtonSegment(value: true, label: Text(l10n.answerYes)),
                        ButtonSegment(value: false, label: Text(l10n.answerNo)),
                      ],
                      selected: {?_attended},
                      onSelectionChanged: (choice) => setState(() => _attended = choice.firstOrNull),
                    ),
                  ],
                ),
                if (_attended == true) ...[
                  gap,
                  SectionCard(
                    title: l10n.referralOutcomeQuestion,
                    isRequired: true,
                    spacing: 0,
                    children: [
                      RadioGroup<String>(
                        groupValue: _outcome,
                        onChanged: (id) => setState(() => _outcome = id),
                        child: Column(
                          children: [
                            for (final id in ['treated_sent_home', 'admitted', 'referred_onward', 'other'])
                              RadioListTile<String>(value: id, title: Text(referralOutcomeText(l10n, id))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                gap,
                AppTextField(label: l10n.referralOutcomeNote, controller: _note, maxLength: 500),
                const SizedBox(height: 16),
                LargeButton(
                  label: l10n.referralOutcomeSave,
                  icon: Icons.check,
                  onPressed: _saving || !complete ? null : () => _save(l10n),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
