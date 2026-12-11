import 'dart:async';

import 'package:flutter/material.dart';

import '../app_services.dart';
import '../l10n/app_localizations.dart';
import '../sync/auto_sync.dart';
import '../sync/sync_service.dart';
import '../theme/app_colors.dart';

/// Foreground feedback above the current screen, including forms.
class SyncFeedback extends StatefulWidget {
  const SyncFeedback({super.key, required this.services, required this.child});

  final AppServices services;
  final Widget child;

  /// Call once a local transaction succeeds, before leaving the form.
  static void showQueuedSave(BuildContext context) {
    final feedback = context.findAncestorStateOfType<_SyncFeedbackState>();
    if (feedback != null && feedback.widget.services.autoSync.isKnownOffline) {
      feedback._show(_SyncNotice());
    }
  }

  @override
  State<SyncFeedback> createState() => _SyncFeedbackState();
}

class _SyncNotice {
  const _SyncNotice({this.report});

  /// Null when this notice describes an offline local save.
  final SyncReport? report;
}

class _SyncFeedbackState extends State<SyncFeedback> {
  SyncOutcome? _seenOutcome;
  _SyncNotice? _notice;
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
    if (!widget.services.session.isUnlocked && _notice != null) _dismiss();
  }

  void _onSync() {
    final outcome = widget.services.autoSync.lastOutcome;
    if (identical(outcome, _seenOutcome)) return;
    _seenOutcome = outcome;
    final report = outcome?.report;
    if (!widget.services.session.isUnlocked || report == null) return;
    if (report.pushed == 0 && report.pulled == 0 && report.rejected == 0 && report.held == 0) return;
    _show(_SyncNotice(report: report));
  }

  void _show(_SyncNotice notice) {
    _dismissal?.cancel();
    setState(() => _notice = notice);
    // Count the visible time from the frame that first shows the confirmation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_notice, notice)) {
        _dismissal = Timer(const Duration(seconds: 7), _dismiss);
      }
    });
  }

  void _dismiss() {
    _dismissal?.cancel();
    _dismissal = null;
    setState(() => _notice = null);
  }

  String _message(AppLocalizations l10n, _SyncNotice notice) {
    final report = notice.report;
    if (report == null) return l10n.syncSavedForLater;
    return [
      if (report.pushed > 0) l10n.syncSent,
      if (report.pulled > 0) l10n.syncReceived,
      if (report.rejected > 0) l10n.syncDeliveryRefused,
      if (report.held > 0) l10n.syncReviewPending,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final notice = _notice;
    final l10n = AppLocalizations.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (notice != null) IgnorePointer(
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
                    color: notice.report == null ? AppColors.statusPendingBackground : AppColors.statusSyncedBackground,
                    elevation: 4,
                    shadowColor: AppColors.shadow,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Text(
                        _message(l10n, notice),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: notice.report == null ? AppColors.statusPending : AppColors.statusSynced,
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
