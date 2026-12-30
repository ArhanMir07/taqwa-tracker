import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'dart:io';

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    try {
      tz.initializeTimeZones();

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      );

      await _notifications.initialize(settings);

      if (Platform.isAndroid) {
        final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        
        await androidPlugin?.requestNotificationsPermission();
        await androidPlugin?.requestExactAlarmsPermission();
      }
      print("✅ Notifications: Service is Live");
    } catch (e) {
      print("❌ Notifications: Init Error: $e");
    }
  }

  // New method to refresh the routine without needing a "Day Number"
  static Future<void> scheduleDailyRoutine() async {
    await scheduleNextDayReminders(0); // Uses 0 or a default to refresh the 5 times
  }

  static Future<void> scheduleNextDayReminders(int nextDayNumber) async {
    try {
      await cancelAll();

      // If nextDayNumber is 0, we just show "Daily Reminder", otherwise "Day X"
      String prefix = nextDayNumber > 0 ? "Day $nextDayNumber: " : "";

      // Standard Reminders
      await _schedule(id: 1, title: "${prefix}Begin with Barakah", body: "Before the world wakes up… let your heart wake up🌙", hour: 6, minute: 0);
      await _schedule(id: 2, title: "${prefix}⚡Quick soul recharge?", body: "Qur’an time.", hour: 11, minute: 07);
      await _schedule(id: 3, title: "${prefix}💛 Your heart called.", body: "It wants Qur’an.", hour: 17, minute: 0);
      await _schedule(id: 4, title: "${prefix}🤍 End your day cleaner", body: "Than you started.", hour: 19, minute: 0);
      await _schedule(id: 5, title: "${prefix}⭐ Sleep with barakah", body: "Not regrets.", hour: 21, minute: 30);
      
      print("✅ Notifications: 5 Reminders successfully queued locally.");
    } catch (e) {
      print("❌ Notifications: Scheduling failed: $e");
    }
  }

  static Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'quran_plan',
          'Quran Plan Reminders',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  static Future<void> cancelAll() async => await _notifications.cancelAll();
}