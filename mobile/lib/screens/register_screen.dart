// M2 FE-1, FE-2, FE-3: registration of a pregnant woman, a four-step wizard
// (final design screens 8–11): the woman, the pregnancy (the LMP date, a known
// EDD or the month, giving the estimated delivery date), the home with its GPS
// position, and the earlier pregnancies. Each step is checked before the next;
// the last step saves everything on the phone in one transaction. No internet
// is needed. A woman is registered only once: a likely second registration is
// pointed out before it is made.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../clinical/clinical_rules.dart';
import '../clinical/gestational_age.dart';
import '../data/app_database.dart';
import '../data/patient_repository.dart';
import '../data/registration_draft.dart';
import '../l10n/app_localizations.dart';
import '../location/location_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../widgets/app_cards.dart';
import '../widgets/form_fields.dart';
import '../widgets/gps_capture.dart';
import '../widgets/offline_status_bar.dart';
import '../widgets/step_scaffold.dart';
import '../widgets/sync_feedback.dart';
import 'patient_file_screen.dart';
import 'registration_saved_screen.dart';

/// A mobile number as LHWs write it: 03001234567, or +923001234567. Spaces and
/// dashes are allowed while typing and removed before saving.
final RegExp _mobileNumber = RegExp(r'^(03\d{9}|\+923\d{9})$');

String _withoutSpaces(String text) => text.replaceAll(RegExp(r'[\s-]'), '');

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.services, this.existing}) : _draft = null;

  const RegisterScreen._resume(this._draft, {required this.services}) : existing = null;

  final AppServices services;
  final PatientFile? existing;
  final RegistrationDraft? _draft;

  static Future<void> openNew(BuildContext context, AppServices services) async {
    final session = services.session;
    final data = session.data;
    if (data == null) return;
    final areaId = session.user?.areaId;
    final draft = data.registrationDraft;
    var screen = RegisterScreen(services: services);
    bool sameSession() => identical(session.data, data) && session.user?.areaId == areaId;

    if (draft != null && draft.areaId == areaId) {
      final l10n = AppLocalizations.of(context);
      final resume = await showDialog<bool>(
        context: context,
        builder: (dialog) {
          final choiceStyle = FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            textStyle: Theme.of(dialog).textTheme.labelLarge,
          );
          return AlertDialog(
            scrollable: true,
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            title: Text(l10n.regDraftTitle),
            content: Text(l10n.regDraftStep(draft.step + 1)),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            actions: [
              IntrinsicHeight(
                child: Row(
                  textDirection: TextDirection.ltr,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(dialog).pop(true),
                        style: choiceStyle,
                        child: Text(l10n.regDraftResume, textAlign: TextAlign.center),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(dialog).pop(false),
                        style: choiceStyle,
                        child: Text(l10n.regTitle, textAlign: TextAlign.center),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
      if (resume == null || !context.mounted || !sameSession()) return;
      if (resume) {
        screen = RegisterScreen._resume(draft, services: services);
      } else {
        final discard = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            title: Text(l10n.regDraftDiscardTitle),
            actions: [
              TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(l10n.actionCancel)),
              FilledButton(onPressed: () => Navigator.of(dialog).pop(true), child: Text(l10n.regDraftDiscard)),
            ],
          ),
        );
        if (discard != true) return;
      }
    }
    if (!context.mounted || !sameSession()) return;
    data.registrationDraft = null;
    await Navigator.of(context).push(AppRoutes.form<void>(screen));
  }

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _forms = List.generate(4, (_) => GlobalKey<FormState>());
  late final List<int> _stepOrder;
  late int _step;
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _husbandName = TextEditingController();
  final _contact = TextEditingController();
  final _village = TextEditingController();
  final _address = TextEditingController();
  final _householdNumber = TextEditingController();
  final _conditions = TextEditingController();
  int _previous = 0;
  int _cSections = 0;
  int _stillbirths = 0;

  int? _month;
  EddBasis _basis = EddBasis.month;

  /// The LMP date or the known EDD, by [_basis].
  DateTime? _knownDate;
  bool _dateMissing = false;
  ClinicalRules? _rules;
  bool _sameHome = false;
  String? _homeOf;
  List<LocalHousehold> _households = const [];
  String? _previewCode;
  bool _codeChanged = false;
  LocationFix? _fix;
  bool _saving = false;
  bool _monthMissing = false;
  bool _completed = false;
  late final _sessionData = widget.services.session.data;
  late final _areaId = widget.services.session.user?.areaId;

  List<TextEditingController> get _textFields => [
    _name, _age, _husbandName, _contact, _village, _address, _householdNumber, _conditions,
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _stepOrder = existing == null ? const [0, 1, 2, 3] : const [1, 3];
    final draft = widget._draft;
    _step = draft?.step ?? _stepOrder.first;
    if (draft != null) {
      for (final (index, controller) in _textFields.indexed) {
        controller.text = draft.text[index];
      }
      _previous = draft.previous;
      _cSections = draft.cSections;
      _stillbirths = draft.stillbirths;
      _month = draft.month;
      _basis = draft.basis;
      _knownDate = draft.knownDate;
      _sameHome = draft.sameHome;
      _homeOf = draft.homeOf;
      _fix = draft.fix;
      _previewCode = draft.previewCode;
    }
    final history = existing?.history;
    if (history != null) {
      _previous = history.previousPregnancies;
      _cSections = history.previousCSections;
      _stillbirths = history.stillbirths;
      _conditions.text = history.knownConditions ?? '';
    }
    if (existing == null) {
      final data = _sessionData;
      final areaId = _areaId;
      widget.services.households.all().then((homes) {
        if (!mounted || !identical(widget.services.session.data, data) || widget.services.session.user?.areaId != areaId) return;
        setState(() {
          _households = homes.where((home) => home.areaId == areaId).toList();
          if (!_households.any((home) => home.id == _homeOf)) _homeOf = null;
          if (_households.isEmpty) _sameHome = false;
        });
      });
    }
    final rules = widget.services.clinicalRules;
    if (rules != null) {
      _rules = rules;
    } else {
      ClinicalRules.load().then((rules) {
        if (mounted) setState(() => _rules = rules);
      });
    }
  }

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// The estimated delivery date from what the form has, or null (M2 FE-1).
  DateTime? get _edd {
    final gestation = _rules?.gestationalAge;
    if (gestation == null) return null;
    return switch (_basis) {
      EddBasis.month => _month == null ? null : gestation.eddFromMonth(_month!, _today()),
      EddBasis.lmp => _knownDate == null ? null : gestation.eddFromLmp(_knownDate!),
      EddBasis.edd => _knownDate,
    };
  }

  /// The pregnancy month on the registration day: chosen, or from the date.
  int? get _pregnancyMonth {
    if (_basis == EddBasis.month) return _month;
    final edd = _edd;
    return edd == null ? null : _rules!.gestationalAge.monthOn(edd, _today());
  }

  // The dates a pregnancy can have at registration (Clinical Rules Table, gestational_age).
  Future<void> _pickDate() async {
    final gestation = _rules!.gestationalAge;
    final today = _today();
    final (minWeeks, maxWeeks) = gestation.registrationWeeks;
    // LMP: between the longest and the shortest pregnancy ago; EDD: the same window ahead.
    final first = _basis == EddBasis.lmp
        ? today.subtract(Duration(days: (maxWeeks * 7).floor()))
        : today.add(Duration(days: ((gestation.fullTermWeeks - maxWeeks) * 7).ceil()));
    final last = _basis == EddBasis.lmp
        ? today.subtract(Duration(days: (minWeeks * 7).ceil()))
        : today.add(Duration(days: ((gestation.fullTermWeeks - minWeeks) * 7).floor()));
    final initial = _knownDate ?? (_basis == EddBasis.lmp ? last : first.add(last.difference(first) ~/ 2));
    final picked = await showDatePicker(context: context, initialDate: initial, firstDate: first, lastDate: last);
    if (picked != null && mounted) {
      setState(() {
        _knownDate = picked;
        _dateMissing = false;
      });
    }
  }

  // A woman is registered only once (M2 FE-1): before a second registration of
  // the same name and age, offer her file. Returns whether to go on.
  Future<bool> _notAlreadyRegistered() async {
    final age = int.parse(_age.text);
    final same = await widget.services.patients.sameWoman(
      name: _name.text,
      age: age,
      areaId: widget.services.session.user?.areaId,
    );
    if (same.isEmpty || !mounted) return true;
    final l10n = AppLocalizations.of(context);
    final woman = same.first.woman;
    final choice = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.regDuplicateTitle),
        content: Text(l10n.regDuplicateText(woman.name, '\u2066${woman.patientCode}\u2069', age)),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.regDuplicateContinue),
          ),
          FilledButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.regDuplicateOpen)),
        ],
      ),
    );
    if (choice == false && mounted) {
      _completed = true;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => PatientFileScreen(services: widget.services, womanId: woman.id)),
      );
    }
    return choice ?? false;
  }

  void _rememberDraft() {
    final session = widget.services.session;
    final data = _sessionData;
    if (_completed || data == null || !identical(session.data, data) || session.user?.areaId != _areaId) return;
    final text = _textFields.map((controller) => controller.text).toList();
    if (_step == 0 && text.every((value) => value.trim().isEmpty)) return;
    data.registrationDraft = (
      areaId: _areaId,
      step: _step,
      text: text,
      previous: _previous,
      cSections: _cSections,
      stillbirths: _stillbirths,
      month: _month,
      basis: _basis,
      knownDate: _knownDate,
      sameHome: _sameHome,
      homeOf: _homeOf,
      fix: _fix,
      previewCode: _previewCode,
    );
  }

  @override
  void dispose() {
    for (final c in _textFields) {
      c.dispose();
    }
    super.dispose();
  }

  String? _optional(String text) => text.trim().isEmpty ? null : text.trim();

  // Checks the current step; moves on, or saves after the last one.
  Future<void> _next() async {
    final valid = _forms[_step].currentState!.validate();
    final monthMissing = _step == 1 && _basis == EddBasis.month && _month == null;
    final dateMissing = _step == 1 && _basis != EddBasis.month && _knownDate == null;
    setState(() {
      _monthMissing = monthMissing;
      _dateMissing = dateMissing;
    });
    if (!valid || monthMissing || dateMissing || (_step == 1 && _edd == null)) return;
    if (_step == 0 && !await _notAlreadyRegistered()) return;
    if (!mounted) return;
    if (_step != _stepOrder.last) {
      final next = _stepOrder[_stepOrder.indexOf(_step) + 1];
      final user = widget.services.session.user!;
      final preview = next == _stepOrder.last
          ? widget.existing?.woman.patientCode ?? await widget.services.patients.nextPatientCode(user)
          : null;
      if (!mounted) return;
      setState(() {
        _step = next;
        _previewCode = preview;
        _codeChanged = false;
      });
    } else {
      await _save();
    }
  }

  void _back() => setState(() => _step = _stepOrder[_stepOrder.indexOf(_step) - 1]);

  Future<void> _save() async {
    setState(() => _saving = true);
    final services = widget.services;
    final existing = widget.existing;
    final householdId = _sameHome ? _homeOf : null;
    final contact = _optional(_contact.text);
    final user = services.session.user!;
    final LocalWoman woman;
    try {
      if (existing != null) {
        await services.patients.startPregnancy(
          existing.woman.id,
          PregnancyInput(
            pregnancyMonth: _pregnancyMonth!,
            estimatedDeliveryDate: _edd,
            eddBasis: _basis,
            lmpDate: _basis == EddBasis.lmp ? _knownDate : null,
            reportedEdd: _basis == EddBasis.edd ? _knownDate : null,
            previousPregnancies: _previous,
            previousCSections: _cSections,
            stillbirths: _stillbirths,
            knownConditions: _optional(_conditions.text),
          ),
          by: user,
        );
        if (mounted) {
          SyncFeedback.showQueuedSave(context);
          Navigator.of(context).pop(true);
        }
        return;
      }
      woman = await services.patients.register(
        RegistrationInput(
          name: _name.text.trim(),
          age: int.parse(_age.text),
          husbandName: _optional(_husbandName.text),
          contactNumber: contact == null ? null : _withoutSpaces(contact),
          pregnancyMonth: _pregnancyMonth!,
          estimatedDeliveryDate: _edd,
          eddBasis: _basis,
          lmpDate: _basis == EddBasis.lmp ? _knownDate : null,
          reportedEdd: _basis == EddBasis.edd ? _knownDate : null,
          householdId: householdId,
          householdNumber: householdId == null ? _optional(_householdNumber.text) : null,
          village: householdId == null ? _optional(_village.text) : null,
          address: householdId == null ? _optional(_address.text) : null,
          latitude: householdId == null ? _fix?.latitude : null,
          longitude: householdId == null ? _fix?.longitude : null,
          previousPregnancies: _previous,
          previousCSections: _cSections,
          stillbirths: _stillbirths,
          knownConditions: _optional(_conditions.text),
        ),
        by: user,
        expectedCode: _previewCode,
      );
    } on PatientCodeChanged catch (error) {
      if (mounted) {
        setState(() {
          _previewCode = error.code;
          _codeChanged = true;
        });
      }
      return;
    } on StateError {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.regSaveFailed)));
      }
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    _completed = true;
    if (!mounted) return;
    SyncFeedback.showQueuedSave(context);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RegistrationSavedScreen(services: services, woman: woman),
      ),
    );
  }

  String _householdLabel(LocalHousehold home, AppLocalizations l10n) {
    final label = [home.householdNumber, home.village, home.address]
        .whereType<String>().where((text) => text.trim().isNotEmpty).join(' · ');
    return label.isEmpty ? l10n.regUnnamedHousehold : label;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String? validateText(String? text, int limit, {bool isRequired = false}) {
      final value = (text ?? '').trim();
      if (isRequired && value.isEmpty) return l10n.regErrorRequired;
      return value.length > limit ? l10n.regErrorTooLong(limit) : null;
    }
    const gap = SizedBox(height: 16);
    final question = theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700);

    final (name, content) = switch (_step) {
      0 => (
        l10n.regWomanSection,
        <Widget>[
          Text(l10n.regWomanQuestion, style: question),
          AppTextField(label: l10n.regName, isRequired: true, controller: _name, validator: (text) => validateText(text, 200, isRequired: true), icon: Icons.person_outline),
          NumberField(
            label: l10n.regAge,
            isRequired: true,
            controller: _age,
            icon: Icons.cake_outlined,
            validator: (text) {
              final age = int.tryParse(text ?? '');
              return age == null || age < 16 || age > 60 ? l10n.regErrorAge : null;
            },
          ),
          AppTextField(label: l10n.regHusbandName, controller: _husbandName, validator: (text) => validateText(text, 200), icon: Icons.man_outlined),
          AppTextField(
            label: l10n.regContactNumber,
            controller: _contact,
            keyboardType: TextInputType.phone,
            ltr: true,
            icon: Icons.phone_outlined,
            validator: (text) {
              final value = _withoutSpaces(text ?? '');
              return value.isEmpty || _mobileNumber.hasMatch(value) ? null : l10n.regErrorContact;
            },
          ),
        ],
      ),
      1 => (
        l10n.regPregnancySection,
        <Widget>[
          Text(l10n.regDateQuestion, style: question),
          ChoiceButtons<EddBasis>(
            options: [
              (EddBasis.month, l10n.regBasisMonth),
              (EddBasis.lmp, l10n.regBasisLmp),
              (EddBasis.edd, l10n.regBasisEdd),
            ],
            selected: _basis,
            onSelected: (basis) => setState(() {
              _basis = basis;
              _knownDate = null;
              _dateMissing = false;
              _monthMissing = false;
            }),
          ),
          if (_basis == EddBasis.month) ...[
            FieldLabelText(l10n.regMonthQuestion, isRequired: true, style: theme.textTheme.titleMedium),
            _MonthGrid(
              selected: _month,
              onSelected: (month) => setState(() {
                _month = month;
                _monthMissing = false;
              }),
            ),
          ] else ...[
            Text(
              _basis == EddBasis.lmp ? l10n.regLmpHint : l10n.regEddHint,
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
            ),
            OutlinedButton.icon(
              onPressed: _rules == null ? null : _pickDate,
              icon: const Icon(Icons.event),
              label: FieldLabelText(
                _knownDate == null ? l10n.regPickDate : '\u2066${_formatDate(context, _knownDate!)}\u2069',
                isRequired: true,
              ),
            ),
          ],
          if (_edd case final edd?)
            NoticeCard(
              text: l10n.regEddResult(
                '\u2066${_formatDate(context, edd)}\u2069',
                _rules!.gestationalAge.completedWeeksOn(edd, _today()),
              ),
              tone: NoticeTone.success,
            ),
          if (_edd != null) Text(l10n.regGestationMonths(_pregnancyMonth!)),
          if (_monthMissing) NoticeCard(text: l10n.regErrorChooseMonth, tone: NoticeTone.problem),
          if (_dateMissing) NoticeCard(text: l10n.regErrorChooseDate, tone: NoticeTone.problem),
        ],
      ),
      2 => (
        l10n.regHomeSection,
        <Widget>[
          Text(l10n.regHomeQuestion, style: question),
          if (_households.isNotEmpty)
            Card(
              child: CheckboxField(
                label: l10n.regSameHome,
                value: _sameHome,
                onChanged: (same) => setState(() => _sameHome = same),
              ),
            ),
          if (_sameHome)
            DropdownField<String>(
              key: ValueKey(_households.isEmpty),
              label: l10n.regChooseHousehold,
              isRequired: true,
              value: _households.any((home) => home.id == _homeOf) ? _homeOf : null,
              options: [
                for (final home in _households)
                  DropdownOption(home.id, _householdLabel(home, l10n)),
              ],
              onChanged: (id) => setState(() => _homeOf = id),
              validator: (id) => id == null ? l10n.regErrorChooseHousehold : null,
            )
          else ...[
            AppTextField(
              label: l10n.regVillage,
              isRequired: true,
              controller: _village,
              validator: (text) => validateText(text, 200, isRequired: true),
              icon: Icons.holiday_village_outlined,
            ),
            AppTextField(
              label: l10n.regAddress, controller: _address, isRequired: true,
              validator: (text) => validateText(text, 500, isRequired: true), icon: Icons.home_outlined,
            ),
            AppTextField(
              label: l10n.regHouseholdNumber, controller: _householdNumber, ltr: true,
              validator: (text) => validateText(text, 50),
            ),
            SectionCard(
              title: l10n.gpsLabel,
              icon: Icons.location_on_outlined,
              children: [
                Text(l10n.gpsHint, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.mutedText)),
                GpsCapture(
                  location: widget.services.location,
                  onCaptured: (fix) => _fix = fix,
                  initial: _fix,
                  showLabel: false,
                ),
              ],
            ),
          ],
        ],
      ),
      _ => (
        l10n.regHistorySection,
        <Widget>[
          Text(l10n.regHistorySection, style: question),
          if (_previewCode != null)
            Text(l10n.regPatientPreview('\u2066$_previewCode\u2069')),
          if (_codeChanged) NoticeCard(text: l10n.regPatientCodeChanged, tone: NoticeTone.problem),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CounterField(
                    label: l10n.regPreviousPregnancies,
                    value: _previous,
                    onChanged: (n) => setState(() => _previous = n),
                  ),
                  const Divider(height: 24),
                  CounterField(
                    label: l10n.regPreviousCSections,
                    value: _cSections,
                    onChanged: (n) => setState(() => _cSections = n),
                    errorText: _cSections > _previous ? l10n.regErrorMoreThanPregnancies : null,
                  ),
                  const Divider(height: 24),
                  CounterField(
                    label: l10n.regStillbirths,
                    value: _stillbirths,
                    onChanged: (n) => setState(() => _stillbirths = n),
                    errorText: _stillbirths > _previous ? l10n.regErrorMoreThanPregnancies : null,
                  ),
                ],
              ),
            ),
          ),
          // Counts above the earlier pregnancies keep the form from saving.
          FormField<void>(
            validator: (_) => _cSections > _previous || _stillbirths > _previous ? l10n.regErrorMoreThanPregnancies : null,
            builder: (_) => const SizedBox.shrink(),
          ),
          AppTextField(
            label: l10n.regKnownConditions,
            controller: _conditions,
            validator: (text) => validateText(text, 1000),
            icon: Icons.medical_information_outlined,
          ),
        ],
      ),
    };

    final form = StepScaffold(
      title: widget.existing == null ? l10n.regTitle : l10n.regLaterPregnancy,
      step: _stepOrder.indexOf(_step) + 1,
      total: _stepOrder.length,
      stepName: name,
      statusBar: LiveStatusBar(services: widget.services, compact: true),
      busy: _saving,
      onBack: _step == _stepOrder.first ? null : _back,
      nextLabel: _step == _stepOrder.last ? l10n.regSaveButton : l10n.stepNext,
      onNext: _next,
      child: Form(
        key: _forms[_step],
        // A Column in a scroll view, not a ListView, so every field is built and validated.
        child: SingleChildScrollView(
          key: ValueKey(_step),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.requiredFieldsLegend),
              gap,
              for (final (i, w) in content.indexed) ...[if (i > 0) gap, w],
            ],
          ),
        ),
      ),
    );
    if (widget.existing != null) return form;
    return PopScope<Object?>(
      canPop: !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _rememberDraft();
      },
      child: form,
    );
  }
}

String _formatDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(date);

/// The months 1–9 as large buttons in a 3 × 3 grid, numbers left to right.
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.selected, required this.onSelected});

  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget month(int m) {
      final chosen = m == selected;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Semantics(
            selected: chosen,
            child: OutlinedButton(
              onPressed: () => onSelected(m),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(64),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                backgroundColor: chosen ? AppColors.primary : AppColors.surface,
                foregroundColor: chosen ? Colors.white : AppColors.text,
                side: BorderSide(color: chosen ? AppColors.primary : AppColors.fieldBorder),
              ),
              child: Text('$m', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (final row in [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9],
          ])
            Row(children: [for (final m in row) month(m)]),
        ],
      ),
    );
  }
}
