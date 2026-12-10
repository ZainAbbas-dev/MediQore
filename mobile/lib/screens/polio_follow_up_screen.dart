import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_services.dart';
import '../data/app_database.dart';
import '../data/polio_repository.dart';
import '../l10n/app_localizations.dart';
import '../location/distance.dart';
import '../location/location_service.dart';
import '../theme/app_motion.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import 'polio_details.dart';
import 'polio_visit_screen.dart';

class PolioRevisitScreen extends StatefulWidget {
  const PolioRevisitScreen({super.key, required this.services, required this.round});

  final AppServices services;
  final PolioRound round;

  @override
  State<PolioRevisitScreen> createState() => _PolioRevisitScreenState();
}

class _PolioRevisitScreenState extends State<PolioRevisitScreen> {
  late Future<List<PolioRevisit>> _revisits;
  StreamSubscription<void>? _outboxChanges;
  LocationFix? _fix;
  bool _locating = false;
  bool _locationUnavailable = false;

  @override
  void initState() {
    super.initState();
    _revisits = _load();
    final db = widget.services.db;
    _outboxChanges = db.tableUpdates(TableUpdateQuery.onTable(db.outbox)).listen((_) => _refresh());
    widget.services.autoSync.addListener(_refresh);
  }

  @override
  void dispose() {
    _outboxChanges?.cancel();
    widget.services.autoSync.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() => _revisits = _load());
  }

  Future<List<PolioRevisit>> _load() async {
    final areaId = widget.services.session.user!.areaId!;
    final rows = await widget.services.data.polio.revisits(widget.round.id, areaId);
    if (mounted && _fix == null && !_locationUnavailable && rows.any((row) => _hasPosition(row.household))) {
      _locate();
    }
    return rows;
  }

  bool _hasPosition(LocalHousehold household) => household.latitude != null && household.longitude != null;

  Future<void> _locate({bool showFeedback = false}) async {
    if (_locating) return;
    setState(() => _locating = true);
    LocationFix? fix;
    try {
      fix = (await widget.services.location.current()).fix;
    } catch (_) {
      // A missing fix leaves the by-date list usable.
    }
    if (!mounted) return;
    setState(() {
      _fix = fix;
      _locating = false;
      _locationUnavailable = fix == null;
    });
    if (showFeedback) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(fix == null ? l10n.polioLocationFallback : l10n.polioLocationUpdated),
      ));
    }
  }

  double? _distance(LocalHousehold household) {
    final fix = _fix;
    if (fix == null || !_hasPosition(household)) return null;
    return distanceKm(fix.latitude, fix.longitude, household.latitude!, household.longitude!);
  }

  Future<void> _visit(LocalHousehold household) async {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    await Navigator.of(context).push(
      AppRoutes.form<bool>(PolioVisitScreen(
        services: widget.services,
        round: widget.round,
        household: household,
        onSaved: _refresh,
      )),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CurvedHeader(
            title: l10n.polioRevisitListTitle,
            subtitle: widget.round.name,
            actions: [
              HeaderIconButton(
                icon: _locating
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.my_location),
                tooltip: l10n.patientsSortNearest,
                onPressed: _locating ? null : () => _locate(showFeedback: true),
              ),
            ],
          ),
          Expanded(
            child: FutureBuilder(
              future: _revisits,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _FollowUpError(onRetry: () => setState(() => _revisits = _load()));
                }
                final revisits = snapshot.data;
                if (snapshot.connectionState == ConnectionState.waiting || revisits == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (revisits.isEmpty) {
                  return Center(child: EmptyNote(text: l10n.polioNoRevisits, icon: Icons.event_available_outlined));
                }
                // Missing coordinates go after geolocated homes. Due date and
                // child name keep the ordering predictable without a GPS fix.
                final rows = [
                  for (final revisit in revisits) (revisit: revisit, distance: _distance(revisit.household)),
                ]..sort((a, b) {
                  final proximity = (a.distance ?? double.infinity).compareTo(b.distance ?? double.infinity);
                  if (proximity != 0) return proximity;
                  final date = a.revisit.dueOn.compareTo(b.revisit.dueOn);
                  return date == 0 ? a.revisit.child.name.compareTo(b.revisit.child.name) : date;
                });
                final hasMissingLocations = rows.any((row) => !_hasPosition(row.revisit.household));
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_locating)
                      Text(l10n.gpsCapturing)
                    else if (_fix == null)
                      NoticeCard(text: l10n.polioLocationFallback)
                    else if (hasMissingLocations)
                      NoticeCard(text: l10n.polioLocationMissing),
                    for (final row in rows)
                      _RevisitTile(revisit: row.revisit, distance: row.distance, onTap: () => _visit(row.revisit.household)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RevisitTile extends StatelessWidget {
  const _RevisitTile({required this.revisit, required this.distance, required this.onTap});

  final PolioRevisit revisit;
  final double? distance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = polioChildStatus(l10n, revisit.status);
    final reason = revisit.reason;
    final km = distance;
    final details = [
      polioHouseholdName(l10n, revisit.household),
      ?polioText(revisit.household.village),
      reason == null ? status : '$status · ${polioRefusalReason(l10n, reason)}',
      ?revisit.reasonText,
      l10n.polioRevisitDue(polioDate(l10n, revisit.dueOn)),
      if (km != null) l10n.patientsDistance(NumberFormat('0.0', l10n.localeName).format(km)),
    ];
    return Card(
      child: ListTile(
        leading: const Icon(Icons.child_care_outlined),
        title: Text(revisit.child.name),
        subtitle: Text(details.join('\n')),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class PolioNoOpvScreen extends StatefulWidget {
  const PolioNoOpvScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<PolioNoOpvScreen> createState() => _PolioNoOpvScreenState();
}

class _PolioNoOpvScreenState extends State<PolioNoOpvScreen> {
  late Future<({List<PolioChild> children, Map<String, PolioHousehold> households})> _priority;

  @override
  void initState() {
    super.initState();
    _priority = _load();
  }

  Future<({List<PolioChild> children, Map<String, PolioHousehold> households})> _load() async {
    final areaId = widget.services.session.user!.areaId!;
    final repository = widget.services.data.polio;
    final children = await repository.noOpvChildren(areaId);
    if (children.isEmpty) return (children: children, households: <String, PolioHousehold>{});
    final households = await repository.households(areaId);
    return (children: children, households: {for (final entry in households) entry.household.id: entry});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = polioToday();
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CurvedHeader(title: l10n.polioNoOpvTitle),
          Expanded(
            child: FutureBuilder(
              future: _priority,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _FollowUpError(onRetry: () => setState(() => _priority = _load()));
                }
                final data = snapshot.data;
                if (data == null) return const Center(child: CircularProgressIndicator());
                if (data.children.isEmpty) {
                  return Center(child: EmptyNote(text: l10n.polioNoPriorityChildren, icon: Icons.check_circle_outline));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: data.children.length,
                  itemBuilder: (context, index) {
                    final child = data.children[index];
                    final entry = data.households[child.householdId];
                    final details = [
                      l10n.polioChildAge(child.ageInMonths(today)),
                      if (entry != null)
                        polioHouseholdName(l10n, entry.household, representative: entry.representativeName),
                      ?polioText(entry?.household.village),
                    ];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.child_care_outlined),
                        title: Text(child.name),
                        subtitle: Text(details.join(' · ')),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FollowUpError extends StatelessWidget {
  const _FollowUpError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EmptyNote(text: l10n.polioReadFailed, icon: Icons.error_outline),
        OutlinedButton(onPressed: onRetry, child: Text(l10n.gpsRetryButton)),
      ],
    );
  }
}
