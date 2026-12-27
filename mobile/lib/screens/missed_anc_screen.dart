// M6 FE-1, SRS FR1.6: the women who missed their last scheduled ANC contact,
// opened from the notice on the home screen.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../clinical/clinical_rules.dart';
import '../data/journey_repository.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_motion.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import 'patient_file_screen.dart';

class MissedAncScreen extends StatefulWidget {
  const MissedAncScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<MissedAncScreen> createState() => _MissedAncScreenState();
}

class _MissedAncScreenState extends State<MissedAncScreen> {
  List<MissedContact>? _missed;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = widget.services.session.data;
    final areaId = widget.services.session.user?.areaId;
    if (data == null || areaId == null) return;
    try {
      final rules = widget.services.clinicalRules ?? await ClinicalRules.load();
      final missed = await data.journeys.missed(rules, areaId);
      if (mounted) setState(() => _missed = missed);
    } catch (_) {
      if (mounted && identical(widget.services.session.data, data)) rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag());
    final missed = _missed;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          CurvedHeader(title: l10n.ancMissedTitle),
          const SizedBox(height: 12),
          if (missed != null && missed.isEmpty) EmptyNote(text: l10n.ancMissedNone, icon: Icons.event_available_outlined),
          for (final contact in missed ?? const <MissedContact>[])
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Card(
                child: ListTile(
                  leading: InitialAvatar(contact.woman.name),
                  title: Text(contact.woman.name),
                  subtitle: Text('${l10n.ancWeek(contact.week)} · ${format.format(contact.dueOn)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await Navigator.of(context).push(
                      AppRoutes.screen<void>(PatientFileScreen(services: widget.services, womanId: contact.woman.id)),
                    );
                    if (mounted) await _load();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
