// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../data/models/medication_reminder.dart';
import '../data/local/local_storage_service.dart';

class MedicationReminderService {
  static final MedicationReminderService instance = MedicationReminderService._();

  MedicationReminderService._();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        // Handle notification click if needed
      },
    );

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'medication_reminders_channel',
      'Dori Eslatmalari',
      description: 'Dori ichish vaqtini eslatuvchi bildirishnomalar',
      importance: Importance.max,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<bool> requestNotificationPermission() async {
    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      final granted = await androidImplementation.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  int _getNotificationId(String reminderId, int timeIndex) {
    return (reminderId.hashCode ^ timeIndex).abs() & 0x7FFFFFFF;
  }

  Future<void> scheduleReminder(MedicationReminder reminder) async {
    if (!reminder.isActive) return;

    final androidDetails = AndroidNotificationDetails(
      'medication_reminders_channel',
      'Dori Eslatmalari',
      channelDescription: 'Dori ichish vaqtini eslatuvchi bildirishnomalar',
      importance: Importance.max,
      priority: Priority.high,
    );

    final notificationDetails = NotificationDetails(android: androidDetails);

    for (int i = 0; i < reminder.reminderTimes.length; i++) {
      final timeStr = reminder.reminderTimes[i];
      final parts = timeStr.split(':');
      if (parts.length != 2) continue;

      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      final notificationId = _getNotificationId(reminder.id, i);

      try {
        await _notificationsPlugin.zonedSchedule(
          notificationId,
          'Dori ichish vaqtingiz keldi',
          '${reminder.medicineName} — ${reminder.dosage}. ${reminder.instructions ?? ""}',
          _nextInstanceOfTime(hour, minute),
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {
        // Fallback for devices/platforms that do not support exact alarm mode
        await _notificationsPlugin.zonedSchedule(
          notificationId,
          'Dori ichish vaqtingiz keldi',
          '${reminder.medicineName} — ${reminder.dosage}. ${reminder.instructions ?? ""}',
          _nextInstanceOfTime(hour, minute),
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexact,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> cancelReminder(MedicationReminder reminder) async {
    for (int i = 0; i < reminder.reminderTimes.length; i++) {
      final notificationId = _getNotificationId(reminder.id, i);
      await _notificationsPlugin.cancel(notificationId);
    }
  }

  Future<void> rescheduleAllActiveReminders() async {
    try {
      await _notificationsPlugin.cancelAll();
    } catch (_) {}

    final reminders = await LocalStorageService.instance.getMedicationReminders();
    for (final r in reminders) {
      if (r.isActive) {
        await scheduleReminder(r);
      }
    }
  }
}
