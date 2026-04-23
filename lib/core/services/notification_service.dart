import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
        macOS: DarwinInitializationSettings(),
      );

      await _plugin.initialize(settings);
      _initialized = true;
    } catch (_) {
      assert(() {
        debugPrint('[NotificationService] initialization skipped');
        return true;
      }());
    }
  }

  Future<void> showReminderNotification({
    required int id,
    required String title,
    required String body,
    String payload = '',
  }) async {
    await initialize();
    if (!_initialized) {
      return;
    }

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'likealocal_reminders',
        'LikeALocal Reminders',
        channelDescription: 'Nearby place alerts and saved reminder updates',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
    );

    await _plugin.show(id, title, body, notificationDetails, payload: payload);
  }
}
