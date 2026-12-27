// M4 FE-1 to FE-4: the risk result of a visit (SRS Mockup M4, FR4.1 to FR4.8),
// shown right after the visit is saved and again from the woman's file. It
// reads the stored result, so it says the same offline and after an update.
import 'package:flutter/material.dart';

import '../app_services.dart';
import '../clinical/clinical_rules.dart';
import '../clinical/maternal_rules.dart';
import '../data/app_database.dart';
import '../data/area_contacts.dart';
import '../data/risk_repository.dart';
import '../l10n/app_localizations.dart';
import '../risk/risk_assessor.dart';
import '../risk/risk_model.dart';
import '../risk/risk_trend.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import '../widgets/emergency_call_button.dart';
import '../widgets/large_button.dart';
import '../widgets/risk_chip.dart';
import 'emergency_screen.dart';
import 'referral_screen.dart';
import '../widgets/clinical_text.dart';

String _colourName(AppLocalizations l10n, RiskLevel level) => switch (level) {
  RiskLevel.green => l10n.riskGreenName,
  RiskLevel.yellow => l10n.riskYellowName,
  RiskLevel.red => l10n.riskRedName,
};

// Dark enough for white text and for text on a white card.
Color _strongColour(RiskLevel level) => switch (level) {
  RiskLevel.green => AppColors.riskGreen,
  RiskLevel.yellow => AppColors.statusPending,
  RiskLevel.red => AppColors.riskRed,
};

class RiskResultScreen extends StatefulWidget {
  const RiskResultScreen({
    super.key,
    required this.services,
    required this.visitId,
    required this.title,
  });

  final AppServices services;
  final String visitId;

  /// The woman's name and patient ID.
  final String title;

  @override
  State<RiskResultScreen> createState() => _RiskResultScreenState();
}

class _RiskResultScreenState extends State<RiskResultScreen> {
  VisitRisk? _risk;
  RiskModel? _model;
  ClinicalRules? _rules;
  int? _age;

  /// The visit's open emergency alert and its referral, if any (M5).
  String? _alertId;
  LocalReferral? _referral;
  String? _hospital;

  @override
  void initState() {
    super.initState();
    widget.services.emergencies.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.services.emergencies.removeListener(_load);
    super.dispose();
  }

  // M5 FE-1: the pre-filled referral form (SRS FR4.8).
  Future<void> _refer() async {
    await Navigator.of(context).push(
      AppRoutes.form<bool>(ReferralScreen(services: widget.services, visitId: widget.visitId, title: widget.title)),
    );
    if (mounted) await _load();
  }

  Future<void> _openOutcome(LocalReferral referral) async {
    await Navigator.of(context).push(
      AppRoutes.form<bool>(ReferralOutcomeScreen(services: widget.services, referral: referral, title: widget.title)),
    );
    if (mounted) await _load();
  }

  Future<void> _load() async {
    final data = widget.services.session.data;
    if (data == null) return;
    bool isCurrent() => mounted && identical(widget.services.session.data, data);
    try {
      final rules = widget.services.clinicalRules ?? await ClinicalRules.load();
      final model = await widget.services.risk.model;
      final risk = await data.risks.forVisit(widget.visitId);
      final profile = risk == null ? null : await data.patients.riskProfile(risk.visit.pregnancyId);
      final alertId = await data.emergencies.openFor(widget.visitId);
      final referral = await data.referrals.forVisit(widget.visitId);
      final hospitals = (await AreaContacts.read(data.db)).hospitals;
      if (!isCurrent()) return;
      setState(() {
        _alertId = alertId;
        _referral = referral;
        _hospital = hospitals.where((h) => h.id == referral?.hospitalId).firstOrNull?.name;
        _rules = rules;
        _model = model;
        _risk = risk;
        _age = profile == null || risk == null
            ? null
            : RiskAssessor.ageOn(risk.visit.visitedAt, age: profile.age, recordedAt: profile.registeredAt);
      });
    } catch (_) {
      // Lock or sign-out can close the database during an asynchronous read.
      if (isCurrent()) rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final risk = _risk;
    final rules = _rules;
    if (risk == null || rules == null) {
      // A few milliseconds, read from the phone: no progress ring that flashes by.
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CurvedHeader(title: l10n.riskResultTitle, subtitle: widget.title),
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: AppColors.mutedText);
    final result = risk.assessment;
    final level = result.level;
    final byRules = rules.maternal.rulesSetLevel(result.modelClass, result.rules);
    final trend = riskTrend(risk.levels);
    const gap = SizedBox(height: 12);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          CurvedHeader(title: l10n.riskResultTitle, subtitle: widget.title, color: _strongColour(level), overlap: 40),
          Transform.translate(
            offset: const Offset(0, -32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        _colourName(l10n, level),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: _strongColour(level),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      RiskChip(level: level),
                      const SizedBox(height: 10),
                      Text(_source(l10n, result, byRules: byRules), textAlign: TextAlign.center),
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
                if (result.isEmergency) ...[
                  NoticeCard(text: l10n.riskEmergencyNotice, tone: NoticeTone.problem),
                  gap,
                  if (_alertId case final alertId?)
                    LargeButton(
                      label: l10n.emergencyOpenScreen,
                      icon: Icons.emergency,
                      onPressed: () => Navigator.of(context).push(
                        AppRoutes.form<void>(EmergencyScreen(services: widget.services, alertId: alertId)),
                      ),
                    )
                  else
                    EmergencyCallButton(services: widget.services),
                  gap,
                ] else if (level == RiskLevel.red) ...[
                  NoticeCard(text: l10n.riskReferNotice, tone: NoticeTone.problem),
                  gap,
                ],
                if (result.modelLevel == null) ...[
                  NoticeCard(text: l10n.riskModelUnavailable, tone: NoticeTone.attention),
                  gap,
                ],
                if (_referral case final referral?) ...[
                  SectionCard(
                    title: l10n.referralTitle,
                    icon: Icons.local_hospital,
                    children: [
                      ReferralCard(referral: referral, hospital: _hospital, onOutcome: () => _openOutcome(referral)),
                    ],
                  ),
                  gap,
                ] else if (level == RiskLevel.red) ...[
                  LargeButton(label: l10n.riskReferButton, icon: Icons.local_hospital, onPressed: _refer),
                  gap,
                ],
                if (byRules || result.explanationKey != null) ...[
                  SectionCard(
                    title: l10n.riskReason,
                    icon: Icons.help_outline,
                    children: byRules
                        ? [for (final id in _decidingRules(rules, result)) _Reason(dangerRuleText(l10n, id), level)]
                        : [
                            for (final phrase in _phrases(l10n, risk)) _Reason(phrase, level),
                            Text(l10n.riskReasonNote, style: muted),
                          ],
                  ),
                  gap,
                ],
                SectionCard(
                  title: l10n.riskTrendTitle,
                  icon: Icons.trending_up,
                  children: [
                    if (trend == null) Text(l10n.riskTrendFirst) else _TrendRow(levels: risk.levels, trend: trend),
                  ],
                ),
                if (trend == RiskTrend.increasing) ...[
                  gap,
                  NoticeCard(text: l10n.riskTrendWarning, tone: NoticeTone.attention, icon: Icons.trending_up),
                ],
                if (risk.flags.isNotEmpty) ...[
                  gap,
                  SectionCard(
                    title: l10n.riskFlagsTitle,
                    icon: Icons.flag_outlined,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final flag in risk.flags)
                            StatusPill(
                              label: riskFlagText(l10n, flag),
                              icon: Icons.flag,
                              foreground: AppColors.statusPending,
                              background: AppColors.statusPendingBackground,
                            ),
                        ],
                      ),
                      Text(l10n.riskFlagsNote, style: muted),
                    ],
                  ),
                ],
                gap,
                InfoPanel(text: l10n.riskDecisionNote, icon: Icons.medical_information_outlined),
                gap,
                if (result.modelVersion case final version?)
                  Text(
                    l10n.riskModelVersion(
                      result.inputSet == InputSet.six.id ? l10n.riskSixInputs : l10n.riskFiveInputs,
                      '\u2066$version\u2069',
                    ),
                    style: muted,
                  ),
                // The status of the version that made this result. An older
                // version was never signed, or its status is no longer known.
                Text(
                  result.rulesVersion == rules.version && !rules.isPendingReview
                      ? l10n.riskRulesSigned('\u2066${result.rulesVersion}\u2069')
                      : l10n.riskRulesPending('\u2066${result.rulesVersion}\u2069'),
                  style: muted,
                ),
                const SizedBox(height: 16),
                LargeButton(
                  label: l10n.riskBackToFile,
                  secondary: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _source(AppLocalizations l10n, LocalRiskAssessment result, {required bool byRules}) {
    if (byRules) return l10n.riskSourceRule;
    if (result.modelLevel == null) return l10n.riskNoDangerSign;
    return result.rules == RuleResult.none ? '${l10n.riskSourceModel} · ${l10n.riskNoDangerSign}' : l10n.riskSourceModel;
  }

  // In an Emergency, the rules that made it one; raised BP on its own did not.
  List<String> _decidingRules(ClinicalRules rules, LocalRiskAssessment result) {
    final ids = result.triggeredRuleIds;
    final emergencies = [for (final id in ids) if (rules.maternal.isEmergencyRule(id)) id];
    return result.isEmergency && emergencies.isNotEmpty ? emergencies : ids;
  }

  // The stored phrase, with the visit's readings (M4 FE-2).
  List<String> _phrases(AppLocalizations l10n, VisitRisk risk) {
    final explanations = _model?.explanations;
    final key = risk.assessment.explanationKey;
    if (explanations == null || key == null) return const [];
    final language = Localizations.localeOf(context).languageCode;
    final phrase = explanations.phrase(key, language);
    return [if (phrase != null) _withReadings(l10n, phrase, risk.visit)];
  }

  // The visit's own readings, in the units they were recorded in.
  String _withReadings(AppLocalizations l10n, String phrase, LocalVisit visit) {
    String number(num? value) =>
        value == null ? '–' : (value == value.roundToDouble() ? '${value.toInt()}' : '$value');
    final glucoseUnit = visit.bloodSugarUnit == 'mg_dl' ? l10n.unitMgDl : l10n.unitMmolL;
    final readings = {
      '{bp}': '${number(visit.systolicBpMmhg)}/${number(visit.diastolicBpMmhg)}',
      '{age}': number(_age),
      '{pulse}': number(visit.pulseBpm),
      '{temperature}': '${number(visit.temperatureC)} ${l10n.unitCelsius}',
      '{glucose}': '${number(visit.bloodSugarValue)} $glucoseUnit',
    };
    var text = phrase;
    for (final MapEntry(:key, :value) in readings.entries) {
      text = text.replaceAll(key, '\u2066$value\u2069');
    }
    return text;
  }
}

/// One line of the explanation.
class _Reason extends StatelessWidget {
  const _Reason(this.text, this.level);

  final String text;
  final RiskLevel level;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        level == RiskLevel.green ? Icons.check_circle_outline : Icons.warning_amber_rounded,
        color: _strongColour(level),
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
    ],
  );
}

/// The levels of the recent visits in reading order, the latest last, and the trend.
class _TrendRow extends StatelessWidget {
  const _TrendRow({required this.levels, required this.trend});

  final List<RiskLevel> levels;
  final RiskTrend trend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recent = levels.length > riskTrendVisits ? levels.sublist(levels.length - riskTrendVisits) : levels;
    final (text, icon, colour) = switch (trend) {
      RiskTrend.increasing => (l10n.riskTrendIncreasing, Icons.trending_up, AppColors.statusProblem),
      RiskTrend.stable => (l10n.riskTrendStable, Icons.trending_flat, AppColors.mutedText),
      RiskTrend.improving => (l10n.riskTrendImproving, Icons.trending_down, AppColors.statusSynced),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (index, level) in recent.indexed) ...[
              // Icons that point the way the language reads.
              if (index > 0)
                const Icon(Icons.arrow_forward, size: 18, color: AppColors.mutedText),
              StatusPill(
                label: _colourName(l10n, level),
                icon: Icons.circle,
                foreground: _strongColour(level),
                background: switch (level) {
                  RiskLevel.green => AppColors.statusSyncedBackground,
                  RiskLevel.yellow => AppColors.statusPendingBackground,
                  RiskLevel.red => AppColors.statusProblemBackground,
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(icon, color: colour),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colour, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
