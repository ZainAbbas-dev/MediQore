// M6 FE-1, FE-3: the pregnancy journey of one woman (Mockup 6), fully offline:
// the ANC contacts and TT doses, iron and folic acid, her health reports with
// the haemoglobin value, the vital trends and the compliance score. The PDF
// progress report comes from the server and needs a synced file and a network.
// The outcome (M6 FE-4) and a report scan (M6 FE-2) start here.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../clinical/clinical_rules.dart';
import '../clinical/pregnancy_rules.dart';
import '../data/app_database.dart';
import '../data/journey_repository.dart';
import '../data/patient_repository.dart';
import '../l10n/app_localizations.dart';
import '../sync/sync_api.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import '../widgets/large_button.dart';
import '../widgets/sync_feedback.dart';
import '../widgets/trend_chart.dart';
import 'child_death.dart';
import 'outcome_screen.dart';
import 'report_scan_screen.dart';

/// The words, icon and colours of an ANC state.
(String, IconData, Color, Color) ancStateLook(AppLocalizations l10n, AncState state) => switch (state) {
  AncState.completed => (l10n.ancCompleted, Icons.check_circle, AppColors.statusSynced, AppColors.statusSyncedBackground),
  AncState.missed => (l10n.ancMissed, Icons.event_busy, AppColors.statusProblem, AppColors.statusProblemBackground),
  AncState.upcoming => (l10n.ancUpcoming, Icons.schedule, AppColors.statusOffline, AppColors.statusOfflineBackground),
};

String anaemiaLevelText(AppLocalizations l10n, AnaemiaLevel level) => switch (level) {
  AnaemiaLevel.none => l10n.anaemiaLevelNone,
  AnaemiaLevel.mild => l10n.anaemiaLevelMild,
  AnaemiaLevel.moderate => l10n.anaemiaLevelModerate,
  AnaemiaLevel.severe => l10n.anaemiaLevelSevere,
};

/// "Clinical Rules Table 0.4.0, pending clinical review", or only its version when signed.
String rulesNote(AppLocalizations l10n, ClinicalRules rules) =>
    rules.isPendingReview ? l10n.riskRulesPending(rules.version) : l10n.fileRiskFactorsSigned(rules.version);

/// Keeps numbers and units left to right inside Urdu text.
String ltr(Object value) => '\u2066$value\u2069';

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key, required this.services, required this.womanId, required this.pregnancyId});

  final AppServices services;
  final String womanId;
  final String pregnancyId;

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  PatientFile? _file;
  LocalPregnancy? _pregnancy;
  PregnancyJourney? _journey;
  ClinicalRules? _rules;
  int _revision = 0;
  bool _busy = false;
  String _vital = 'systolicBpMmhg';

  AppServices get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _services.autoSync.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    _services.autoSync.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final data = _services.session.data;
    if (data == null) return;
    final revision = ++_revision;
    bool isCurrent() => mounted && revision == _revision && identical(_services.session.data, data);
    try {
      await _services.updateJourneys();
      final rules = _services.clinicalRules ?? await ClinicalRules.load();
      final file = await data.patients.file(widget.womanId);
      final pregnancy = file?.pregnancies.where((p) => p.id == widget.pregnancyId).firstOrNull;
      final journey = pregnancy == null ? null : await data.journeys.of(pregnancy, rules);
      if (!isCurrent()) return;
      setState(() {
        _rules = rules;
        _file = file;
        _pregnancy = pregnancy;
        _journey = journey;
      });
    } catch (_) {
      if (isCurrent()) rethrow;
    }
  }

  String get _title => '${_file!.woman.name} · ${_file!.woman.patientCode}';

  // Runs a save, then shows the new state.
  Future<void> _save(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) SyncFeedback.showQueuedSave(context);
    } on Exception {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.journeySaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    await _load();
  }

  Future<void> _recordDose(TtDose dose) async {
    final journeys = _services.data.journeys;
    final earliest = await journeys.earliestDose(_pregnancy!, dose.number, _rules!);
    if (!mounted) return;
    final today = journeys.today;
    final l10n = AppLocalizations.of(context);
    if (earliest != null && earliest.isAfter(today)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.ttTooEarly(_date(earliest)))));
      return;
    }
    final picked = await showDatePicker(
      context: context,
      helpText: l10n.ttGivenOnQuestion(dose.number),
      initialDate: today,
      firstDate: earliest ?? today.subtract(const Duration(days: 280)),
      lastDate: today,
    );
    if (picked == null) return;
    await _save(
      () => journeys.recordDose(_pregnancy!, dose.number, picked, rules: _rules!, by: _services.session.user!),
    );
  }

  Future<void> _open(Widget screen) async {
    final saved = await Navigator.of(context).push<bool>(AppRoutes.form<bool>(screen));
    if (saved == true && mounted) await _load();
  }

  // M6 FE-3: the bilingual PDF, made by the server from the synced records.
  Future<void> _progressReport() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) => messenger.showSnackBar(SnackBar(content: Text(text)));
    setState(() => _busy = true);
    try {
      final synced = await _services.autoSync.run();
      if (synced.problem != null) return say(l10n.progressReportNeedsNetwork);
      final pdf = await _services.session.progressReport(widget.pregnancyId);
      await _services.scanner.sharePdf(pdf, 'mediqore-${_file!.woman.patientCode}.pdf');
    } on ApiException {
      say(l10n.progressReportFailed);
    } on Object catch (error) {
      if (!isNetworkError(error)) rethrow;
      say(l10n.progressReportNeedsNetwork);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _date(DateTime day) => DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag()).format(day);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final journey = _journey;
    if (journey == null) {
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CurvedHeader(title: l10n.journeyTitle),
            const Expanded(child: Center(child: CircularProgressIndicator())),
          ],
        ),
      );
    }
    final pregnancy = _pregnancy!;
    final rules = _rules!;
    final active = pregnancy.status == 'active';
    final edd = rules.gestationalAge.eddOf(
      estimatedDeliveryDate: pregnancy.estimatedDeliveryDate,
      registeredOn: pregnancy.registeredOn,
      month: pregnancy.pregnancyMonthAtRegistration,
    );
    final weeks = active ? '${rules.gestationalAge.completedWeeksOn(edd, DateTime.now())}' : '–';
    final cards = [
      if (journey.outcome != null) _outcomeCard(l10n, journey),
      _ancCard(l10n, journey, active),
      _ttCard(l10n, journey, active),
      _supplementCard(l10n, journey, active),
      _reportsCard(l10n, journey, rules, active),
      _trendCard(l10n, journey, rules),
    ];
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          CurvedHeader(title: l10n.journeyTitle, subtitle: _title),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            StatCell(weeks, l10n.fileStatWeeks),
                            StatCell('${journey.visits}', l10n.fileStatVisits),
                            StatCell(journey.compliance == null ? '–' : '${journey.compliance}%', l10n.journeyCompliance),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('${l10n.fileEdd}: ${_date(edd)}', textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
                for (final card in cards) ...[const SizedBox(height: 12), card],
                const SizedBox(height: 8),
                Text(rulesNote(l10n, rules), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedText)),
                const SizedBox(height: 16),
                LargeButton(
                  label: l10n.progressReportButton,
                  icon: Icons.picture_as_pdf_outlined,
                  secondary: true,
                  onPressed: _busy ? null : _progressReport,
                ),
                if (active) ...[
                  const SizedBox(height: 12),
                  LargeButton(
                    label: l10n.outcomeButton,
                    icon: Icons.flag_outlined,
                    secondary: true,
                    onPressed: _busy
                        ? null
                        : () => _open(
                            OutcomeScreen(services: _services, woman: _file!.woman, pregnancy: pregnancy, rules: rules, edd: edd),
                          ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _outcomeCard(AppLocalizations l10n, PregnancyJourney journey) {
    final outcome = journey.outcome!;
    return SectionCard(
      title: l10n.outcomeSection,
      icon: Icons.flag_outlined,
      children: [
        InfoRow(l10n.outcomeTypeQuestion, outcomeTypeText(l10n, outcome.type)),
        InfoRow(l10n.outcomeDate, _date(outcome.on)),
        if (outcome.place case final place?) InfoRow(l10n.outcomePlace, birthPlaceText(l10n, place)),
        if (outcome.type == OutcomeType.maternalDeath)
          NoticeCard(text: l10n.outcomeNeedsReview, tone: NoticeTone.attention),
        for (final child in journey.children)
          ChildLine(services: _services, child: child, onChanged: _load),
      ],
    );
  }

  Widget _ancCard(AppLocalizations l10n, PregnancyJourney journey, bool active) {
    final next = journey.contacts.where((c) => c.state == AncState.upcoming).firstOrNull;
    final missed = journey.contacts.where((c) => c.state == AncState.missed).length;
    return SectionCard(
      title: l10n.ancSection,
      icon: Icons.event_available_outlined,
      children: [
        if (journey.contacts.isEmpty) Text(active ? l10n.ancNoContacts : l10n.fileNotRecorded),
        if (active && missed > 0)
          NoticeCard(text: l10n.ancMissedNotice(missed), tone: NoticeTone.problem, icon: Icons.event_busy),
        for (final contact in journey.contacts)
          if (ancStateLook(l10n, contact.state) case (final text, final icon, final foreground, final background))
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 2,
              children: [
                Text('${l10n.ancWeek(contact.week)} · ${_date(contact.completedOn ?? contact.dueOn)}'),
                StatusPill(
                  label: identical(contact, next) && active ? l10n.ancNext : text,
                  icon: icon,
                  foreground: foreground,
                  background: background,
                ),
              ],
            ),
      ],
    );
  }

  Widget _ttCard(AppLocalizations l10n, PregnancyJourney journey, bool active) => SectionCard(
    title: l10n.ttSection,
    icon: Icons.vaccines_outlined,
    children: [
      if (journey.doses.isEmpty) Text(l10n.ttAllGiven),
      for (final dose in journey.doses) ...[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 2,
          children: [
            Text(
              dose.givenOn != null
                  ? '${l10n.ttDose(dose.number)} · ${_date(dose.givenOn!)}'
                  : '${l10n.ttDose(dose.number)} · ${l10n.ttDueFrom(_date(dose.dueOn!))}',
            ),
            if (dose.givenOn != null)
              StatusPill(
                label: l10n.ttGiven,
                icon: Icons.check_circle,
                foreground: AppColors.statusSynced,
                background: AppColors.statusSyncedBackground,
              )
            else
              StatusPill(
                label: l10n.ttPending,
                icon: Icons.schedule,
                foreground: AppColors.statusPending,
                background: AppColors.statusPendingBackground,
              ),
          ],
        ),
        if (dose.givenOn == null && active)
          LargeButton(
            label: l10n.ttRecordButton(dose.number),
            icon: Icons.check,
            secondary: true,
            onPressed: _busy ? null : () => _recordDose(dose),
          ),
      ],
    ],
  );

  Widget _supplementCard(AppLocalizations l10n, PregnancyJourney journey, bool active) => SectionCard(
    title: l10n.supplementSection,
    icon: Icons.medication_outlined,
    children: [
      for (final (label, percent) in [
        (l10n.supplementIron, journey.ironPercent),
        (l10n.supplementFolicAcid, journey.folicAcidPercent),
        (l10n.journeyAncAttendance, journey.ancPercent),
      ]) ...[
        InfoRow(label, percent == null ? null : '$percent%', ltr: true),
        if (percent != null)
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: AppColors.primaryLight,
            ),
          ),
      ],
      if (active)
        _SupplementQuestions(
          key: ValueKey(journey.checkedToday),
          checkedToday: journey.checkedToday,
          onSave: _busy
              ? null
              : (iron, folicAcid) => _save(
                  () => _services.data.journeys
                      .recordSupplements(_pregnancy!, iron: iron, folicAcid: folicAcid, by: _services.session.user!),
                ),
        ),
    ],
  );

  Widget _reportsCard(AppLocalizations l10n, PregnancyJourney journey, ClinicalRules rules, bool active) {
    final latest = journey.latestHaemoglobin?.values;
    return SectionCard(
      title: l10n.reportsSection,
      icon: Icons.description_outlined,
      children: [
        if (latest != null) HaemoglobinNotice(value: latest.haemoglobinGDl!, on: latest.measuredOn, rules: rules),
        if (journey.reports.isEmpty) Text(l10n.reportsNone),
        for (final report in journey.reports)
          Text('${_date(report.values.measuredOn)}\n${reportValuesText(l10n, report.values)}'),
        if (active)
          LargeButton(
            label: l10n.reportScanButton,
            icon: Icons.document_scanner_outlined,
            secondary: true,
            onPressed: _busy
                ? null
                : () => _open(ReportScanScreen(services: _services, pregnancy: _pregnancy!, title: _title, rules: rules)),
          ),
      ],
    );
  }

  Widget _trendCard(AppLocalizations l10n, PregnancyJourney journey, ClinicalRules rules) {
    final names = {
      'systolicBpMmhg': (l10n.visitBloodPressure, l10n.unitMmHg),
      'weightKg': (l10n.fieldWeight, l10n.unitKg),
      'temperatureC': (l10n.fieldTemperature, l10n.unitCelsius),
      'pulseBpm': (l10n.trendPulse, l10n.unitPerMinute),
      'bloodSugarMmolL': (l10n.fieldBloodSugar, l10n.unitMmolL),
    };
    List<String> parts(String vital) => vital == 'systolicBpMmhg' ? [vital, 'diastolicBpMmhg'] : [vital];
    final trends = {
      for (final vital in JourneyRepository.vitals)
        vital: rules.pregnancy.trend(vital, [for (final point in journey.series[vital]!) point.value]),
    };
    final rising = [
      for (final MapEntry(:key, value: (name, _)) in names.entries)
        if (parts(key).any((vital) => trends[vital]!.flagged)) name,
    ];
    final (_, unit) = names[_vital]!;
    final shown = parts(_vital);
    // One line through the readings; without two of them there is no trend.
    final enough = shown.every((vital) => journey.series[vital]!.where((p) => p.value != null).length > 1);
    String lineName(String vital) => switch (vital) {
      'systolicBpMmhg' => l10n.fieldSystolicBp,
      'diastolicBpMmhg' => l10n.fieldDiastolicBp,
      _ => names[vital]!.$1,
    };
    return SectionCard(
      title: l10n.trendSection,
      icon: Icons.insights,
      children: [
        if (rising.isNotEmpty)
          NoticeCard(text: l10n.trendRising(rising.join(l10n.listSeparator)), tone: NoticeTone.attention, icon: Icons.arrow_upward),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final MapEntry(:key, value: (name, _)) in names.entries)
              ChoiceChip(label: Text(name), selected: _vital == key, onSelected: (_) => setState(() => _vital = key)),
          ],
        ),
        if (!enough)
          EmptyNote(text: l10n.trendTooFew, icon: Icons.insights)
        else ...[
          Text(ltr(unit), style: Theme.of(context).textTheme.bodySmall),
          TrendChart(
            unit: unit,
            lines: [
              for (final vital in shown)
                TrendLine(
                  label: lineName(vital),
                  points: journey.series[vital]!,
                  threshold: rules.pregnancy.trendThreshold(vital),
                ),
            ],
          ),
          Text(
            [
              if (shown.any((vital) => rules.pregnancy.trendThreshold(vital) != null)) l10n.trendThresholdNote,
              if (shown.any((vital) => journey.series[vital]!.any((p) => p.fromReport))) l10n.trendReportNote,
              for (final vital in shown)
                if (trends[vital]!.slope case final slope?)
                  l10n.trendSlope(lineName(vital), ltr('${slope >= 0 ? '+' : '−'}${slope.abs().toStringAsFixed(1)} $unit')),
            ].join('\n'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// The two questions of a supplement check: does she take it every day?
class _SupplementQuestions extends StatefulWidget {
  const _SupplementQuestions({super.key, required this.checkedToday, required this.onSave});

  final bool checkedToday;
  final void Function(bool iron, bool folicAcid)? onSave;

  @override
  State<_SupplementQuestions> createState() => _SupplementQuestionsState();
}

class _SupplementQuestionsState extends State<_SupplementQuestions> {
  bool? _iron;
  bool? _folicAcid;
  late bool _open = !widget.checkedToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!_open) {
      return LargeButton(
        label: l10n.supplementAskAgain,
        icon: Icons.edit_outlined,
        secondary: true,
        onPressed: () => setState(() => _open = true),
      );
    }
    Widget question(String text, bool? answer, ValueChanged<bool?> onAnswer) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(text),
        const SizedBox(height: 6),
        SegmentedButton<bool>(
          emptySelectionAllowed: true,
          segments: [
            ButtonSegment(value: true, label: Text(l10n.answerYes)),
            ButtonSegment(value: false, label: Text(l10n.answerNo)),
          ],
          selected: {?answer},
          onSelectionChanged: (choice) => setState(() => onAnswer(choice.firstOrNull)),
        ),
      ],
    );
    final onSave = widget.onSave;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        question(l10n.supplementIronQuestion, _iron, (answer) => _iron = answer),
        const SizedBox(height: 10),
        question(l10n.supplementFolicAcidQuestion, _folicAcid, (answer) => _folicAcid = answer),
        const SizedBox(height: 10),
        LargeButton(
          label: l10n.supplementSave,
          icon: Icons.check,
          secondary: true,
          onPressed: onSave == null || _iron == null || _folicAcid == null ? null : () => onSave(_iron!, _folicAcid!),
        ),
      ],
    );
  }
}
