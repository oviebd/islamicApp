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

  /// Shows one reminder now.
  Future<void> test();

  /// Drops what was planned and plans [list].
  Future<void> replace(List<Reminder> list);
}

class PhoneReminders implements ReminderRepository {
  PhoneReminders();

  final _plugin = FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> open(void Function(String path) onOpen) async {
    void tapped(NotificationResponse? r) {
      if (r?.payload case final path?) onOpen(path);
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notice'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: tapped,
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

  @override
  Future<void> test() => _plugin.show(
    id: 9999,
    title: 'Reminders work',
    body: 'This is how Sunnah will speak to you.',
    notificationDetails: _details[ReminderKind.quiet],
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
        notificationDetails: _details[r.kind]!,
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

  static const _details = {
    ReminderKind.prayer: NotificationDetails(
      android: AndroidNotificationDetails(
        'prayers',
        'Prayer times',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
    ReminderKind.quiet: NotificationDetails(
      android: AndroidNotificationDetails('quiet', 'Reminders'),
      iOS: DarwinNotificationDetails(),
    ),
    ReminderKind.suhoor: NotificationDetails(
      android: AndroidNotificationDetails(
        'suhoor',
        'Suhoor',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
      iOS: DarwinNotificationDetails(
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    ),
  };
}
