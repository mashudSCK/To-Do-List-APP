// lib/services/notification_service.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/task.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService _instance = NotificationService._();

  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb || _initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOSSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iOSSettings,
    );

    await _plugin.initialize(settings);
    await _requestPermissions();
    await _configureTimezone();

    _initialized = true;
  }

  Future<void> scheduleDueTomorrow(Task task) async {
    if (kIsWeb) return;
    if (task.dueDate == null || task.isCompleted) return;

    await init();

    final remindAt = _reminderTimeFor(task.dueDate!);
    if (remindAt.isBefore(DateTime.now())) return;

    final tzDate = tz.TZDateTime.from(remindAt, tz.local);

    await _plugin.zonedSchedule(
      _notificationId(task.id),
      'Task due tomorrow',
      '"${task.title}" is due tomorrow.',
      tzDate,
      _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: task.id,
    );
  }

  Future<void> cancelForTaskId(String taskId) async {
    if (kIsWeb) return;
    await init();
    await _plugin.cancel(_notificationId(taskId));
  }

  Future<void> rescheduleAll(Iterable<Task> tasks) async {
    if (kIsWeb) return;
    await init();
    await _plugin.cancelAll();

    for (final task in tasks) {
      await scheduleDueTomorrow(task);
    }
  }

  Future<void> _requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _configureTimezone() async {
    tz.initializeTimeZones();
    final localName = DateTime.now().timeZoneName;
    try {
      tz.setLocalLocation(tz.getLocation(localName));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }

  NotificationDetails _notificationDetails() {
    const androidDetails = AndroidNotificationDetails(
      'due_tasks_channel',
      'Due tasks',
      channelDescription: 'Reminders for tasks due tomorrow',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iOSDetails = DarwinNotificationDetails();
    return const NotificationDetails(android: androidDetails, iOS: iOSDetails);
  }

  DateTime _reminderTimeFor(DateTime dueDate) {
    final dueAt = DateTime(dueDate.year, dueDate.month, dueDate.day, 9);
    return dueAt.subtract(const Duration(hours: 24));
  }

  int _notificationId(String taskId) {
    // Stable 32-bit FNV-1a hash for notification IDs.
    const int fnvOffset = 0x811C9DC5;
    const int fnvPrime = 0x01000193;
    int hash = fnvOffset;
    for (final codeUnit in taskId.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * fnvPrime) & 0x7fffffff;
    }
    return hash;
  }
}
