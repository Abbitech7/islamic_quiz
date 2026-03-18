import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:islamic_quiz/main.dart';
import 'package:islamic_quiz/models/quiz_storage.dart';
import 'package:timezone/timezone.dart' as tz;

Future<void> showNotifications() async {
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'quiz_channel',
    'Quiz Notifications',
    description: 'Reminders to take your daily quiz',
    importance: Importance.max,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  bool playedToday = await QuizStorage.hasPlayedToday();

  if (playedToday) {
    await flutterLocalNotificationsPlugin.cancel(1);
    return;
  }

  await flutterLocalNotificationsPlugin.zonedSchedule(
    1,
    'Islamic Quiz',
    'You missed today’s quiz! Open now to test your knowledge',
    _nextInstanceOfTime(20, 0),
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'quiz_channel',
        'Quiz Notifications',
        channelDescription: 'Reminders to take your daily quiz',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}

tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
  final now = tz.TZDateTime.now(tz.local);
  var scheduledDate = tz.TZDateTime(
    tz.local,
    now.year,
    now.month,
    now.day,
    hour,
    minute,
  );
  if (scheduledDate.isBefore(now)) {
    scheduledDate = scheduledDate.add(const Duration(days: 1));
  }
  return scheduledDate;
}
