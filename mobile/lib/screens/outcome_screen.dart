// M6 FE-4: how the pregnancy ended, and the closing of her file. A live birth
// makes one child record per baby; a stillbirth or miscarriage, told apart by the
// boundary in the Clinical Rules Table, makes none; a maternal death goes to the
// supervisor for review.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../clinical/clinical_rules.dart';
import '../clinical/pregnancy_rules.dart';
import '../data/app_database.dart';
import '../data/journey_repository.dart';
import '../data/polio_models.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import '../widgets/form_fields.dart';
import '../widgets/large_button.dart';
import '../widgets/sync_feedback.dart';

String outcomeTypeText(AppLocalizations l10n, OutcomeType type) => switch (type) {
  OutcomeType.liveBirth => l10n.outcomeLiveBirth,
  OutcomeType.stillbirth => l10n.outcomeStillbirth,
  OutcomeType.miscarriage => l10n.outcomeMiscarriage,
  OutcomeType.maternalDeath => l10n.outcomeMaternalDeath,
  OutcomeType.movedOut => l10n.outcomeMovedOut,
  OutcomeType.lostToFollowUp => l10n.outcomeLost,
};

String birthPlaceText(AppLocalizations l10n, BirthPlace place) => switch (place) {
  BirthPlace.home => l10n.outcomePlaceHome,
  BirthPlace.facility => l10n.outcomePlaceFacility,
  BirthPlace.other => l10n.referralOutcomeOther,
};

/// The answers offered: a loss is one answer, which the weeks turn into a
/// stillbirth or a miscarriage.
enum _Answer { liveBirth, loss, maternalDeath, movedOut, lost }

class _BabyFields {
  final name = TextEditingController();
  final weight = TextEditingController();
  ChildSex? sex;

  void dispose() {
    name.dispose();
    weight.dispose();
  }
}

class OutcomeScreen extends StatefulWidget {
  const OutcomeScreen({
    super.key,
    required this.services,
    required this.woman,
    required this.pregnancy,
    required this.rules,
    required this.edd,
  });

  final AppServices services;
  final LocalWoman woman;
  final LocalPregnancy pregnancy;
  final ClinicalRules rules;
  final DateTime edd;

  @override
  State<OutcomeScreen> createState() => _OutcomeScreenState();
}

class _OutcomeScreenState extends State<OutcomeScreen> {
  static const int _mostBabies = 4;

  final _form = GlobalKey<FormState>();
  _Answer? _answer;
  DateTime? _on;
  BirthPlace? _place;
  final List<_BabyFields> _babies = [_BabyFields()];
  bool _missing = false;
  bool _saving = false;

  JourneyRepository get _journeys => widget.services.data.journeys;

  int? get _weeks => _on == null ? null : widget.rules.gestationalAge.completedWeeksOn(widget.edd, _on!);

  OutcomeType? get _type => switch (_answer) {
    null => null,
    _Answer.liveBirth => OutcomeType.liveBirth,
    _Answer.loss => _weeks == null
        ? null
        : _weeks! >= widget.rules.pregnancy.stillbirthFromWeeks
        ? OutcomeType.stillbirth
        : OutcomeType.miscarriage,
    _Answer.maternalDeath => OutcomeType.maternalDeath,
    _Answer.movedOut => OutcomeType.movedOut,
    _Answer.lost => OutcomeType.lostToFollowUp,
  };

  bool get _needsPlace => _answer != null && _answer != _Answer.movedOut && _answer != _Answer.lost;

  @override
  void dispose() {
    for (final baby in _babies) {
      baby.dispose();
    }
    super.dispose();
  }

  String _dateText(DateTime day) => DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag()).format(day);

  Future<void> _pickDate() async {
    final today = _journeys.today;
    final registered = calendarDay(DateTime.parse(widget.pregnancy.registeredOn));
    final picked = await showDatePicker(
      context: context,
      initialDate: _on ?? today,
      firstDate: registered.isAfter(today) ? today : registered,
      lastDate: today,
    );
    if (picked != null && mounted) setState(() => _on = calendarDay(picked));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final type = _type;
    final valid = _form.currentState!.validate();
    final incomplete = type == null ||
        _on == null ||
        (_needsPlace && _place == null) ||
        (type == OutcomeType.liveBirth && _babies.any((b) => b.sex == null));
    setState(() => _missing = incomplete);
    if (incomplete || !valid) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.outcomeConfirmTitle),
        content: SingleChildScrollView(
          child: Text('${outcomeTypeText(l10n, type)} · ${_dateText(_on!)}\n\n${l10n.outcomeConfirmText}'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.actionCancel)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.outcomeSave)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await _journeys.recordOutcome(
        widget.pregnancy,
        type: type,
        on: _on!,
        place: _place,
        weeks: _weeks!.clamp(1, 45),
        babies: [
          if (type == OutcomeType.liveBirth)
            for (final (i, baby) in _babies.indexed)
              (
                name: baby.name.text.trim().isNotEmpty ? baby.name.text : _defaultName(l10n, i),
                sex: baby.sex!,
                birthWeightKg: double.tryParse(baby.weight.text),
              ),
        ],
        woman: widget.woman,
        rules: widget.rules,
        by: widget.services.session.user!,
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.journeySaveFailed)));
      setState(() => _saving = false);
      return;
    }
    if (!mounted) return;
    SyncFeedback.showQueuedSave(context);
    Navigator.of(context).pop(true);
  }

  String _defaultName(AppLocalizations l10n, int index) => _babies.length == 1
      ? l10n.outcomeBabyOf(widget.woman.name)
      : l10n.outcomeBabyNumberOf(index + 1, widget.woman.name);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: 12);
    final type = _type;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        body: Form(
          key: _form,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              CurvedHeader(title: l10n.outcomeTitle, subtitle: '${widget.woman.name} · ${widget.woman.patientCode}'),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionCard(
                      title: l10n.outcomeTypeQuestion,
                      isRequired: true,
                      spacing: 0,
                      children: [
                        RadioGroup<_Answer>(
                          groupValue: _answer,
                          onChanged: (answer) => setState(() => _answer = answer),
                          child: Column(
                            children: [
                              for (final (answer, text) in [
                                (_Answer.liveBirth, l10n.outcomeLiveBirth),
                                (_Answer.loss, l10n.outcomeLoss),
                                (_Answer.maternalDeath, l10n.outcomeMaternalDeath),
                                (_Answer.movedOut, l10n.outcomeMovedOut),
                                (_Answer.lost, l10n.outcomeLost),
                              ])
                                RadioListTile<_Answer>(value: answer, title: Text(text)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    gap,
                    SectionCard(
                      title: l10n.outcomeDate,
                      isRequired: true,
                      icon: Icons.event_outlined,
                      children: [
                        LargeButton(
                          label: _on == null ? l10n.referralPickDate : _dateText(_on!),
                          icon: Icons.calendar_today_outlined,
                          secondary: true,
                          onPressed: _pickDate,
                        ),
                        if (_weeks case final weeks?) Text(l10n.visitGestationWeeks(weeks)),
                        if (_answer == _Answer.loss && type != null)
                          NoticeCard(
                            title: outcomeTypeText(l10n, type),
                            text: l10n.outcomeLossRule(widget.rules.pregnancy.stillbirthFromWeeks),
                          ),
                      ],
                    ),
                    if (_answer == _Answer.maternalDeath) ...[
                      gap,
                      NoticeCard(text: l10n.outcomeNeedsReview, tone: NoticeTone.attention),
                    ],
                    if (_needsPlace) ...[
                      gap,
                      SectionCard(
                        title: l10n.outcomePlace,
                        isRequired: true,
                        spacing: 0,
                        children: [
                          RadioGroup<BirthPlace>(
                            groupValue: _place,
                            onChanged: (place) => setState(() => _place = place),
                            child: Column(
                              children: [
                                for (final place in BirthPlace.values)
                                  RadioListTile<BirthPlace>(value: place, title: Text(birthPlaceText(l10n, place))),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_answer == _Answer.liveBirth) ...[
                      for (final (i, baby) in _babies.indexed) ...[
                        gap,
                        SectionCard(
                          key: ObjectKey(baby),
                          title: _babies.length == 1 ? l10n.outcomeBaby : l10n.outcomeBabyNumber(i + 1),
                          icon: Icons.child_care_outlined,
                          children: [
                            FieldLabelText(l10n.polioChildSex, isRequired: true),
                            SegmentedButton<ChildSex>(
                              emptySelectionAllowed: true,
                              segments: [
                                ButtonSegment(value: ChildSex.female, label: Text(l10n.polioFemale)),
                                ButtonSegment(value: ChildSex.male, label: Text(l10n.polioMale)),
                              ],
                              selected: {?baby.sex},
                              onSelectionChanged: (choice) => setState(() => baby.sex = choice.firstOrNull),
                            ),
                            VitalField(
                              label: l10n.outcomeBirthWeight,
                              unit: l10n.unitKg,
                              controller: baby.weight,
                              decimals: 2,
                              optional: true,
                              validator: (text) {
                                if ((text ?? '').isEmpty) return null;
                                final weight = double.tryParse(text!);
                                final (min, max) = widget.rules.pregnancy.birthWeightKg;
                                return weight == null || weight < min || weight > max
                                    ? l10n.visitErrorNotPossible('$min', '$max')
                                    : null;
                              },
                            ),
                            AppTextField(label: l10n.outcomeBabyName, controller: baby.name, maxLength: 200),
                            Text(l10n.outcomeBabyNameHint, style: Theme.of(context).textTheme.bodySmall),
                            if (_babies.length > 1)
                              TextButton.icon(
                                onPressed: () => setState(() {
                                  _babies.remove(baby);
                                  WidgetsBinding.instance.addPostFrameCallback((_) => baby.dispose());
                                }),
                                icon: const Icon(Icons.remove_circle_outline),
                                label: Text(l10n.outcomeRemoveBaby),
                              ),
                          ],
                        ),
                      ],
                      if (_babies.length < _mostBabies) ...[
                        gap,
                        LargeButton(
                          label: l10n.outcomeAddBaby,
                          icon: Icons.add,
                          secondary: true,
                          onPressed: () => setState(() => _babies.add(_BabyFields())),
                        ),
                      ],
                    ],
                    const SizedBox(height: 16),
                    if (_missing) ...[
                      Semantics(liveRegion: true, child: NoticeCard(text: l10n.outcomeMissing, tone: NoticeTone.problem)),
                      gap,
                    ],
                    Text(l10n.outcomeClosesFile, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedText)),
                    const SizedBox(height: 8),
                    LargeButton(label: l10n.outcomeSave, icon: Icons.check, onPressed: _saving ? null : _save),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
