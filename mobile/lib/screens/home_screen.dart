// M2, M3 FE-2: the home screen (final design screen 6). The teal header greets
// the LHW with her name, area and LHW ID and has the settings gear (language,
// Change PIN, lock, sign-out). The sync card over the header's edge shows the
// connection, the records waiting to be sent, when the phone last synced and
// Sync now; records also sync on their own while online (AutoSync) and in the
// background. Records the server refused are counted, and a reminder appears
// when records have waited a day without a sync (LI-8). Then today's work (a new
// registration, the registered women) and the recent visits with their sync
// state.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../app_services.dart';
import '../clinical/clinical_rules.dart';
import '../data/visit_repository.dart';
import '../l10n/app_localizations.dart';
import '../sync/auto_sync.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../widgets/app_cards.dart';
import '../widgets/curved_header.dart';
import '../widgets/field_photo_gallery.dart';
import '../widgets/large_button.dart';
import 'missed_anc_screen.dart';
import 'patient_file_screen.dart';
import 'patient_list_screen.dart';
import 'polio_screen.dart';
import 'register_screen.dart';
import 'settings_screen.dart';
import 'sign_in_again_screen.dart';

/// "Today", "Yesterday" or the date of a visit, from the phone's clock (shown
/// to people only, never used to order records, LI-7).
String visitDay(BuildContext context, DateTime visitedAt, {DateTime? now}) {
  final l10n = AppLocalizations.of(context);
  final local = visitedAt.toLocal();
  final today = now ?? DateTime.now();
  final days = DateTime(today.year, today.month, today.day).difference(DateTime(local.year, local.month, local.day)).inDays;
  if (days == 0) return l10n.dayToday;
  if (days == 1) return l10n.dayYesterday;
  return DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag()).format(local);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// The daily sync reminder appears when records have waited this long (LI-8).
const Duration syncReminderAfter = Duration(days: 1);

/// "Today 10:31", "Yesterday 17:40" or a date, from the phone's clock.
String syncTime(BuildContext context, DateTime at, {DateTime? now}) {
  final time = DateFormat.Hm().format(at.toLocal());
  return '${visitDay(context, at, now: now)} \u2066$time\u2069';
}

class _HomeScreenState extends State<HomeScreen> {
  int _pending = 0;
  int _refused = 0;
  DateTime? _lastSync;
  int? _women;
  List<RecentVisit> _recent = const [];
  bool _online = false;
  bool _busy = false;
  bool _needsSignIn = false;

  /// Women whose last ANC contact was missed (M6 FE-1, SRS FR1.6).
  int _missedAnc = 0;

  /// SMS, calls and notifications are allowed (M5 FE-2); asked for before the first emergency.
  bool _alertsReady = true;

  AppServices get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _online = _services.autoSync.online ?? _services.session.canSync;
    _services.autoSync.addListener(_onAutoSync);
    _refresh();
  }

  @override
  void dispose() {
    _services.autoSync.removeListener(_onAutoSync);
    super.dispose();
  }

  // An automatic sync ran (M3 FE-2): show whether the server was reached and
  // what is still waiting.
  void _onAutoSync() {
    if (!mounted) return;
    final online = _services.autoSync.online;
    if (online != null) setState(() => _online = online);
    _refresh();
  }

  Future<void> _refresh() async {
    // After a lock the database is closed; the lock screen replaces this one.
    final data = _services.session.data;
    if (data == null) return;
    final pending = await data.db.pendingSaveCount();
    final refused = await data.db.refusedCount();
    final lastSync = await data.db.lastSyncAt();
    final user = _services.session.user;
    final isLhw = user?.lhwCode != null;
    final women = isLhw ? (await data.patients.list(areaId: user?.areaId)).length : null;
    final recent = isLhw ? await data.visits.recent(limit: 5) : const <RecentVisit>[];
    final alertsReady = !isLhw || await _services.alertChannels.isReady();
    final rules = _services.clinicalRules ?? await ClinicalRules.load();
    final areaId = user?.areaId;
    final missedAnc = isLhw && areaId != null ? (await data.journeys.missed(rules, areaId)).length : 0;
    if (!mounted) return;
    setState(() {
      _missedAnc = missedAnc;
      _alertsReady = alertsReady;
      _pending = pending;
      _refused = refused;
      _lastSync = lastSync;
      _women = women;
      _recent = recent;
    });
  }

  // Opens a screen; the counts may have changed when it closes.
  Future<void> _open(Route<void> route) async {
    await Navigator.of(context).push(route);
    await _refresh();
  }

  void _showSyncMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 4),
    ));
  }

  Future<void> _sync(AppLocalizations l10n) async {
    setState(() {
      _busy = true;
      _needsSignIn = false;
    });
    try {
      final outcome = await _services.autoSync.run();
      if (!mounted) return;
      switch (outcome.problem) {
        case null:
          break;
        case SyncProblem.needsSignIn:
          _needsSignIn = true;
          _showSyncMessage(l10n.homeSyncNeedsSignIn);
        case SyncProblem.offline:
          _showSyncMessage(l10n.homeSyncOffline);
        case SyncProblem.failed:
          if (outcome.errorCode != 'ACCOUNT_INACTIVE') _showSyncMessage(l10n.syncFailed(outcome.errorCode ?? ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = _services.session;
    final user = session.user;
    if (user == null) return const SizedBox.shrink(); // locked; the app shows the lock screen
    const gap = SizedBox(height: 12);
    const syncCardOverlap = 24.0;
    final place = [?user.areaName, ?user.lhwCode].join(' · ');
    final isUrdu = _services.settings.isUrdu;
    final greetingStyle = theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9));

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          CurvedHeader(
            title: l10n.appTitle,
            titleFontSize: isUrdu ? 25 : 24,
            titleRowDirection: TextDirection.ltr,
            titleLeading: Image.asset('assets/branding/mediqore-mark.png', key: const ValueKey('mediqore-brand-mark'), width: 36, height: 36),
            showBack: false,
            overlap: syncCardOverlap + 8,
            actions: [
              HeaderIconButton(
                icon: const Icon(Icons.settings),
                tooltip: l10n.homeSettingsSection,
                onPressed: () => _open(AppRoutes.screen(SettingsScreen(services: _services))),
              ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.homeGreeting, style: greetingStyle),
                Text(
                  user.displayName(urdu: isUrdu),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontSize: isUrdu ? 22.4 : 20.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (place.isNotEmpty) Text(place, style: greetingStyle),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -syncCardOverlap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _SyncCard(
                online: _online,
                pending: _pending,
                refused: _refused,
                lastSync: _lastSync == null ? l10n.homeNotSyncedYet : l10n.homeLastSync(syncTime(context, _lastSync!)),
                busy: _busy,
                onSync: _busy ? null : () => _sync(l10n),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_pending > 0 && (_lastSync == null || DateTime.now().difference(_lastSync!) >= syncReminderAfter)) ...[
                  NoticeCard(text: l10n.homeSyncReminder(_pending), tone: NoticeTone.attention),
                  gap,
                ],
                if (!session.canSync && !_needsSignIn) ...[NoticeCard(text: l10n.homeSyncNeedsSignIn), gap],
                if (_needsSignIn || !session.canSync) ...[
                  LargeButton(
                    label: l10n.homeSignInAgainButton,
                    icon: Icons.login,
                    onPressed: () => _open(AppRoutes.screen(SignInAgainScreen(services: _services))),
                  ),
                  gap,
                ],
                if (session.lostUnsyncedRecords) ...[NoticeCard(text: l10n.homeLostUnsynced, tone: NoticeTone.problem), gap],
                if (!_alertsReady) ...[
                  NoticeCard(text: l10n.emergencyPermissionsNotice, tone: NoticeTone.attention, icon: Icons.sms_failed_outlined),
                  const SizedBox(height: 8),
                  LargeButton(
                    label: l10n.emergencyPermissionsButton,
                    icon: Icons.verified_user_outlined,
                    secondary: true,
                    onPressed: () async {
                      await _services.alertChannels.askPermissions();
                      if (mounted) await _refresh();
                    },
                  ),
                  gap,
                ],
                if (_missedAnc > 0) ...[
                  Semantics(
                    button: true,
                    child: GestureDetector(
                      onTap: () => _open(AppRoutes.screen(MissedAncScreen(services: _services))),
                      child: NoticeCard(
                        text: l10n.ancMissedHome(_missedAnc),
                        tone: NoticeTone.problem,
                        icon: Icons.event_busy,
                      ),
                    ),
                  ),
                  gap,
                ],
                if (user.lhwCode != null) ...[
                  SectionHeading(l10n.homeTodayTasks),
                  // M2: registration and the patient list work without the internet.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _TaskCard(
                            icon: Icons.person_add_alt_1_outlined,
                            title: l10n.patientsNewButton,
                            subtitle: l10n.homeRegisterHint,
                            onTap: () async {
                              await RegisterScreen.openNew(context, _services);
                              if (mounted) await _refresh();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Builder(
                            builder: (card) => _TaskCard(
                              icon: Icons.monitor_heart_outlined,
                              title: l10n.homePatientsButton,
                              subtitle: _women == null ? '' : l10n.patientsCount(_women!),
                              onTap: () => _open(AppRoutes.fromCard(card, PatientListScreen(services: _services))),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _TaskCard(
                            icon: Icons.vaccines_outlined,
                            title: l10n.polioCampaignsTitle,
                            onTap: () => _open(AppRoutes.form(PolioScreen(services: _services))),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionHeading(l10n.homeFieldPhotos),
                  const FieldPhotoGallery(),
                  const SizedBox(height: 20),
                  SectionHeading(l10n.homeRecentVisits),
                  if (_recent.isEmpty)
                    Card(child: EmptyNote(text: l10n.fileNoVisits, icon: Icons.event_note_outlined))
                  else
                    for (final recent in _recent) ...[
                      Builder(
                        builder: (card) => _RecentVisitCard(
                          recent: recent,
                          onTap: recent.woman == null
                              ? null
                              : () => _open(AppRoutes.fromCard(card, PatientFileScreen(services: _services, womanId: recent.woman!.id))),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The connection, the records waiting and Sync now, over the header's edge.
class _SyncCard extends StatelessWidget {
  const _SyncCard({
    required this.online,
    required this.pending,
    required this.refused,
    required this.lastSync,
    required this.busy,
    required this.onSync,
  });

  final bool online;
  final int pending;

  /// Records the server refused; never "all sent" while there are any.
  final int refused;

  /// "Last synced: …" or "Not synced yet".
  final String lastSync;
  final bool busy;
  final VoidCallback? onSync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (foreground, background, icon) = !online
        ? (AppColors.statusPending, AppColors.statusPendingBackground, Icons.cloud_upload_outlined)
        : pending > 0
        ? (AppColors.statusPending, AppColors.statusPendingBackground, Icons.cloud_upload_outlined)
        : refused > 0
        ? (AppColors.statusProblem, AppColors.statusProblemBackground, Icons.cloud_off_outlined)
        : (AppColors.statusSynced, AppColors.statusSyncedBackground, Icons.cloud_done_outlined);
    return Semantics(
      liveRegion: true,
      child: Card(
        color: AppColors.primarySoft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  // The state's colour and icon change smoothly after a sync.
                  AnimatedContainer(
                    duration: AppMotion.of(context, AppMotion.medium),
                    curve: AppMotion.standard,
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: background, shape: BoxShape.circle),
                    child: AnimatedSwitcher(
                      duration: AppMotion.of(context, AppMotion.medium),
                      child: Icon(icon, key: ValueKey(icon), color: foreground, size: 20),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          online ? l10n.homeOnline : l10n.homeOffline,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          pending > 0
                              ? l10n.homeWaiting(pending)
                              : refused > 0
                              ? l10n.homeRefusedShort(refused)
                              : l10n.homeAllSent,
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                        ),
                        if (pending > 0 && refused > 0)
                          Text(l10n.homeRefusedShort(refused), style: theme.textTheme.bodySmall?.copyWith(color: AppColors.statusProblem)),
                        Text(lastSync, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.mutedText)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Center(
                child: FilledButton.icon(
                  key: const ValueKey('sync'),
                  onPressed: onSync,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: AppColors.primaryAccent,
                    textStyle: theme.textTheme.labelLarge,
                  ),
                  icon: busy
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.sync, size: 20),
                  label: Text(l10n.syncNowButton, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A main task: an icon in a circle, its name and a short line under it.
class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.icon, required this.title, required this.onTap, this.subtitle = ''});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: AppColors.primaryLight,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.primary.withValues(alpha: 0.18),
        highlightColor: AppColors.primary.withValues(alpha: 0.10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: AppColors.primarySoft,
                  child: Icon(icon, size: 22, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(color: AppColors.text, fontWeight: FontWeight.w700),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One recent visit: the woman, the day and BP, and the sync state.
class _RecentVisitCard extends StatelessWidget {
  const _RecentVisitCard({required this.recent, this.onTap});

  final RecentVisit recent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final visit = recent.summary.visit;
    final name = recent.woman?.name ?? '';
    final systolic = visit.systolicBpMmhg;
    final diastolic = visit.diastolicBpMmhg;
    final day = visitDay(context, visit.visitedAt);
    // The BP reads left to right inside the Urdu line.
    final line = systolic == null || diastolic == null ? day : l10n.visitLineBp(day, '\u2066$systolic/$diastolic\u2069');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              InitialAvatar(name, radius: 22),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    Text(line, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.mutedText)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // A long status wraps on a small phone.
              Flexible(flex: 2, child: SyncStatusChip(recent.summary.syncStatus)),
            ],
          ),
        ),
      ),
    );
  }
}
