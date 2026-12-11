import 'package:flutter/material.dart';

import '../app_services.dart';
import '../data/app_database.dart';
import '../data/polio_repository.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import 'polio_details.dart';
import 'polio_entry_screens.dart';
import 'polio_follow_up_screen.dart';
import 'polio_visit_screen.dart';

/// Active campaign rounds and the priority list are read from the phone.
class PolioScreen extends StatefulWidget {
  const PolioScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<PolioScreen> createState() => _PolioScreenState();
}

class _PolioScreenState extends State<PolioScreen> {
  late Future<List<PolioRound>> _rounds;

  @override
  void initState() {
    super.initState();
    _rounds = _activeRounds();
    widget.services.autoSync.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.services.autoSync.removeListener(_refresh);
    super.dispose();
  }

  Future<List<PolioRound>> _activeRounds() async {
    final data = widget.services.session.data;
    if (data == null || widget.services.session.user?.areaId == null) return [];
    return data.polio.activeRounds();
  }

  void _refresh() => setState(() {
    _rounds = _activeRounds();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasArea = widget.services.session.user?.areaId != null;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CurvedHeader(title: l10n.polioCampaignsTitle),
          Expanded(
            child: hasArea
                ? FutureBuilder(
                    future: _rounds,
                    builder: (context, snapshot) {
                      final rounds = snapshot.data;
                      return ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Center(
                            child: FilledButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                AppRoutes.screen<void>(PolioNoOpvScreen(services: widget.services)),
                              ),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                textStyle: Theme.of(context).textTheme.labelLarge,
                              ),
                              icon: const Icon(Icons.assignment_late_outlined, size: 20),
                              label: Text(l10n.polioNoOpvTitle, textAlign: TextAlign.center),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(l10n.polioActiveRounds, style: Theme.of(context).textTheme.titleLarge),
                          if (snapshot.hasError)
                            EmptyNote(text: l10n.polioReadFailed, icon: Icons.error_outline)
                          else if (rounds == null)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (rounds.isEmpty)
                            EmptyNote(text: l10n.polioNoActiveRounds, icon: Icons.event_busy_outlined)
                          else
                            for (final round in rounds)
                              Card(
                                child: ListTile(
                                  leading: const Icon(Icons.event_available_outlined),
                                  title: Text(round.name),
                                  subtitle: Text(polioRoundDetails(l10n, round)),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => Navigator.of(context).push(
                                    AppRoutes.screen<void>(_PolioRoundScreen(services: widget.services, round: round)),
                                  ),
                                ),
                              ),
                        ],
                      );
                    },
                  )
                : Center(child: EmptyNote(text: l10n.polioNoAssignedArea, icon: Icons.location_off_outlined)),
          ),
        ],
      ),
    );
  }
}

class _PolioRoundScreen extends StatefulWidget {
  const _PolioRoundScreen({required this.services, required this.round});

  final AppServices services;
  final PolioRound round;

  @override
  State<_PolioRoundScreen> createState() => _PolioRoundScreenState();
}

class _PolioRoundScreenState extends State<_PolioRoundScreen> {
  final _search = TextEditingController();
  late Future<List<PolioHousehold>> _households;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _households = _loadHouseholds();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<List<PolioHousehold>> _loadHouseholds() async =>
      widget.services.data.polio.households(widget.services.session.user!.areaId!);

  bool _matches(PolioHousehold entry) {
    return [
      entry.household.householdNumber,
      entry.household.village,
      entry.household.address,
      entry.representativeName,
    ].any((value) => value?.toLowerCase().contains(_query) ?? false);
  }

  Future<void> _visit(LocalHousehold household, {String? representative}) async {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    await Navigator.of(context).push(
      AppRoutes.form<bool>(PolioVisitScreen(
        services: widget.services, round: widget.round, household: household, representative: representative,
      )),
    );
  }

  Future<void> _addHousehold() async {
    final household = await Navigator.of(context).push(
      AppRoutes.form<LocalHousehold>(PolioNewHouseholdScreen(services: widget.services)),
    );
    if (!mounted || household == null) return;
    setState(() {
      _search.clear();
      _query = '';
      _households = _loadHouseholds();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roundActionStyle = FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      backgroundColor: AppColors.primaryLight,
      foregroundColor: AppColors.primaryDark,
      textStyle: Theme.of(context).textTheme.labelLarge,
    );
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CurvedHeader(title: widget.round.name, subtitle: polioRoundDetails(l10n, widget.round)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => Navigator.of(context).push(
                        AppRoutes.screen<void>(PolioRevisitScreen(services: widget.services, round: widget.round)),
                      ),
                      style: roundActionStyle,
                      icon: const Icon(Icons.event_repeat, size: 20),
                      label: Text(l10n.polioRevisitListTitle, textAlign: TextAlign.center),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _addHousehold,
                      style: roundActionStyle,
                      icon: const Icon(Icons.add_home_outlined, size: 20),
                      label: Text(l10n.polioNewHousehold, textAlign: TextAlign.center),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(l10n.polioHouseholds, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                TextField(
                  controller: _search,
                  onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
                  decoration: InputDecoration(
                    hintText: l10n.polioSearchHouseholds,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: _households,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      EmptyNote(text: l10n.polioReadFailed, icon: Icons.error_outline),
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _households = _loadHouseholds();
                        }),
                        child: Text(l10n.gpsRetryButton),
                      ),
                    ],
                  );
                }
                final entries = snapshot.data;
                if (entries == null) return const Center(child: CircularProgressIndicator());
                final matches = _query.isEmpty ? entries : entries.where(_matches).toList();
                if (matches.isEmpty) return Center(child: EmptyNote(text: l10n.polioNoHouseholds, icon: Icons.search_off));
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: matches.length,
                  itemBuilder: (context, index) {
                    final entry = matches[index];
                    final household = entry.household;
                    final name = polioHouseholdName(l10n, household, representative: entry.representativeName);
                    final details = [
                      ?polioText(household.village),
                      ?polioText(household.address),
                      ?polioText(entry.representativeName),
                    ].where((label) => label != name);
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.home_outlined),
                        title: Text(name),
                        subtitle: details.isEmpty ? null : Text(details.join(' · ')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _visit(household, representative: entry.representativeName),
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
