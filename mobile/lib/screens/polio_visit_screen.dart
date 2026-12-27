import 'package:flutter/material.dart';

import '../app_services.dart';
import '../data/app_database.dart';
import '../data/polio_repository.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import '../widgets/form_fields.dart';
import '../widgets/offline_status_bar.dart';
import '../widgets/sync_feedback.dart';
import 'child_death.dart';
import 'polio_details.dart';
import 'polio_entry_screens.dart';

class PolioVisitScreen extends StatefulWidget {
  const PolioVisitScreen({
    super.key,
    required this.services,
    required this.round,
    required this.household,
    this.representative,
    this.onSaved,
  });

  final AppServices services;
  final PolioRound round;
  final LocalHousehold household;
  final String? representative;
  final VoidCallback? onSaved;

  @override
  State<PolioVisitScreen> createState() => _PolioVisitScreenState();
}

enum _VisitError { missingOutcome, missingReason, missingOtherReason, saveFailed }

class _PolioVisitScreenState extends State<PolioVisitScreen> {
  final _outcomes = <String, PolioOutcome>{};
  final _vaccinatedEarlier = <String>{};
  List<PolioChild>? _children;
  bool _readFailed = false;
  bool _saving = false;
  _VisitError? _error;

  PolioRepository get _repository => widget.services.data.polio;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final areaId = widget.services.session.user!.areaId!;
      final children = await _repository.eligibleChildren(widget.household.id, areaId);
      final latest = await _repository.latestVisit(widget.round.id, widget.household.id, areaId);
      if (!mounted) return;
      final eligibleIds = children.map((child) => child.id).toSet();
      setState(() {
        _children = children;
        _readFailed = false;
        for (final outcome in latest?.outcomes ?? const <PolioOutcome>[]) {
          if (!eligibleIds.contains(outcome.childId)) continue;
          _outcomes[outcome.childId] = outcome;
          if (outcome.status == PolioChildStatus.vaccinated) _vaccinatedEarlier.add(outcome.childId);
        }
      });
    } catch (_) {
      if (mounted) setState(() => _readFailed = true);
    }
  }

  Future<void> _newChild() async {
    final child = await Navigator.of(context).push(
      AppRoutes.form<PolioChild>(PolioNewChildScreen(services: widget.services, householdId: widget.household.id)),
    );
    if (mounted && child != null) setState(() => _children = [...?_children, child]);
  }

  void _select(String childId, PolioChildStatus status, {PolioRefusalReason? reason, String? reasonText}) {
    setState(() {
      _outcomes[childId] = PolioOutcome(
        childId: childId, status: status, reason: reason,
        reasonText: reason == PolioRefusalReason.other ? reasonText ?? _outcomes[childId]?.reasonText : null,
      );
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_children?.length != _outcomes.length) {
      setState(() => _error = _VisitError.missingOutcome);
      return;
    }
    if (_outcomes.values.any((outcome) => outcome.status == PolioChildStatus.refused && outcome.reason == null)) {
      setState(() => _error = _VisitError.missingReason);
      return;
    }
    if (_outcomes.values.any((outcome) => outcome.reason == PolioRefusalReason.other && !outcome.hasOtherReasonText)) {
      setState(() => _error = _VisitError.missingOtherReason);
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await _repository.saveVisit(
        user: widget.services.session.user!,
        round: widget.round,
        householdId: widget.household.id,
        outcomes: _outcomes.values.toList(),
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = _VisitError.saveFailed;
          _saving = false;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    SyncFeedback.showQueuedSave(context);
    final refreshRevisits = widget.onSaved;
    if (refreshRevisits == null) {
      Navigator.of(context).pop(true);
    } else {
      refreshRevisits();
      _load();
    }
  }

  Future<void> _death(PolioChild child) async {
    if (!await recordChildDeath(context, widget.services, child) || !mounted) return;
    setState(() {
      _children = [for (final other in _children!) if (other.id != child.id) other];
      _outcomes.remove(child.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = polioToday();
    final household = widget.household;
    final children = _children;
    final vaccinated = _outcomes.values.where((outcome) => outcome.status == PolioChildStatus.vaccinated).length;
    final summary = children == null || children.length != _outcomes.length
        ? null
        : polioHouseholdStatus(_outcomes.values);
    final revisitNames = [
      for (final child in children ?? const <PolioChild>[])
                if (_outcomes[child.id] case PolioOutcome(status: PolioChildStatus.refused || PolioChildStatus.notAvailable))
          child.name,
    ];
    final error = switch (_error) {
      _VisitError.missingOutcome => l10n.polioMarkEachChild,
      _VisitError.missingReason => l10n.polioChooseReason,
      _VisitError.missingOtherReason => l10n.polioEnterOtherReason,
      _VisitError.saveFailed => l10n.polioSaveFailed,
      null => null,
    };

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CurvedHeader(
              title: l10n.polioHouseVisitTitle,
              actions: [LiveStatusBar(services: widget.services, compact: true)],
              child: Text(
                '${widget.round.name} · ${polioRoundDetails(l10n, widget.round)}',
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
              ),
            ),
            Expanded(
              child: children == null
                  ? (_readFailed
                      ? ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            EmptyNote(text: l10n.polioReadFailed, icon: Icons.error_outline),
                            OutlinedButton(onPressed: _load, child: Text(l10n.gpsRetryButton)),
                          ],
                        )
                      : const Center(child: CircularProgressIndicator()))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        SectionCard(
                          title: polioHouseholdName(l10n, household, representative: widget.representative),
                          icon: Icons.home_outlined,
                          spacing: 6,
                          children: [
                            if (polioText(widget.representative) case final name?) Text(name),
                            if (polioText(household.village) case final village?) Text(village),
                            InfoRow(l10n.polioCampaignDate, polioDate(l10n, today)),
                            Text(l10n.polioVaccinatedTotal(vaccinated, children.length)),
                            Text(summary == null ? l10n.polioOutcomesPending : polioHouseholdStatusText(l10n, summary),
                                style: theme.textTheme.titleSmall),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(l10n.polioChildrenUnderFive, style: theme.textTheme.titleLarge),
                        ),
                        for (final child in children) ...[
                          _ChildCard(
                            key: ValueKey(child.id),
                            child: child,
                            today: today,
                            outcome: _outcomes[child.id],
                            enabled: !_saving && !_vaccinatedEarlier.contains(child.id),
                            recordedEarlier: _vaccinatedEarlier.contains(child.id),
                            setStatus: (status) => _select(
                              child.id, status,
                              reason: status == PolioChildStatus.refused ? _outcomes[child.id]?.reason : null,
                            ),
                            setReason: (reason) => _select(child.id, PolioChildStatus.refused, reason: reason),
                            onDeath: _saving ? null : () => _death(child),
                            setReasonText: (text) => _select(
                              child.id, PolioChildStatus.refused, reason: PolioRefusalReason.other, reasonText: text,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 8),
                        Center(
                          child: FilledButton.tonalIcon(
                            onPressed: _saving ? null : _newChild,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              backgroundColor: AppColors.primaryLight,
                              foregroundColor: AppColors.primaryDark,
                              textStyle: theme.textTheme.labelLarge,
                            ),
                            icon: const Icon(Icons.person_add_alt, size: 20),
                            label: Text(l10n.polioNewChild, textAlign: TextAlign.center),
                          ),
                        ),
                        if (revisitNames.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Semantics(
                            liveRegion: true,
                            child: NoticeCard(
                              title: l10n.polioRevisitScheduled,
                              text: revisitNames.join('\n'),
                              tone: NoticeTone.attention,
                              icon: Icons.event_repeat,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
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
                    if (error != null)
                      Semantics(liveRegion: true, child: NoticeCard(text: error, tone: NoticeTone.problem)),
                    FilledButton.icon(
                      onPressed: children == null || _saving ? null : _save,
                      icon: const Icon(Icons.check),
                      label: Text(l10n.polioSaveHouseholdVisit),
                    ),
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

class _ChildCard extends StatelessWidget {
  const _ChildCard({
    super.key,
    required this.child,
    required this.today,
    required this.outcome,
    required this.enabled,
    required this.recordedEarlier,
    required this.setStatus,
    required this.setReason,
    required this.setReasonText,
    required this.onDeath,
  });

  final PolioChild child;
  final DateTime today;
  final PolioOutcome? outcome;
  final bool enabled;
  final bool recordedEarlier;
  final ValueChanged<PolioChildStatus> setStatus;
  final ValueChanged<PolioRefusalReason?> setReason;
  final ValueChanged<String> setReasonText;

  /// Marks the child as deceased (M6 FE-4); null while saving.
  final VoidCallback? onDeath;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return SectionCard(
      title: child.name,
      icon: Icons.child_care_outlined,
      spacing: 6,
      children: [
        Text(l10n.polioChildAge(child.ageInMonths(today))),
        if (recordedEarlier)
          Text(l10n.polioVaccinationAlreadyRecorded)
        else
          FieldLabelText(l10n.polioChildOutcomeLabel, isRequired: true),
        Wrap(
          spacing: 6,
          children: [
            for (final status in PolioChildStatus.values)
              ChoiceChip(
                label: Text(polioChildStatus(l10n, status)),
                selected: outcome?.status == status,
                selectedColor: switch (status) {
                  PolioChildStatus.vaccinated => AppColors.statusSyncedBackground,
                  PolioChildStatus.refused => AppColors.statusProblemBackground,
                  PolioChildStatus.notAvailable => AppColors.statusOfflineBackground,
                },
                labelStyle: TextStyle(
                  color: outcome?.status == status
                      ? switch (status) {
                          PolioChildStatus.vaccinated => AppColors.statusSynced,
                          PolioChildStatus.refused => AppColors.statusProblem,
                          PolioChildStatus.notAvailable => AppColors.statusOffline,
                        }
                      : colors.onSurface,
                ),
                onSelected: enabled ? (_) => setStatus(status) : null,
              ),
          ],
        ),
        if (outcome?.status == PolioChildStatus.refused)
          DropdownField<PolioRefusalReason>(
            label: l10n.polioRefusalReason,
            isRequired: true,
            options: [
              for (final reason in PolioRefusalReason.values)
                DropdownOption(reason, polioRefusalReason(l10n, reason)),
            ],
            value: outcome?.reason,
            onChanged: enabled ? setReason : null,
          ),
        if (outcome?.reason == PolioRefusalReason.other)
          AppTextField(
            label: l10n.polioOtherReasonLabel,
            isRequired: true,
            enabled: enabled,
            maxLength: PolioOutcome.maxReasonLength,
            initialValue: outcome?.reasonText,
            onChanged: setReasonText,
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 48), padding: EdgeInsets.zero),
            onPressed: onDeath,
            child: Text(l10n.childDeathButton),
          ),
        ),
      ],
    );
  }
}
