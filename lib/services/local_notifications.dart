import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../notifications_sync.dart';

/// Schedules on-device reminders (birthday / anniversary /
/// remembrance) at 9am on the day, and 9am [leadDays] before when the
/// lead is > 0. No-op on web (in-app centre still shows them) and in
/// tests. Permission is requested lazily on first schedule.
class LocalReminderService {
  LocalReminderService._();
  static final instance = LocalReminderService._();
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<bool> _init() async {
    if (kIsWeb) return false;
    if (_ready) return true;
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Karachi'));
    } catch (_) {
      // Fall back to the default (UTC) location; times stay 9am-ish.
    }
    try {
      _ready = await _plugin.initialize(
            settings: const InitializationSettings(
              android: AndroidInitializationSettings('@mipmap/ic_launcher'),
              iOS: DarwinInitializationSettings(),
            ),
          ) ??
          false;
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (_) {
      _ready = false;
    }
    return _ready;
  }

  /// Re-schedule all reminder notifications from scratch (idempotent:
  /// cancels previous family reminders first).
  Future<int> scheduleReminders(
    List<AppNotification> reminders, {
    required String Function(AppNotification) titleFor,
    required String Function(AppNotification) bodyFor,
    int leadDays = 7,
  }) async {
    if (!await _init()) return 0;
    var scheduled = 0;
    try {
      await _plugin.cancelAll();
      final now = DateTime.now();
      for (final n in reminders) {
        if (n.daysAway == null) continue;
        final day = DateTime(now.year, now.month, now.day)
            .add(Duration(days: n.daysAway!));
        for (final when in [
          if (leadDays > 0 && n.daysAway! >= leadDays)
            day.subtract(Duration(days: leadDays)),
          day,
        ]) {
          final at = DateTime(when.year, when.month, when.day, 9);
          if (!at.isAfter(now)) continue;
          await _plugin.zonedSchedule(
            id: (n.id.hashCode ^ at.day ^ at.month).abs() % 1000000,
            title: titleFor(n),
            body: bodyFor(n),
            scheduledDate: tz.TZDateTime.from(at, tz.local),
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'family_reminders',
                'Family reminders',
                channelDescription:
                    'Birthdays, anniversaries and remembrance days',
                importance: Importance.defaultImportance,
              ),
              iOS: DarwinNotificationDetails(),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
          scheduled++;
        }
      }
    } catch (_) {
      // Scheduling is best-effort; the in-app centre is the source.
    }
    return scheduled;
  }
}
