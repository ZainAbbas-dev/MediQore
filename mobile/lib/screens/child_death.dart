// M6 FE-4: marks a child as deceased. The record stays for the reports, and the
// child gets no more doses, schedules or alerts.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../data/polio_models.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/app_cards.dart';
import '../widgets/sync_feedback.dart';

/// Asks for the date, then for a confirmation. True when it was saved.
Future<bool> recordChildDeath(BuildContext context, AppServices services, PolioChild child) async {
  final l10n = AppLocalizations.of(context);
  final journeys = services.data.journeys;
  final date = await showDatePicker(
    context: context,
    helpText: l10n.childDeathDate,
    initialDate: journeys.today,
    firstDate: child.dateOfBirth,
    lastDate: journeys.today,
  );
  if (date == null || !context.mounted) return false;
  final day = DateFormat.yMMMMd(Localizations.localeOf(context).toLanguageTag()).format(date);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.childDeathTitle),
      content: SingleChildScrollView(child: Text(l10n.childDeathConfirm(child.name, day))),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.actionCancel)),
        TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.childDeathButton)),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;
  try {
    await journeys.recordChildDeath(child.id, date);
  } on Exception {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.journeySaveFailed)));
    return false;
  }
  if (context.mounted) SyncFeedback.showQueuedSave(context);
  return true;
}

/// A child in the mother's file, with the button to mark it as deceased.
class ChildLine extends StatelessWidget {
  const ChildLine({super.key, required this.services, required this.child, required this.onChanged});

  final AppServices services;
  final PolioChild child;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${child.name} · ${child.sex == ChildSex.female ? l10n.polioFemale : l10n.polioMale}'),
        if (child.status == 'deceased')
          StatusPill(
            label: l10n.childDeceased,
            icon: Icons.remove_circle_outline,
            foreground: AppColors.statusOffline,
            background: AppColors.statusOfflineBackground,
          )
        else
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 48), padding: EdgeInsets.zero),
            onPressed: () async {
              if (await recordChildDeath(context, services, child)) onChanged();
            },
            child: Text(l10n.childDeathButton),
          ),
      ],
    );
  }
}
