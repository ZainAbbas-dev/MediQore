// M1 FE-2: "Emergency: call supervisor" on the lock screen and the PIN reset
// screen, so a lock never blocks an escalation. Check the area's current
// supervisors first and keep the last saved contacts available offline.
import 'package:flutter/material.dart';

import '../app_services.dart';
import '../auth/local_account.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

class EmergencyCallButton extends StatefulWidget {
  const EmergencyCallButton({super.key, required this.services, this.label});

  final AppServices services;

  /// The button text; "Emergency: call supervisor" by default.
  final String? label;

  @override
  State<EmergencyCallButton> createState() => _EmergencyCallButtonState();
}

class _EmergencyCallButtonState extends State<EmergencyCallButton> {
  bool _calling = false;

  Future<void> _call() async {
    if (_calling) return;
    setState(() => _calling = true);
    try {
      await _chooseAndDial();
    } finally {
      if (mounted) setState(() => _calling = false);
    }
  }

  Future<void> _chooseAndDial() async {
    final services = widget.services;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final supervisors = await services.session.emergencySupervisors();
    if (!mounted) return;
    if (supervisors.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.emergencyNoNumber)));
      return;
    }
    final chosen = supervisors.length == 1
        ? supervisors.single
        : await showModalBottomSheet<Supervisor>(
            context: context,
            sheetAnimationStyle: AppMotion.sheet,
            builder: (context) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.emergencyChooseSupervisor, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  for (final supervisor in supervisors)
                    ListTile(
                      leading: const Icon(Icons.call, color: AppColors.statusProblem),
                      title: Text(supervisor.name),
                      subtitle: Text(supervisor.phone, textDirection: TextDirection.ltr),
                      onTap: () => Navigator.of(context).pop(supervisor),
                    ),
                ],
              ),
            ),
          );
    if (chosen == null || !mounted) return;
    if (!await services.dialer.dial(chosen.phone) && messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.emergencyCallFailed(chosen.phone))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: OutlinedButton.icon(
        onPressed: _calling ? null : _call,
        icon: const Icon(Icons.call_outlined, size: 20),
        label: Text(widget.label ?? l10n.emergencyCallButton, textAlign: TextAlign.center),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: Theme.of(context).textTheme.labelLarge,
          foregroundColor: AppColors.statusProblem,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.statusProblem),
        ),
      ),
    );
  }
}
