// M6 FE-2: a health report, scanned or typed (Mockup 7), fully offline. The
// printed text is read on the phone; what was read clearly is filled in, what is
// uncertain has to be confirmed, and the rest is typed (LI-9). Nothing is saved
// before the LHW has checked it, and a failed scan never stops her.
import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../clinical/clinical_rules.dart';
import '../clinical/pregnancy_rules.dart';
import '../clinical/visit_ranges.dart';
import '../data/app_database.dart';
import '../l10n/app_localizations.dart';
import '../records/report_scanner.dart' show PreparedImage;
import '../records/report_values.dart';
import '../theme/app_colors.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import '../widgets/form_fields.dart';
import '../widgets/large_button.dart';
import '../widgets/sync_feedback.dart';
import '../widgets/unusual_values_dialog.dart';
import 'journey_screen.dart' show anaemiaLevelText, ltr, rulesNote;

String _number(num n) => n == n.roundToDouble() ? '${n.toInt()}' : '$n';

String urineProteinText(AppLocalizations l10n, String level) => switch (level) {
  'negative' => l10n.urineProteinNegative,
  'trace' => l10n.urineProteinTrace,
  _ => ltr(level),
};

/// The verified values of a report on one line each.
String reportValuesText(AppLocalizations l10n, ReportValues v) => [
  if (v.haemoglobinGDl case final hb?) '${l10n.fieldHaemoglobin}: ${ltr('${_number(hb)} ${l10n.unitGDl}')}',
  if (v.systolicBpMmhg case final systolic?)
    '${l10n.visitBloodPressure}: ${ltr('$systolic/${v.diastolicBpMmhg} ${l10n.unitMmHg}')}',
  if (v.bloodSugarValue case final sugar?)
    '${l10n.fieldBloodSugar}: ${ltr('${_number(sugar)} ${v.bloodSugarUnit == 'mg_dl' ? l10n.unitMgDl : l10n.unitMmolL}')}',
  if (v.temperatureC case final temperature?)
    '${l10n.fieldTemperature}: ${ltr('${_number(temperature)} ${l10n.unitCelsius}')}',
  if (v.weightKg case final weight?) '${l10n.fieldWeight}: ${ltr('${_number(weight)} ${l10n.unitKg}')}',
  if (v.urineProtein case final protein?) '${l10n.fieldUrineProtein}: ${urineProteinText(l10n, protein)}',
].join('\n');

/// The verified haemoglobin with its unit, date, source and anaemia level. It
/// stands apart from the risk colour, which only the signed table may change.
class HaemoglobinNotice extends StatelessWidget {
  const HaemoglobinNotice({super.key, required this.value, required this.on, required this.rules});

  final double value;
  final DateTime on;
  final ClinicalRules rules;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final level = rules.pregnancy.anaemia(value);
    final day = DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag()).format(on);
    return NoticeCard(
      title: '${l10n.fieldHaemoglobin}: ${ltr('${_number(value)} ${l10n.unitGDl}')} · ${anaemiaLevelText(l10n, level)}',
      text: '${l10n.sugarSourceLab} · $day\n${rulesNote(l10n, rules)}',
      tone: switch (level) {
        AnaemiaLevel.none => NoticeTone.success,
        AnaemiaLevel.severe => NoticeTone.problem,
        _ => NoticeTone.attention,
      },
      icon: Icons.bloodtype_outlined,
    );
  }
}

enum _Step { choose, camera, reading, form }

class ReportScanScreen extends StatefulWidget {
  const ReportScanScreen({
    super.key,
    required this.services,
    required this.pregnancy,
    required this.title,
    required this.rules,
  });

  final AppServices services;
  final LocalPregnancy pregnancy;

  /// The woman's name and patient ID.
  final String title;
  final ClinicalRules rules;

  @override
  State<ReportScanScreen> createState() => _ReportScanScreenState();
}

class _ReportScanScreenState extends State<ReportScanScreen> {
  // The fields, by their names in the server's record; BP is one reading.
  static const _hb = 'haemoglobinGDl';
  static const _bp = 'systolicBpMmhg';
  static const _sugar = 'bloodSugar';
  static const _temperature = 'temperatureC';
  static const _weight = 'weightKg';
  static const _protein = 'urineProtein';
  static const _date = 'measuredOn';

  final _form = GlobalKey<FormState>();
  final _controllers = {
    for (final field in [_hb, _bp, 'diastolicBpMmhg', _sugar, _temperature, _weight]) field: TextEditingController(),
  };
  _Step _step = _Step.choose;
  CameraController? _camera;
  Uint8List? _image;

  /// How each value that was read came in; a field she typed in is not here.
  final Map<String, EntryConfidence> _read = {};

  /// The uncertain ones she has confirmed.
  final Set<String> _confirmed = {};
  String? _sugarUnit;
  String? _proteinLevel;
  DateTime? _measuredOn;
  String? _notice;
  String? _error;
  bool _saving = false;

  AppServices get _services => widget.services;
  VisitRanges get _ranges => widget.rules.visitRanges;
  DateTime get _today => _services.data.journeys.today;

  @override
  void dispose() {
    unawaited(_camera?.dispose());
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _openCamera() async {
    final l10n = AppLocalizations.of(context);
    final camera = await _services.scanner.openCamera();
    if (!mounted) {
      await camera?.dispose();
      return;
    }
    setState(() {
      _notice = camera == null ? l10n.scanNoCamera : null;
      _camera = camera;
      if (camera != null) _step = _Step.camera;
    });
  }

  Future<void> _closeCamera() async {
    final camera = _camera;
    _camera = null;
    await camera?.dispose();
  }

  Future<void> _use(Future<Uint8List?> Function() source) async {
    final l10n = AppLocalizations.of(context);
    PreparedImage? prepared;
    var rows = const <ReportRow>[];
    try {
      final picture = await source();
      if (!mounted) return;
      setState(() => _step = _Step.reading);
      await _closeCamera();
      if (picture == null) {
        if (mounted) setState(() => _step = _Step.choose);
        return;
      }
      prepared = await _services.scanner.prepare(picture);
      rows = await _services.scanner.read(prepared.forReading);
    } on Exception catch (error) {
      // The picture or its text could not be read: she types the values.
      debugPrint('The report was not read: ${error.runtimeType}');
    }
    if (!mounted) return;
    final found = extractReportValues(
      rows,
      plausible: (field, value) => _ranges[field].isPlausible(value),
      today: _today,
      mgDlPerMmolL: _ranges.mgDlPerMmolL.toDouble(),
    );
    setState(() {
      _image = prepared?.jpeg;
      _fill(found);
      final values = found.keys.where((field) => field != _date);
      _notice = values.isNotEmpty ? null : (prepared == null ? l10n.scanFailed : l10n.scanNothingFound);
      _step = _Step.form;
    });
  }

  void _fill(Map<String, FoundValue> found) {
    for (final controller in _controllers.values) {
      controller.clear();
    }
    _read.clear();
    _confirmed.clear();
    _sugarUnit = _proteinLevel = null;
    _measuredOn = null;
    for (final MapEntry(key: field, value: value) in found.entries) {
      if (field == 'diastolicBpMmhg') continue;
      _read[field] = value.confident ? EntryConfidence.high : EntryConfidence.uncertain;
      switch (field) {
        case _date:
          _measuredOn = value.value as DateTime;
        case _protein:
          _proteinLevel = value.value as String;
        case _bp:
          _controllers[_bp]!.text = '${value.value}';
          _controllers['diastolicBpMmhg']!.text = '${found['diastolicBpMmhg']!.value}';
        default:
          _controllers[field]!.text = _number(value.value as num);
          if (field == _sugar) _sugarUnit = value.unit;
      }
    }
  }

  // A value she changes is hers: typed.
  void _typed(String field) => setState(() {
    _read.remove(field);
    _confirmed.remove(field);
  });

  num? _value(String field) => num.tryParse(_controllers[field]!.text);

  VitalRange _range(String field) => _ranges[field == _sugar ? 'bloodSugarMmolL' : field];

  // A range in the unit on the report.
  (num, num) _inUnit(String field, (num, num) range) => field == _sugar && _sugarUnit == 'mg_dl'
      ? ((range.$1 * _ranges.mgDlPerMmolL).ceil(), (range.$2 * _ranges.mgDlPerMmolL).floor())
      : range;

  String? _check(String field, String? text) {
    final l10n = AppLocalizations.of(context);
    final systolic = _controllers[_bp]!.text.isNotEmpty;
    final diastolic = _controllers['diastolicBpMmhg']!.text.isNotEmpty;
    if ((text ?? '').isEmpty) {
      final half = (field == _bp && diastolic) || (field == 'diastolicBpMmhg' && systolic);
      return half ? l10n.regErrorRequired : null;
    }
    if (field == _sugar && _sugarUnit == null) return l10n.scanChooseUnit;
    final value = num.tryParse(text!);
    final (min, max) = _inUnit(field, _range(field).allowed);
    return value == null || value < min || value > max ? l10n.visitErrorNotPossible(_number(min), _number(max)) : null;
  }

  bool _isGiven(String field) => switch (field) {
    _date => _measuredOn != null,
    _protein => _proteinLevel != null,
    _ => _controllers[field]!.text.isNotEmpty,
  };

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final valid = _form.currentState!.validate();
    final fields = [_hb, _bp, _sugar, _temperature, _weight, _protein];
    final unconfirmed = [..._read.entries]
        .where((e) => e.value == EntryConfidence.uncertain && !_confirmed.contains(e.key) && _isGiven(e.key));
    final error = !valid
        ? l10n.regErrorFix
        : unconfirmed.isNotEmpty
        ? l10n.scanConfirmFirst
        : _measuredOn == null
        ? l10n.scanDateMissing
        : !fields.any(_isGiven)
        ? l10n.scanNoValues
        : null;
    setState(() => _error = error);
    if (error != null) return;

    final unusual = [
      for (final (field, label, unit) in [
        (_hb, l10n.fieldHaemoglobin, l10n.unitGDl),
        (_bp, l10n.fieldSystolicBp, l10n.unitMmHg),
        ('diastolicBpMmhg', l10n.fieldDiastolicBp, l10n.unitMmHg),
        (_sugar, l10n.fieldBloodSugar, _sugarUnit == 'mg_dl' ? l10n.unitMgDl : l10n.unitMmolL),
        (_temperature, l10n.fieldTemperature, l10n.unitCelsius),
        (_weight, l10n.fieldWeight, l10n.unitKg),
      ])
        if ((_value(field), _inUnit(field, _range(field).plausible)) case (final value?, final range)
            when value < range.$1 || value > range.$2)
          UnusualValue(label, _controllers[field]!.text, unit, range),
    ];
    if (!await confirmUnusualValues(context, unusual) || !mounted) return;

    final sugar = _value(_sugar);
    final values = ReportValues(
      measuredOn: calendarDay(_measuredOn!),
      haemoglobinGDl: _value(_hb)?.toDouble(),
      systolicBpMmhg: _value(_bp)?.toInt(),
      diastolicBpMmhg: _value('diastolicBpMmhg')?.toInt(),
      bloodSugarValue: sugar?.toDouble(),
      bloodSugarUnit: sugar == null ? null : _sugarUnit,
      temperatureC: _value(_temperature)?.toDouble(),
      weightKg: _value(_weight)?.toDouble(),
      urineProtein: _proteinLevel,
    );
    final json = values.toJson();
    // How each given value came in, under its own name.
    final confidence = {
      for (final field in json.keys)
        if (json[field] != null)
          field: _read[switch (field) {
                'diastolicBpMmhg' => _bp,
                'bloodSugarValue' || 'bloodSugarUnit' => _sugar,
                _ => field,
              }] ??
              EntryConfidence.typed,
    };
    setState(() => _saving = true);
    try {
      await _services.data.journeys.saveReport(
        widget.pregnancy,
        values,
        confidence,
        image: _image,
        rules: widget.rules,
        by: _services.session.user!,
      );
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = l10n.journeySaveFailed;
      });
      return;
    }
    if (!mounted) return;
    SyncFeedback.showQueuedSave(context);
    Navigator.of(context).pop(true);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _measuredOn ?? _today,
      firstDate: _today.subtract(const Duration(days: 366)),
      lastDate: _today,
    );
    if (picked == null || !mounted) return;
    _measuredOn = picked;
    _typed(_date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        body: _step == _Step.camera
            ? _cameraView(l10n)
            : Form(
                key: _form,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    CurvedHeader(title: l10n.scanTitle, subtitle: widget.title),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: switch (_step) {
                          _Step.form => _formView(l10n),
                          _Step.reading => [
                            const SizedBox(height: 48),
                            const Center(child: CircularProgressIndicator()),
                            const SizedBox(height: 16),
                            Text(l10n.scanReading, textAlign: TextAlign.center),
                          ],
                          _ => _chooseView(l10n),
                        },
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  List<Widget> _chooseView(AppLocalizations l10n) {
    const gap = SizedBox(height: 12);
    return [
      if (_notice case final notice?) ...[NoticeCard(text: notice, tone: NoticeTone.attention), gap],
      InfoPanel(text: l10n.scanHint),
      gap,
      LargeButton(label: l10n.scanCamera, icon: Icons.photo_camera_outlined, onPressed: _openCamera),
      gap,
      LargeButton(
        label: l10n.scanGallery,
        icon: Icons.photo_library_outlined,
        secondary: true,
        onPressed: () => _use(_services.scanner.pickFromGallery),
      ),
      gap,
      LargeButton(
        label: l10n.scanTypeByHand,
        icon: Icons.keyboard_outlined,
        secondary: true,
        onPressed: () => setState(() {
          _notice = null;
          _step = _Step.form;
        }),
      ),
    ];
  }

  Widget _cameraView(AppLocalizations l10n) {
    final camera = _camera;
    return ColoredBox(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(child: Center(child: camera == null ? const CircularProgressIndicator() : CameraPreview(camera))),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    l10n.scanFrameHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: camera == null ? null : () => _use(() => _services.scanner.takePicture(camera)),
                    icon: const Icon(Icons.photo_camera),
                    label: Text(l10n.scanTakePhoto),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size(48, 48)),
                    onPressed: () async {
                      setState(() => _step = _Step.choose);
                      await _closeCamera();
                    },
                    child: Text(l10n.actionCancel),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // How a value came in, and the button that confirms an uncertain one.
  Widget _origin(AppLocalizations l10n, String field) {
    final read = _isGiven(field) ? _read[field] : null;
    if (read == EntryConfidence.uncertain && !_confirmed.contains(field)) {
      return Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          StatusPill(
            label: l10n.scanUncertain,
            icon: Icons.help_outline,
            foreground: AppColors.statusPending,
            background: AppColors.statusPendingBackground,
          ),
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => setState(() => _confirmed.add(field)),
            icon: const Icon(Icons.check),
            label: Text(l10n.scanConfirmValue),
          ),
        ],
      );
    }
    final (text, icon) = switch (read) {
      EntryConfidence.high => (l10n.scanSure, Icons.document_scanner_outlined),
      EntryConfidence.uncertain => (l10n.scanConfirmed, Icons.check_circle_outline),
      _ => (l10n.scanTypeValue, Icons.keyboard_outlined),
    };
    final good = read != null;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: StatusPill(
        label: text,
        icon: icon,
        foreground: good ? AppColors.statusSynced : AppColors.statusOffline,
        background: good ? AppColors.statusSyncedBackground : AppColors.statusOfflineBackground,
      ),
    );
  }

  Widget _field(AppLocalizations l10n, String field, String label, String unit, {bool origin = true, Widget? trailing}) {
    final group = field == 'diastolicBpMmhg' ? _bp : field;
    return VitalField(
      key: ValueKey(field),
      label: label,
      unit: unit,
      controller: _controllers[field],
      decimals: field == _sugar && _sugarUnit == 'mg_dl' ? 0 : _range(field).decimals,
      card: true,
      optional: true,
      headerTrailing: trailing,
      validator: (text) => _check(field, text),
      onChanged: (_) => _typed(group),
      footer: [if (origin) _origin(l10n, group)],
    );
  }

  List<Widget> _formView(AppLocalizations l10n) {
    const gap = SizedBox(height: 12);
    final hb = _value(_hb)?.toDouble();
    final image = _image;
    return [
      if (_notice case final notice?) ...[NoticeCard(text: notice, tone: NoticeTone.attention), gap],
      if (image != null) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.memory(image, height: 200, fit: BoxFit.contain, semanticLabel: l10n.scanImage),
        ),
        const SizedBox(height: 8),
        InfoPanel(text: l10n.scanImageEncrypted, icon: Icons.lock_outline),
        const SizedBox(height: 8),
      ],
      LargeButton(
        label: image == null ? l10n.scanCamera : l10n.scanRetake,
        icon: Icons.photo_camera_outlined,
        secondary: true,
        onPressed: _saving ? null : _openCamera,
      ),
      gap,
      SectionCard(
        title: l10n.scanDate,
        isRequired: true,
        icon: Icons.event_outlined,
        children: [
          LargeButton(
            label: _measuredOn == null
                ? l10n.referralPickDate
                : DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag()).format(_measuredOn!),
            icon: Icons.calendar_today_outlined,
            secondary: true,
            onPressed: _pickDate,
          ),
          if (_measuredOn != null && _read.containsKey(_date)) _origin(l10n, _date),
        ],
      ),
      gap,
      _field(l10n, _hb, l10n.fieldHaemoglobin, l10n.unitGDl),
      if (hb != null && _range(_hb).isAllowed(hb) && widget.rules.pregnancy.anaemia(hb) != AnaemiaLevel.none) ...[
        const SizedBox(height: 8),
        HaemoglobinNotice(value: hb, on: _measuredOn ?? _today, rules: widget.rules),
      ],
      gap,
      _field(l10n, _bp, l10n.fieldSystolicBp, l10n.unitMmHg, origin: false),
      const SizedBox(height: 8),
      _field(l10n, 'diastolicBpMmhg', l10n.fieldDiastolicBp, l10n.unitMmHg),
      gap,
      _field(
        l10n,
        _sugar,
        l10n.fieldBloodSugar,
        switch (_sugarUnit) {
          'mg_dl' => l10n.unitMgDl,
          'mmol_l' => l10n.unitMmolL,
          _ => '',
        },
        trailing: SegmentedButton<String>(
          emptySelectionAllowed: true,
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 'mg_dl', label: Text(l10n.unitMgDl)),
            ButtonSegment(value: 'mmol_l', label: Text(l10n.unitMmolL)),
          ],
          selected: {?_sugarUnit},
          onSelectionChanged: (choice) {
            _sugarUnit = choice.firstOrNull;
            _typed(_sugar);
          },
        ),
      ),
      gap,
      _field(l10n, _temperature, l10n.fieldTemperature, l10n.unitCelsius),
      gap,
      _field(l10n, _weight, l10n.fieldWeight, l10n.unitKg),
      gap,
      SectionCard(
        title: l10n.fieldUrineProtein,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final level in urineProteinLevels)
                ChoiceChip(
                  label: Text(urineProteinText(l10n, level)),
                  selected: _proteinLevel == level,
                  onSelected: (selected) {
                    _proteinLevel = selected ? level : null;
                    _typed(_protein);
                  },
                ),
            ],
          ),
          _origin(l10n, _protein),
        ],
      ),
      const SizedBox(height: 16),
      if (_error case final error?) ...[
        Semantics(liveRegion: true, child: NoticeCard(text: error, tone: NoticeTone.problem)),
        gap,
      ],
      LargeButton(label: l10n.scanSave, icon: Icons.verified_outlined, onPressed: _saving ? null : _save),
    ];
  }
}
