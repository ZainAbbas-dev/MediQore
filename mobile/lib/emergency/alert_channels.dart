// M5 FE-2, FE-4, FE-5: what the phone itself does in an emergency: SMS and call
// over the cellular network, the alarm tone, and the notification at the
// escalation time limit. Nothing here needs the internet, and nothing is sent
// until the LHW taps a button.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';

/// What the phone said about an SMS sent inside the app.
enum SmsReport { sent, delivered, failed }

/// How an SMS left the app.
enum SmsHandover {
  /// Sent with the LHW's SIM; [AlertChannels.onSmsReport] says how it went.
  inApp,

  /// The permission is off, so the phone's SMS app opened with the text filled in (LI-4).
  smsApp,

  failed,
}

/// A notification on a later day. It names nobody: it shows on the locked phone (LI-8).
typedef Reminder = ({int id, DateTime at, String title, String body});

/// The IDs of reminders start here, above those of the emergency notifications.
const int firstReminderId = 0x10000000;

abstract interface class AlertChannels {
  /// Called with the ID given to [sendSms].
  set onSmsReport(void Function(String id, SmsReport report)? listener);

  /// Asks for the SMS permission if needed, then sends or hands over the text.
  Future<SmsHandover> sendSms(String id, String number, String text);

  /// Calls at once; false when the call permission is off or the call could
  /// not start, so the caller opens the dialer instead.
  Future<bool> call(String number);

  /// Whether the phone has a SIM and a network. True when it cannot tell, so a
  /// button is never held back by mistake.
  Future<bool> hasCellular();

  Future<void> startAlarm();
  Future<void> stopAlarm();

  /// Shows a notification at [at] (M5 FE-5), also while the app is locked or closed.
  Future<void> notifyAt(int id, DateTime at, {required String title, required String body});
  Future<void> cancelNotification(int id);

  /// Replaces the reminders of coming ANC visits (M6 FE-1). They are ordinary
  /// notifications on their own channel, named [channel] in the phone's
  /// settings, and may come a few minutes late.
  Future<void> setReminders(List<Reminder> reminders, {required String channel});

  /// Whether SMS, calls and notifications are all allowed.
  Future<bool> isReady();

  /// Asks for what is missing; opens the phone's settings when Android no longer asks.
  Future<void> askPermissions();
}

class AndroidAlertChannels implements AlertChannels {
  AndroidAlertChannels() {
    _platform.setMethodCallHandler((call) async {
      if (call.method != 'smsReport') return;
      final report = Map<String, Object?>.from(call.arguments as Map);
      _onSmsReport?.call(report['id']! as String, SmsReport.values.byName(report['status']! as String));
    });
  }

  static const _platform = MethodChannel('org.mediqore/emergency');
  static const _permissions = [Permission.sms, Permission.phone, Permission.notification];
  static const int alarmSeconds = 10;

  final _notifications = FlutterLocalNotificationsPlugin();
  Future<void>? _notificationsReady;
  void Function(String, SmsReport)? _onSmsReport;

  @override
  set onSmsReport(void Function(String id, SmsReport report)? listener) => _onSmsReport = listener;

  @override
  Future<SmsHandover> sendSms(String id, String number, String text) async {
    if (await _granted(Permission.sms)) {
      try {
        await _platform.invokeMethod<void>('sendSms', {'id': id, 'number': number, 'text': text});
        return SmsHandover.inApp;
      } on PlatformException catch (error) {
        debugPrint('The SMS could not be handed to Android: ${error.message}');
        return SmsHandover.failed;
      }
    }
    try {
      final opened = await launchUrl(Uri.parse('sms:$number?body=${Uri.encodeComponent(text)}'));
      return opened ? SmsHandover.smsApp : SmsHandover.failed;
    } on PlatformException {
      return SmsHandover.failed;
    }
  }

  Future<bool> _granted(Permission permission) async {
    try {
      return (await permission.request()).isGranted;
    } on PlatformException {
      return false; // another permission question is open
    }
  }

  @override
  Future<bool> call(String number) async {
    if (!await _granted(Permission.phone)) return false;
    try {
      return await FlutterPhoneDirectCaller.callNumber(number) ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> hasCellular() async {
    try {
      return await _platform.invokeMethod<bool>('hasCellular') ?? true;
    } on PlatformException {
      return true;
    }
  }

  @override
  Future<void> startAlarm() => _quietly(() => _platform.invokeMethod('startAlarm', {'seconds': alarmSeconds}));

  @override
  Future<void> stopAlarm() => _quietly(() => _platform.invokeMethod('stopAlarm'));

  // A phone without a vibrator or an alarm tone must not stop the emergency screen.
  Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } on PlatformException catch (error) {
      debugPrint('Emergency channel: ${error.message}');
    }
  }

  Future<void> _prepareNotifications() => _notificationsReady ??= _notifications.initialize(
    settings: const InitializationSettings(android: AndroidInitializationSettings('ic_emergency')),
  );

  @override
  Future<void> setReminders(List<Reminder> reminders, {required String channel}) => _quietly(() async {
    await _prepareNotifications();
    final wanted = {for (final reminder in reminders) reminder.id};
    for (final old in await _notifications.pendingNotificationRequests()) {
      if (old.id >= firstReminderId && !wanted.contains(old.id)) await _notifications.cancel(id: old.id);
    }
    for (final (:id, :at, :title, :body) in reminders) {
      await _notifications.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails('anc_reminders', channel, category: AndroidNotificationCategory.reminder),
        ),
      );
    }
  });

  @override
  Future<void> notifyAt(int id, DateTime at, {required String title, required String body}) => _quietly(() async {
    await _prepareNotifications();
    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'emergency',
          title,
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
        ),
      ),
    );
  });

  @override
  Future<void> cancelNotification(int id) => _quietly(() => _notifications.cancel(id: id));

  @override
  Future<bool> isReady() async {
    for (final permission in _permissions) {
      if (!await permission.isGranted) return false;
    }
    return true;
  }

  @override
  Future<void> askPermissions() async {
    final answers = await _permissions.request();
    if (answers.values.any((status) => status.isPermanentlyDenied)) await openAppSettings();
  }
}
