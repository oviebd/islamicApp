import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminders.dart';

abstract interface class ReminderRepository {
  /// Prepares the phone. [onOpen] gets the screen of a tapped reminder.
  Future<void> open(void Function(String path) onOpen);

  /// Shows the question of the phone, once.
  Future<bool> ask();
  Future<bool> allowed();

  /// How many reminders this phone can hold for the app.
  int get limit;

  /// Shows one reminder now.
  Future<void> test();

  /// Drops what was planned and plans [list].
  Future<void> replace(List<Reminder> list);
}

/// "Snooze 9 min" on the suhoor alarm. It works with the app closed.
@pragma('vm:entry-point')
Future<void> onReminderAction(NotificationResponse r) async {
  if (r.actionId != 'snooze') return;
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(settings: PhoneReminders.setup);
  await plugin.zonedSchedule(
    id: 9998,
    scheduledDate: tz.TZDateTime.now(tz.UTC).add(const Duration(minutes: 9)),
    title: 'Suhoor',
    body: 'Nine minutes have passed',
    payload: r.payload,
    notificationDetails: PhoneReminders.details[ReminderKind.suhoor]!,
    androidScheduleMode: AndroidScheduleMode.alarmClock,
  );
}

class PhoneReminders implements ReminderRepository {
  PhoneReminders();

  final _plugin = FlutterLocalNotificationsPlugin();

  static const setup = InitializationSettings(
    android: AndroidInitializationSettings('ic_notice'),
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> open(void Function(String path) onOpen) async {
    void tapped(NotificationResponse? r) {
      if (r == null) return;
      if (r.actionId == 'snooze') {
        onReminderAction(r);
      } else if (r.payload case final path?) {
        onOpen(path);
      }
    }

    await _plugin.initialize(
      settings: setup,
      onDidReceiveNotificationResponse: tapped,
      onDidReceiveBackgroundNotificationResponse: onReminderAction,
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      tapped(launch!.notificationResponse);
    }
  }

  @override
  Future<bool> ask() async =>
      await _android?.requestNotificationsPermission() ??
      await _ios?.requestPermissions(alert: true, sound: true) ??
      false;

  @override
  Future<bool> allowed() async =>
      await _android?.areNotificationsEnabled() ??
      (await _ios?.checkPermissions())?.isEnabled ??
      false;

  /// An iPhone keeps 64 and drops the rest. Some Android phones fail at 500.
  @override
  int get limit => defaultTargetPlatform == TargetPlatform.android ? 300 : 60;

  @override
  Future<void> test() => _plugin.show(
    id: 9999,
    title: 'Reminders work',
    body: 'Reminders from the app will look like this.',
    notificationDetails: details[ReminderKind.quiet],
    payload: '/today',
  );

  @override
  Future<void> replace(List<Reminder> list) async {
    await _plugin.cancelAllPendingNotifications();
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    for (final (i, r) in list.indexed) {
      await _plugin.zonedSchedule(
        id: i,
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        title: r.title,
        body: r.body,
        payload: r.opens,
        notificationDetails: details[r.kind]!,
        androidScheduleMode: !exact
            ? AndroidScheduleMode.inexactAllowWhileIdle
            : r.kind == ReminderKind.suhoor
            ? AndroidScheduleMode.alarmClock
            : AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  @visibleForTesting
  Future<int> planned() async =>
      (await _plugin.pendingNotificationRequests()).length;

  static final details = {
    ReminderKind.prayer: const NotificationDetails(
      android: AndroidNotificationDetails(
        'prayers',
        'Prayer times',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
    ReminderKind.early: const NotificationDetails(
      android: AndroidNotificationDetails(
        'early',
        'Before a prayer or jamaah',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
    ReminderKind.quiet: const NotificationDetails(
      android: AndroidNotificationDetails('quiet', 'Reminders'),
      iOS: DarwinNotificationDetails(),
    ),
    ReminderKind.dhikr: const NotificationDetails(
      android: AndroidNotificationDetails('quiet', 'Reminders'),
      iOS: DarwinNotificationDetails(),
    ),
    ReminderKind.suhoor: NotificationDetails(
      android: AndroidNotificationDetails(
        'suhoor-alarm',
        'Suhoor alarm',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        sound: const UriAndroidNotificationSound(
          'content://settings/system/alarm_alert',
        ),
        // FLAG_INSISTENT: it rings until the person answers it.
        additionalFlags: Int32List.fromList([4]),
        actions: const [
          AndroidNotificationAction('up', 'I am up', showsUserInterface: true),
          AndroidNotificationAction('snooze', 'Snooze 9 min'),
        ],
      ),
      iOS: const DarwinNotificationDetails(
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    ),
  };
}
