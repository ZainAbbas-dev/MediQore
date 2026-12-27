import 'package:mediqore/emergency/alert_channels.dart';

/// The phone's SMS, call, alarm and notification for tests: it records what the
/// app asked for and sends nothing (M5).
class FakeAlertChannels implements AlertChannels {
  final List<({String id, String number, String text})> messages = [];
  final List<String> calls = [];
  final Map<int, DateTime> notifications = {};
  bool cellular = true;
  bool smsAllowed = true;
  bool smsWorks = true;
  bool callAllowed = true;
  bool ready = true;
  bool ringing = false;
  int alarms = 0;
  int asked = 0;
  void Function(String, SmsReport)? _listener;

  @override
  set onSmsReport(void Function(String id, SmsReport report)? listener) => _listener = listener;

  /// Android's report on the last message.
  void report(SmsReport report) => _listener!(messages.last.id, report);

  @override
  Future<SmsHandover> sendSms(String id, String number, String text) async {
    messages.add((id: id, number: number, text: text));
    if (!smsWorks) return SmsHandover.failed;
    return smsAllowed ? SmsHandover.inApp : SmsHandover.smsApp;
  }

  @override
  Future<bool> call(String number) async {
    if (callAllowed) calls.add(number);
    return callAllowed;
  }

  @override
  Future<bool> hasCellular() async => cellular;

  @override
  Future<void> startAlarm() async {
    alarms++;
    ringing = true;
  }

  @override
  Future<void> stopAlarm() async => ringing = false;

  @override
  Future<void> notifyAt(int id, DateTime at, {required String title, required String body}) async => notifications[id] = at;

  @override
  Future<void> cancelNotification(int id) async => notifications.remove(id);

  List<Reminder> reminders = [];

  @override
  Future<void> setReminders(List<Reminder> reminders, {required String channel}) async => this.reminders = reminders;

  @override
  Future<bool> isReady() async => ready;

  @override
  Future<void> askPermissions() async {
    asked++;
    ready = true;
  }
}
