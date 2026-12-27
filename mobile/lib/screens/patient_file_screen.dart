// M2 FE-1, FE-2, FE-3: a woman's digital pregnancy file, from the phone (final
// design screen 14). Her details, her home and its location, the current
// pregnancy and the obstetric history captured at registration, with the
// risk-factor flags the Clinical Rules Table finds in it (they never change the
// risk colour unless the signed table says so). A home saved without GPS can
// get its location here later.
// M3 FE-1: a new visit starts here, and the pregnancy's visits are listed with
// whether each has reached the server or is held for the supervisor (FE-2).
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../clinical/clinical_rules.dart';
import '../data/app_database.dart';
import '../data/area_contacts.dart';
import '../data/patient_repository.dart';
import '../data/risk_repository.dart';
import '../data/visit_repository.dart';
import '../l10n/app_localizations.dart';
import '../location/location_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_cards.dart';
import '../widgets/clinical_text.dart';
import '../widgets/curved_header.dart';
import '../widgets/gps_capture.dart';
import '../widgets/form_fields.dart';
import '../widgets/large_button.dart';
import '../widgets/risk_chip.dart';
import 'journey_screen.dart';
import 'referral_screen.dart';
import 'register_screen.dart';
import 'risk_result_screen.dart';
import 'visit_screen.dart';
import '../theme/app_motion.dart';

class PatientFileScreen extends StatefulWidget {
  const PatientFileScreen({super.key, required this.services, required this.womanId});

  final AppServices services;
  final String womanId;

  @override
  State<PatientFileScreen> createState() => _PatientFileScreenState();
}

class _PatientFileScreenState extends State<PatientFileScreen> {
  PatientFile? _file;
  List<VisitSummary> _visits = const [];
  List<LocalReferral> _referrals = const [];
  List<ReferralFacility> _hospitals = const [];
  String? _selectedPregnancyId;
  ClinicalRules? _rules;
  int _loadRevision = 0;

  @override
  void initState() {
    super.initState();
    widget.services.autoSync.addListener(_onSync);
    _load();
  }

  @override
  void dispose() {
    widget.services.autoSync.removeListener(_onSync);
    super.dispose();
  }

  // Like Home, reread the database after a foreground sync finishes.
  void _onSync() => _load();

  Future<void> _load() async {
    final data = widget.services.session.data;
    if (data == null) return;
    final revision = ++_loadRevision;
    bool isCurrent() => mounted && revision == _loadRevision && identical(widget.services.session.data, data);

    try {
      _rules ??= widget.services.clinicalRules ?? await ClinicalRules.load();
      if (!isCurrent()) return;
      final file = await data.patients.file(widget.womanId);
      if (!isCurrent()) return;
      final pregnancy = _viewedPregnancy(file);
      final visits = pregnancy == null ? const <VisitSummary>[] : await data.visits.forPregnancy(pregnancy.id);
      final referrals = pregnancy == null
          ? const <LocalReferral>[]
          : await data.referrals.forPregnancy(pregnancy.id);
      final hospitals = (await AreaContacts.read(data.db)).hospitals;
      if (!isCurrent()) return;
      setState(() {
        _referrals = referrals;
        _hospitals = hospitals;
        _file = file;
        _visits = visits;
      });
    } catch (_) {
      // Lock or sign-out can close the database during an asynchronous read.
      if (isCurrent()) rethrow;
    }
  }

  LocalPregnancy? _viewedPregnancy(PatientFile? file) {
    if (file == null) return null;
    for (final pregnancy in file.pregnancies) {
      if (pregnancy.id == _selectedPregnancyId) return pregnancy;
    }
    return file.pregnancy;
  }

  Future<void> _newVisit(PatientFile file, {DateTime? edd}) async {
    final visitDate = DateTime.now();
    final weeks = edd == null ? null : _rules?.gestationalAge.completedWeeksOn(edd, visitDate);
    final from = _rules?.fetalMovementFromWeeks;
    final sugar = _rules == null ? null : await _reportSugar(file.pregnancy!);
    if (!mounted) return;
    final saved = await VisitScreen.open(
      context,
      VisitScreen(
        services: widget.services,
        pregnancyId: file.pregnancy!.id,
        title: '${file.woman.name} · ${file.woman.patientCode}',
        visitDate: visitDate,
        gestationalWeeks: weeks,
        fetalMovementFromWeeks: from != null && weeks != null && weeks < from ? from : null,
        reportSugar: sugar,
      ),
    );
    if (saved == null || !mounted) return;
    await widget.services.updateJourneys(); // M6 FE-1: the visit may complete an ANC contact
    if (mounted) await _load();
  }

  // M6 FE-2: a blood sugar on a report from after the last visit.
  Future<({double value, bool inMgDl, DateTime on})?> _reportSugar(LocalPregnancy pregnancy) async {
    final journey = await widget.services.data.journeys.of(pregnancy, _rules!);
    final point = journey.series['bloodSugarMmolL']!.lastOrNull;
    if (point == null || !point.fromReport) return null;
    final values = journey.reports.map((r) => r.values).firstWhere((v) => v.bloodSugarValue != null && v.measuredOn == point.on);
    return (value: values.bloodSugarValue!, inMgDl: values.bloodSugarUnit == 'mg_dl', on: values.measuredOn);
  }

  // M6: the ANC contacts, reports, trends and outcome of a pregnancy.
  Future<void> _openJourney(LocalPregnancy pregnancy) async {
    await Navigator.of(context).push(
      AppRoutes.form<void>(
        JourneyScreen(services: widget.services, womanId: widget.womanId, pregnancyId: pregnancy.id),
      ),
    );
    if (mounted) await _load();
  }

  // M4: the stored result of a visit.
  Future<void> _openRisk(PatientFile file, VisitSummary visit) async {
    await Navigator.of(context).push(
      AppRoutes.form<void>(
        RiskResultScreen(
          services: widget.services,
          visitId: visit.visit.id,
          title: '${file.woman.name} · ${file.woman.patientCode}',
        ),
      ),
    );
    if (mounted) await _load(); // a referral may have been made there
  }

  // M5 FE-3: whether she went to the hospital and what happened.
  Future<void> _openOutcome(PatientFile file, LocalReferral referral) async {
    await Navigator.of(context).push(
      AppRoutes.form<bool>(
        ReferralOutcomeScreen(
          services: widget.services,
          referral: referral,
          title: '${file.woman.name} · ${file.woman.patientCode}',
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _newPregnancy(PatientFile file) async {
    final saved = await Navigator.of(context).push<bool>(
      AppRoutes.form(RegisterScreen(services: widget.services, existing: file)),
    );
    if (saved == true && mounted) {
      _selectedPregnancyId = null;
      await _load();
    }
  }

  Future<void> _saveLocation(LocationFix fix, AppLocalizations l10n) async {
    final householdId = _file?.household?.id;
    if (householdId == null) return;
    await widget.services.households.setLocation(householdId, latitude: fix.latitude, longitude: fix.longitude);
    await _load();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.fileLocationSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final file = _file;
    if (file == null) {
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CurvedHeader(title: l10n.fileTitle),
            const Expanded(child: Center(child: CircularProgressIndicator())),
          ],
        ),
      );
    }

    final woman = file.woman;
    final household = file.household;
    final pregnancy = _viewedPregnancy(file);
    final history = file.history;
    final dateFormat = DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag());

    const gap = SizedBox(height: 12);

    final rules = _rules;
    // M2 FE-1: the estimated delivery date and today's gestational age.
    final edd = rules == null || pregnancy == null
        ? null
        : rules.gestationalAge.eddOf(
            estimatedDeliveryDate: pregnancy.estimatedDeliveryDate,
            registeredOn: pregnancy.registeredOn,
            month: pregnancy.pregnancyMonthAtRegistration,
          );
    final weeksToday = edd == null || pregnancy?.status != 'active'
        ? null
        : rules!.gestationalAge.completedWeeksOn(edd, DateTime.now());
    final flags = rules == null || history == null
        ? const <String>[]
        : rules.obstetricFlags(historyFields(woman, history));
    final white = theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9));

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          CurvedHeader(
            title: l10n.fileTitle,
            overlap: 40,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  child: Text(
                    woman.name.trim().isEmpty ? '?' : woman.name.trim().characters.first.toUpperCase(),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.2),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        woman.name,
                        style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                      Text(woman.patientCode, textDirection: TextDirection.ltr, style: white),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      StatCell(woman.age?.toString() ?? '–', l10n.fileStatAge),
                      StatCell(weeksToday == null ? '–' : '$weeksToday', l10n.fileStatWeeks),
                      StatCell('${_visits.length}', l10n.fileStatVisits),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(alignment: AlignmentDirectional.centerStart, child: SyncStatusChip(file.syncStatus)),
                if (pregnancy != null && pregnancy.status == 'active') ...[
                  gap,
                  LargeButton(label: l10n.fileNewVisitButton, icon: Icons.add, onPressed: () => _newVisit(file, edd: edd)),
                ],
                if (file.pregnancy?.status != 'active' &&
                    widget.services.session.user?.patientCodePrefix != null &&
                    woman.areaId == widget.services.session.user?.areaId) ...[
                  gap,
                  LargeButton(label: l10n.regLaterPregnancy, icon: Icons.add, onPressed: () => _newPregnancy(file)),
                ],
                if (file.pregnancies.length > 1) ...[
                  gap,
                  DropdownField<String>(
                    label: l10n.filePregnancyHistory,
                    value: pregnancy?.id,
                    options: [
                      for (final option in file.pregnancies)
                        DropdownOption(
                          option.id,
                          '${_formatDate(dateFormat, option.registeredOn)} · '
                          '${option.status == 'active' ? l10n.fileStatusActive : l10n.fileStatusClosed}',
                        ),
                    ],
                    onChanged: (id) {
                      _selectedPregnancyId = id;
                      _load();
                    },
                  ),
                ],
                if (pregnancy != null) ...[
                  gap,
                  LargeButton(
                    label: l10n.journeyButton,
                    icon: Icons.timeline,
                    secondary: true,
                    onPressed: () => _openJourney(pregnancy),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.journeyButtonHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                  gap,
                  SectionCard(
                    title: l10n.fileVisitsSection,
                    icon: Icons.event_note_outlined,
                    children: [
                      if (_visits.isEmpty)
                        EmptyNote(text: l10n.fileNoVisits, icon: Icons.event_busy_outlined)
                      else
                        for (final visit in _visits)
                          _VisitCard(
                            visit,
                            onRisk: visit.risk == null ? null : () => _openRisk(file, visit),
                          ),
                    ],
                  ),
                ],
                if (_referrals.isNotEmpty) ...[
                  gap,
                  SectionCard(
                    title: l10n.referralSection,
                    icon: Icons.local_hospital,
                    children: [
                      for (final referral in _referrals)
                        ReferralCard(
                          referral: referral,
                          hospital: _hospitals.where((h) => h.id == referral.hospitalId).firstOrNull?.name,
                          onOutcome: () => _openOutcome(file, referral),
                        ),
                    ],
                  ),
                ],
                if (history != null && rules != null) ...[
                  gap,
                  SectionCard(
                    title: l10n.fileRiskFactors,
                    icon: Icons.flag_outlined,
                    children: [
                      if (flags.isEmpty)
                        Text(l10n.fileNoRiskFactors, style: theme.textTheme.bodyLarge)
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final flag in flags)
                              StatusPill(
                                label: obstetricFlagText(l10n, flag),
                                icon: Icons.flag,
                                foreground: AppColors.statusPending,
                                background: AppColors.statusPendingBackground,
                              ),
                          ],
                        ),
                      Text(
                        rules.status == 'pending clinical review'
                            ? l10n.fileRiskFactorsPending(rules.version)
                            : l10n.fileRiskFactorsSigned(rules.version),
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                      ),
                    ],
                  ),
                ],
                gap,
                SectionCard(
                  title: l10n.regWomanSection,
                  icon: Icons.person_outline,
                  children: [
                    InfoRow(l10n.regAge, woman.age?.toString(), ltr: true),
                    InfoRow(l10n.regHusbandName, woman.husbandName),
                    InfoRow(l10n.regContactNumber, woman.contactNumber, ltr: true),
                  ],
                ),
                gap,
                SectionCard(
                  title: l10n.regHomeSection,
                  icon: Icons.home_outlined,
                  children: [
                    InfoRow(l10n.regHouseholdNumber, household?.householdNumber, ltr: true),
                    InfoRow(l10n.regVillage, household?.village),
                    InfoRow(l10n.regAddress, household?.address),
                    if (household?.latitude != null && household?.longitude != null)
                      InfoRow(
                        l10n.gpsLabel,
                        '${household!.latitude!.toStringAsFixed(6)}, ${household.longitude!.toStringAsFixed(6)}',
                        ltr: true,
                      )
                    else if (household != null)
                      GpsCapture(location: widget.services.location, onCaptured: (fix) => _saveLocation(fix, l10n)),
                  ],
                ),
                if (pregnancy != null) ...[
                  gap,
                  SectionCard(
                    title: l10n.regPregnancySection,
                    icon: Icons.pregnant_woman,
                    children: [
                      InfoRow(l10n.fileRegisteredOn, _formatDate(dateFormat, pregnancy.registeredOn)),
                      InfoRow(l10n.fileMonthAtRegistration, '${pregnancy.pregnancyMonthAtRegistration}', ltr: true),
                      if (edd != null)
                        InfoRow(
                          l10n.fileEdd,
                          '${dateFormat.format(edd)} · ${switch (pregnancy.eddBasis) {
                            'lmp' => l10n.fileEddFromLmp(_formatDate(dateFormat, pregnancy.lmpDate!)),
                            'edd' => l10n.fileEddFromCard,
                            _ => l10n.fileEddFromMonth,
                          }}',
                        ),
                      InfoRow(
                        l10n.fileStatus,
                        pregnancy.status == 'active' ? l10n.fileStatusActive : l10n.fileStatusClosed,
                      ),
                    ],
                  ),
                ],
                if (history != null) ...[
                  gap,
                  SectionCard(
                    title: l10n.regHistorySection,
                    icon: Icons.history_outlined,
                    children: [
                      InfoRow(l10n.regPreviousPregnancies, '${history.previousPregnancies}', ltr: true),
                      InfoRow(l10n.regPreviousCSections, '${history.previousCSections}', ltr: true),
                      InfoRow(l10n.regStillbirths, '${history.stillbirths}', ltr: true),
                      InfoRow(l10n.regKnownConditions, history.knownConditions),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateFormat format, String date) {
    final parsed = DateTime.tryParse(date);
    return parsed == null ? date : format.format(parsed);
  }
}

/// One visit: when it was, its readings, the signs recorded and its sync state.
class _VisitCard extends StatelessWidget {
  const _VisitCard(this.summary, {this.onRisk});

  final VisitSummary summary;

  /// Opens the risk result; null when the visit has none.
  final VoidCallback? onRisk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = summary.visit;
    final locale = Localizations.localeOf(context).toLanguageTag();

    String number(double value) => value == value.roundToDouble() ? '${value.toInt()}' : '$value';
    final readings = [
      if (v.systolicBpMmhg != null && v.diastolicBpMmhg != null)
        (Icons.favorite_border, l10n.visitBloodPressure, '${v.systolicBpMmhg}/${v.diastolicBpMmhg} ${l10n.unitMmHg}'),
      if (v.weightKg != null) (Icons.monitor_weight_outlined, l10n.fieldWeight, '${number(v.weightKg!)} ${l10n.unitKg}'),
      if (v.temperatureC != null)
        (Icons.thermostat, l10n.fieldTemperature, '${number(v.temperatureC!)} ${l10n.unitCelsius}'),
      if (v.pulseBpm != null) (Icons.monitor_heart_outlined, l10n.fieldPulse, '${v.pulseBpm} ${l10n.unitPerMinute}'),
      if (v.bloodSugarValue != null)
        (
          Icons.water_drop_outlined,
          l10n.fieldBloodSugar,
          [
            '${number(v.bloodSugarValue!)} ${v.bloodSugarUnit == 'mg_dl' ? l10n.unitMgDl : l10n.unitMmolL}',
            if (v.bloodSugarSource == 'lab_report') l10n.sugarSourceLab,
            if (v.bloodSugarSource == 'glucometer') l10n.sugarSourceGlucometer,
            ?v.bloodSugarMeasuredOn,
          ].join(' · '),
        ),
    ];
    final signs = [
      if (v.fetalMovement case final movement?)
        '${l10n.fieldFetalMovement}: ${switch (movement) {
          'reduced' => l10n.fetalMovementReduced,
          'absent' => l10n.fetalMovementAbsent,
          _ => l10n.fetalMovementNormal,
        }}',
      if (v.swelling) l10n.fieldSwelling,
      if (v.bleeding) l10n.fieldBleeding,
      if (v.fever) l10n.fieldFever,
      if (v.urineSymptoms) l10n.fieldUrineSymptoms,
      if (v.anaemiaSigns != 'none')
        '${l10n.fieldAnaemia}: ${v.anaemiaSigns == 'severe' ? l10n.anaemiaSevere : l10n.anaemiaPresent}',
    ];
    // The danger signs answered "yes" (M3 FE-1).
    final danger = [
      for (final (sign, answer) in [
        ('convulsions', v.convulsions),
        ('severeHeadache', v.severeHeadache),
        ('blurredVision', v.blurredVision),
        ('severeAbdominalPain', v.severeAbdominalPain),
        ('fastBreathing', v.fastBreathing),
        ('feverWithWeakness', v.feverWithWeakness),
      ])
        if (answer == true) dangerSignLabel(l10n, sign).$1,
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: danger.isEmpty ? AppColors.border : AppColors.statusProblem, width: danger.isEmpty ? 1 : 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                // The phone's clock, shown as it is; never used to order visits (LI-7).
                Text(
                  DateFormat.yMMMMd(locale).add_Hm().format(v.visitedAt.toLocal()),
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                SyncStatusChip(summary.syncStatus),
              ],
            ),
            const SizedBox(height: 8),
            // Each reading with its icon; the unit tells which one it is.
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final (icon, label, value) in readings) _Reading(icon: icon, label: label, value: value)],
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.visitSigns}: ${signs.isEmpty ? l10n.visitNoSigns : signs.join(l10n.listSeparator)}',
              style: theme.textTheme.bodyMedium,
            ),
            if (danger.isNotEmpty) ...[
              const SizedBox(height: 8),
              NoticeCard(
                text: '${l10n.visitStepDanger}: ${danger.join(l10n.listSeparator)}',
                tone: NoticeTone.problem,
              ),
            ],
            if (summary.risk case final risk?) ...[
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  RiskChip(level: risk.level),
                  TextButton(
                    onPressed: onRisk,
                    style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                    child: Text(l10n.riskSeeResult),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One reading of a visit as a small white chip: its icon and value, with the
/// reading's name for screen readers.
class _Reading extends StatelessWidget {
  const _Reading({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  value,
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
