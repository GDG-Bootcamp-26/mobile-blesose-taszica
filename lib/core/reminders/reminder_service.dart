import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/task.dart';

//  Shows a local notice at 09:00 on the day a task is due.
//  The notice works on phones and desktop. Web builds get no system notice;
//  the home screen shows a "Due today" strip instead.
class ReminderService {
  ReminderService._();

  static final ReminderService instance = ReminderService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  Future<void> init() async {
    if (kIsWeb || _ready) return;
    try {
      tz_data.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));

      final settings = InitializationSettings(
        android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: const DarwinInitializationSettings(),
        macOS: const DarwinInitializationSettings(),
        windows: const WindowsInitializationSettings(
          appName: 'Taszica',
          appUserModelId: 'com.example.taszica',
          guid: '6f1b9a52-2f2d-4a5b-9a2f-3f7a1c9e4d10',
        ),
      );
      await _plugin.initialize(settings: settings);
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      _ready = true;
    } catch (error) {
      debugPrint('Reminders are not available: $error');
    }
  }

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'task_reminders',
      'Task reminders',
      channelDescription: 'A notice on the day a task is due.',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
  );

  // Replaces the notice for [task]. Removes the old notice first. Then it
  //  adds a new one, unless the task is done, has no due date, or the time
  //  has already passed.
  Future<void> schedule(Task task) async {
    if (kIsWeb || !_ready) return;
    await cancel(task.id);

    final dueDate = task.dueDate;
    if (dueDate == null || task.completed) return;

    final at = DateTime(dueDate.year, dueDate.month, dueDate.day, 9);
    if (!at.isAfter(DateTime.now())) return;

    try {
      await _plugin.zonedSchedule(
        id: task.id,
        title: 'Task due today',
        body: task.title,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (error) {
      debugPrint('Could not schedule a reminder: $error');
    }
  }

  Future<void> cancel(int taskId) async {
    if (kIsWeb || !_ready) return;
    try {
      await _plugin.cancel(id: taskId);
    } catch (error) {
      debugPrint('Could not cancel a reminder: $error');
    }
  }
}
