import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings android =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: android);

    await _plugin.initialize(settings);
  }

  static Future<void> showSongNotification({
    required String title,
    required String artist,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'song_channel',
      'Song Notifications',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: false,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await _plugin.show(
      1,
      '🎧 Now Playing',
      '$title – $artist',
      details,
    );
  }
}
