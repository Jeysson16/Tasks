import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationsService {
  final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(
        android: androidSettings, iOS: DarwinInitializationSettings());
    await plugin.initialize(initSettings);
  }

  Future<void> showImmediate(int id, String title, String body) async {
    const android = AndroidNotificationDetails('smart_tasks', 'SmartTasks',
        importance: Importance.high, priority: Priority.high);
    const details =
        NotificationDetails(android: android, iOS: DarwinNotificationDetails());
    await plugin.show(id, title, body, details);
  }

  Future<void> scheduleAt(
      int id, String title, String body, DateTime when) async {
    const android = AndroidNotificationDetails('smart_tasks', 'SmartTasks',
        importance: Importance.high, priority: Priority.high);
    const details =
        NotificationDetails(android: android, iOS: DarwinNotificationDetails());
    await plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(when, tz.local),
      details,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> scheduleActivityReminders(
      String activityId, String title, DateTime startAt, int priority) async {
    final offsets = priority == 1
        ? [30, 10, 5]
        : priority == 2
            ? [15, 5]
            : [10];
    var counter = 0;
    for (final minutes in offsets) {
      final when = startAt.subtract(Duration(minutes: minutes));
      if (when.isAfter(DateTime.now())) {
        await scheduleAt(activityId.hashCode + counter, title,
            'Empieza en $minutes minutos', when);
        counter++;
      }
    }
    await scheduleAt(
        activityId.hashCode + 100, title, 'Inicio de actividad', startAt);
  }
}
