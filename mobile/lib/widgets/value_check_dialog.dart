// M5 FE-4: the values behind an Emergency, checked again. From the check bar
// only the typed value is edited; before "false alarm" the ticked signs are
// checked too. The rules then run again on what is left.
import 'package:flutter/material.dart';

import '../clinical/visit_ranges.dart';
import '../data/app_database.dart';
import '../data/visit_repository.dart';
import '../l10n/app_localizations.dart';
import '../screens/visit_screen.dart' show dangerSignLabel;
import 'form_fields.dart';

/// Returns the corrected visit, or null when the LHW went back. [fields] are the
/// visit fields of the rules that fired (the Clinical Rules Table).
Future<VisitInput?> showValueCheck(
  BuildContext context, {
  required LocalVisit visit,
  required Set<String> fields,
  required VisitRanges ranges,
  required bool withSigns,
}) => showDialog<VisitInput>(
  context: context,
  builder: (_) => _ValueCheckDialog(visit: visit, fields: fields, ranges: ranges, withSigns: withSigns),
);

class _ValueCheckDialog extends StatefulWidget {
  const _ValueCheckDialog({required this.visit, required this.fields, required this.ranges, required this.withSigns});

  final LocalVisit visit;
  final Set<String> fields;
  final VisitRanges ranges;
  final bool withSigns;

  @override
  State<_ValueCheckDialog> createState() => _ValueCheckDialogState();
}

class _ValueCheckDialogState extends State<_ValueCheckDialog> {
  final _form = GlobalKey<FormState>();
  late final _systolic = TextEditingController(text: '${widget.visit.systolicBpMmhg ?? ''}');
  late final _diastolic = TextEditingController(text: '${widget.visit.diastolicBpMmhg ?? ''}');
  late final _temperature = TextEditingController(text: '${widget.visit.temperatureC ?? ''}');
  final Set<String> _cleared = {};

  bool get _hasBp => widget.fields.contains('systolicBpMmhg');
  bool get _hasTemperature => widget.fields.contains('temperatureC');

  @override
  void dispose() {
    _systolic.dispose();
    _diastolic.dispose();
    _temperature.dispose();
    super.dispose();
  }

  // The signs the visit has, among those the fired rules look at.
  List<(String, String)> _signs(AppLocalizations l10n) {
    final v = widget.visit;
    return [
      for (final (field, present, label) in [
        ('bleeding', v.bleeding, l10n.fieldBleeding),
        ('convulsions', v.convulsions, null),
        ('severeHeadache', v.severeHeadache, null),
        ('blurredVision', v.blurredVision, null),
        ('severeAbdominalPain', v.severeAbdominalPain, null),
        ('fastBreathing', v.fastBreathing, null),
        ('feverWithWeakness', v.feverWithWeakness, null),
        ('fetalMovement', v.fetalMovement == 'reduced' || v.fetalMovement == 'absent', l10n.ruleFetalMovement),
        ('anaemiaSigns', v.anaemiaSigns == 'severe', l10n.riskFlagAnaemiaSevere),
      ])
        if (present == true && widget.fields.contains(field)) (field, label ?? dangerSignLabel(l10n, field).$1),
    ];
  }

  FormFieldValidator<String> _range(String field, AppLocalizations l10n) => (text) {
    final value = num.tryParse((text ?? '').trim());
    if (value == null) return l10n.regErrorRequired;
    final range = widget.ranges[field];
    final (min, max) = range.allowed;
    if (!range.isAllowed(value)) return l10n.visitErrorNotPossible('$min', '$max');
    if (field != 'diastolicBpMmhg') return null;
    final systolic = num.tryParse(_systolic.text.trim());
    return systolic != null && value >= systolic ? l10n.visitErrorDiastolic : null;
  };

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(
      VisitInput.corrected(
        widget.visit,
        systolicBpMmhg: _hasBp ? int.parse(_systolic.text.trim()) : null,
        diastolicBpMmhg: _hasBp ? int.parse(_diastolic.text.trim()) : null,
        temperatureC: _hasTemperature ? double.parse(_temperature.text.trim()) : null,
        cleared: _cleared,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signs = widget.withSigns ? _signs(l10n) : const <(String, String)>[];
    const gap = SizedBox(height: 12);
    return AlertDialog(
      title: Text(l10n.emergencyRecheckTitle),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_hasBp) ...[
                  VitalField(
                    label: l10n.fieldSystolicBp,
                    unit: l10n.unitMmHg,
                    controller: _systolic,
                    validator: _range('systolicBpMmhg', l10n),
                  ),
                  gap,
                  VitalField(
                    label: l10n.fieldDiastolicBp,
                    unit: l10n.unitMmHg,
                    controller: _diastolic,
                    validator: _range('diastolicBpMmhg', l10n),
                  ),
                  gap,
                ],
                if (_hasTemperature) ...[
                  VitalField(
                    label: l10n.fieldTemperature,
                    unit: l10n.unitCelsius,
                    controller: _temperature,
                    decimals: widget.ranges['temperatureC'].decimals,
                    validator: _range('temperatureC', l10n),
                  ),
                  gap,
                ],
                if (signs.isNotEmpty) ...[
                  Text(l10n.emergencyRecheckSigns),
                  for (final (field, label) in signs)
                    CheckboxField(
                      label: label,
                      value: !_cleared.contains(field),
                      onChanged: (present) => setState(() => present ? _cleared.remove(field) : _cleared.add(field)),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        TextButton(onPressed: _save, child: Text(l10n.emergencyRecheckSave)),
      ],
    );
  }
}
