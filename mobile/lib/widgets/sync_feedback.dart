import 'dart:async';

import 'package:flutter/material.dart';

import '../app_services.dart';
import '../l10n/app_localizations.dart';
import '../sync/auto_sync.dart';
import '../sync/sync_service.dart';
import '../theme/app_colors.dart';

/// A foreground sync confirmation above the current screen, including forms.
class SyncFeedback extends StatefulWidget {
  const SyncFeedback({super.key, required this.services, required this.child});

  final AppServices services;
  final Widget child;

  @override
  State<SyncFeedback> createState() => _SyncFeedbackState();
}

class _SyncFeedbackState extends State<SyncFeedback> {
  SyncOutcome? _seenOutcome;
  SyncReport? _report;
  Timer? _dismissal;

  @override
  void initState() {
    super.initState();
    _seenOutcome = widget.services.autoSync.lastOutcome;
    widget.services.autoSync.addListener(_onSync);
    widget.services.session.addListener(_onSessionChange);
  }

  @override
  void dispose() {
    _dismissal?.cancel();
    widget.services.autoSync.removeListener(_onSync);
    widget.services.session.removeListener(_onSessionChange);
    super.dispose();
  }

  void _onSessionChange() {
    if (!widget.services.session.isUnlocked && _report != null) _dismiss();
  }

  void _onSync() {
    final outcome = widget.services.autoSync.lastOutcome;
    if (identical(outcome, _seenOutcome)) return;
    _seenOutcome = outcome;
    final report = outcome?.report;
    if (!widget.services.session.isUnlocked || report == null) return;
    if (report.pushed == 0 && report.pulled == 0 && report.rejected == 0 && report.held == 0) return;

    _dismissal?.cancel();
    setState(() => _report = report);
    // Count the visible time from the frame that first shows the confirmation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_report, report)) {
        _dismissal = Timer(const Duration(seconds: 7), _dismiss);
      }
    });
  }

  void _dismiss() {
    _dismissal?.cancel();
    _dismissal = null;
    setState(() => _report = null);
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    final l10n = AppLocalizations.of(context);
    final message = [
      if ((report?.pushed ?? 0) > 0) l10n.syncSent,
      if ((report?.pulled ?? 0) > 0) l10n.syncReceived,
      if ((report?.rejected ?? 0) > 0) l10n.syncDeliveryRefused,
      if ((report?.held ?? 0) > 0) l10n.syncReviewPending,
    ].join(' · ');

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (message.isNotEmpty) IgnorePointer(
          child: SafeArea(
            minimum: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 272),
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  child: Material(
                    key: const ValueKey('sync-feedback'),
                    color: AppColors.syncFeedbackBackground,
                    elevation: 4,
                    shadowColor: AppColors.shadow,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.syncFeedbackText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
