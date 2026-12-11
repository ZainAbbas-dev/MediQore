import 'package:flutter/material.dart';

import '../app_services.dart';
import '../data/polio_repository.dart';
import '../l10n/app_localizations.dart';
import '../location/location_service.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import '../widgets/field_form_draft.dart';
import '../widgets/form_fields.dart';
import '../widgets/gps_capture.dart';
import '../widgets/offline_status_bar.dart';
import '../widgets/sync_feedback.dart';
import 'polio_details.dart';

/// The layout shared by the campaign's two short registration forms.
class _EntryLayout extends StatelessWidget {
  const _EntryLayout({
    required this.services,
    required this.title,
    required this.saving,
    required this.save,
    required this.onExit,
    required this.children,
    this.error,
  });

  final AppServices services;
  final String title;
  final bool saving;
  final VoidCallback save;
  final VoidCallback onExit;
  final List<Widget> children;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !saving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) onExit();
      },
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CurvedHeader(title: title, close: true, actions: [LiveStatusBar(services: services, compact: true)]),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final item in children) Padding(padding: const EdgeInsets.only(bottom: 14), child: item),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (error case final text?)
                      Semantics(liveRegion: true, child: NoticeCard(text: text, tone: NoticeTone.problem)),
                    FilledButton(onPressed: saving ? null : save, child: Text(l10n.kitSaveButton)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PolioNewHouseholdScreen extends StatefulWidget {
  const PolioNewHouseholdScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<PolioNewHouseholdScreen> createState() => _PolioNewHouseholdScreenState();
}

typedef _HouseholdDraft = ({String number, String village, String address, LocationFix? fix});

class _PolioNewHouseholdScreenState extends State<PolioNewHouseholdScreen> {
  final _number = TextEditingController();
  final _village = TextEditingController();
  final _address = TextEditingController();
  LocationFix? _fix;
  bool _missingDetails = false;
  bool _failed = false;
  bool _saving = false;

  late final _draft = FieldFormDraft<_HouseholdDraft>(widget.services.session);

  @override
  void initState() {
    super.initState();
    if (_draft.restore() case final draft?) {
      _number.text = draft.number;
      _village.text = draft.village;
      _address.text = draft.address;
      _fix = draft.fix;
    }
  }

  void _saveDraft() => _draft.remember(() => (number: _number.text, village: _village.text, address: _address.text, fix: _fix));

  @override
  void dispose() {
    _number.dispose();
    _village.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final number = polioText(_number.text);
    final village = polioText(_village.text);
    final address = polioText(_address.text);
    final fix = _fix;
    if (village == null || address == null) {
      setState(() {
        _missingDetails = true;
        _failed = false;
      });
      return;
    }
    final user = widget.services.session.user!;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _missingDetails = false;
      _failed = false;
    });
    try {
      final household = await widget.services.households.create(
        householdNumber: number,
        village: village,
        address: address,
        latitude: fix?.latitude,
        longitude: fix?.longitude,
        areaId: user.areaId!,
        createdBy: user.id,
      );
      _draft.markSaved();
      if (mounted) {
        SyncFeedback.showQueuedSave(context);
        Navigator.of(context).pop(household);
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EntryLayout(
      services: widget.services,
      title: l10n.polioNewHousehold,
      saving: _saving,
      save: _save,
      onExit: _saveDraft,
      error: _missingDetails ? l10n.polioHouseholdRequired : _failed ? l10n.polioSaveFailed : null,
      children: [
        Text(l10n.requiredFieldsLegend),
        AppTextField(label: l10n.regHouseholdNumber, controller: _number, maxLength: 50, ltr: true),
        AppTextField(label: l10n.regVillage, controller: _village, isRequired: true, maxLength: 200),
        AppTextField(label: l10n.regAddress, controller: _address, isRequired: true, maxLength: 500),
        SectionCard(
          title: l10n.gpsLabel,
          icon: Icons.my_location,
          children: [
            GpsCapture(location: widget.services.location, onCaptured: (fix) => _fix = fix, initial: _fix, showLabel: false),
          ],
        ),
      ],
    );
  }
}

class PolioNewChildScreen extends StatefulWidget {
  const PolioNewChildScreen({super.key, required this.services, required this.householdId});

  final AppServices services;
  final String householdId;

  @override
  State<PolioNewChildScreen> createState() => _PolioNewChildScreenState();
}

typedef _ChildDraft = ({String name, String caregiver, DateTime? birth, ChildSex? sex});

class _PolioNewChildScreenState extends State<PolioNewChildScreen> {
  final _name = TextEditingController();
  final _caregiver = TextEditingController();
  DateTime? _birth;
  ChildSex? _sex;
  bool _missingDetails = false;
  bool _failed = false;
  bool _saving = false;

  late final _draft = FieldFormDraft<_ChildDraft>(widget.services.session, recordKey: widget.householdId);

  @override
  void initState() {
    super.initState();
    if (_draft.restore() case final draft?) {
      _name.text = draft.name;
      _caregiver.text = draft.caregiver;
      _birth = draft.birth;
      _sex = draft.sex;
    }
  }

  void _saveDraft() => _draft.remember(() => (name: _name.text, caregiver: _caregiver.text, birth: _birth, sex: _sex));

  @override
  void dispose() {
    _name.dispose();
    _caregiver.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final today = polioToday();
    // The fifth birthday is outside a campaign's under-five group.
    final first = DateTime(today.year - 5, today.month, today.day + 1);
    final selected = await showDatePicker(
      context: context,
      initialDate: _birth ?? today,
      firstDate: first,
      lastDate: today,
    );
    if (mounted && selected != null) setState(() => _birth = selected);
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = polioText(_name.text);
    final birth = _birth;
    final sex = _sex;
    if (name == null || birth == null || sex == null) {
      setState(() {
        _missingDetails = true;
        _failed = false;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _missingDetails = false;
      _failed = false;
    });
    try {
      final child = await widget.services.data.polio.addChild(
        user: widget.services.session.user!,
        householdId: widget.householdId,
        name: name,
        dateOfBirth: birth,
        sex: sex,
        caregiverName: polioText(_caregiver.text),
      );
      _draft.markSaved();
      if (mounted) {
        SyncFeedback.showQueuedSave(context);
        Navigator.of(context).pop(child);
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final birth = _birth;
    return _EntryLayout(
      services: widget.services,
      title: l10n.polioNewChild,
      saving: _saving,
      save: _save,
      onExit: _saveDraft,
      error: _missingDetails ? l10n.polioChildRequired : _failed ? l10n.polioSaveFailed : null,
      children: [
        Text(l10n.requiredFieldsLegend),
        AppTextField(label: l10n.polioChildName, controller: _name, isRequired: true, maxLength: 200),
        SectionCard(
          title: l10n.polioDateOfBirth,
          isRequired: true,
          children: [
            OutlinedButton.icon(
              onPressed: _saving ? null : _pickBirthDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(birth == null ? l10n.polioChooseDate : polioDate(l10n, birth)),
            ),
          ],
        ),
        DropdownField<ChildSex>(
          label: l10n.polioChildSex,
          isRequired: true,
          options: [DropdownOption(ChildSex.female, l10n.polioFemale), DropdownOption(ChildSex.male, l10n.polioMale)],
          value: _sex,
          onChanged: (value) => setState(() => _sex = value),
        ),
        AppTextField(label: l10n.polioCaregiver, controller: _caregiver, maxLength: 200),
      ],
    );
  }
}
