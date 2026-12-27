// M5 FE-4, FE-5: an open emergency stays visible above every screen, with its
// acknowledgement status, while the LHW carries on with other work.
import 'dart:async';

import 'package:flutter/material.dart';

import '../app_services.dart';
import '../data/emergency_repository.dart';
import '../l10n/app_localizations.dart';
import '../screens/emergency_screen.dart';
import '../theme/app_colors.dart';

class EmergencyBanner extends StatefulWidget {
  const EmergencyBanner({super.key, required this.services, required this.onOpen, required this.child});

  final AppServices services;

  /// Opens the emergency screen of an alert.
  final void Function(String alertId) onOpen;
  final Widget child;

  /// Older alerts are counted, so the banner never covers the screen.
  static const int shown = 2;

  @override
  State<EmergencyBanner> createState() => _EmergencyBannerState();
}

class _EmergencyBannerState extends State<EmergencyBanner> {
  Timer? _clock;
  List<EmergencyCase> _cases = const [];

  @override
  void initState() {
    super.initState();
    widget.services.emergencies.addListener(_onAlerts);
    _onAlerts();
  }

  @override
  void dispose() {
    _clock?.cancel();
    widget.services.emergencies.removeListener(_onAlerts);
    super.dispose();
  }

  void _onAlerts() {
    final alerts = widget.services.emergencies;
    setState(() => _cases = [for (final c in alerts.open) if (c.alert.id != alerts.visible) c]);
    // The elapsed time counts on while someone is awaited.
    if (_cases.any((c) => c.acknowledgement == null)) {
      _clock ??= Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    } else {
      _clock?.cancel();
      _clock = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // The same tree with and without a banner, so the screens keep their state.
    return Column(
      children: [
        if (_cases.isNotEmpty) Material(
          color: AppColors.riskRed,
          child: SafeArea(bottom: false, child: Column(children: _rows(context))),
        ),
        Expanded(
          key: const ValueKey('app'),
          child: MediaQuery.removePadding(context: context, removeTop: _cases.isNotEmpty, child: widget.child),
        ),
      ],
    );
  }

  List<Widget> _rows(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final alerts = widget.services.emergencies;
    final more = _cases.length - EmergencyBanner.shown;
    return [
      for (final emergency in _cases.take(EmergencyBanner.shown))
        Semantics(
          button: true,
          child: InkWell(
            key: ValueKey('emergency-banner-${emergency.alert.id}'),
            onTap: () => widget.onOpen(emergency.alert.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.emergency, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.emergencyTitle}: ${emergency.woman?.name ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          acknowledgementText(l10n, alerts, emergency),
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
                        ),
                        if (!emergency.isDelivered)
                          Text(
                            l10n.emergencyNotDelivered,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
                          )
                        else if (emergency.alert.statusCheckedAt case final checked? when emergency.acknowledgement == null)
                          Text(
                            l10n.emergencyLastCheck(clockTime(checked)),
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                  if (emergency.acknowledgement == null) ...[
                    const SizedBox(width: 8),
                    Text(
                      elapsedText(alerts.elapsed(emergency)),
                      style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      if (more > 0)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(l10n.emergencyMore(more), style: theme.textTheme.bodySmall?.copyWith(color: Colors.white)),
        ),
    ];
  }
}
