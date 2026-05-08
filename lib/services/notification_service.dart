import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  bool _enabled = true;

  void setEnabled(bool enabled) => _enabled = enabled;

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
  //canal de notification
    const androidChannel = AndroidNotificationChannel(
      'smart_traveler_channel',
      'Smart Traveler',
      description: 'Notifications Smart Traveler',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('scan_ok'),
      playSound: true,
    );

    await _plugin
        .resolvePlatformSpecificImplementation;
    AndroidFlutterLocalNotificationsPlugin()
        ?.createNotificationChannel(androidChannel);
  }

  Future<void> requestPermission() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation;
      AndroidFlutterLocalNotificationsPlugin()
          ?.requestExactAlarmsPermission();
    } catch (_) {
      // Permission non supportée sur cette version → ignorée
    }
  }

  Future<void> show({
    required String title,
    required String body,
  }) async {
    // Vérification avant envoi
    if (!_enabled) return;

    try {
      await _plugin.show(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'smart_traveler_channel',
            'Smart Traveler',
            channelDescription: 'Notifications Smart Traveler',
            importance: Importance.high,
            priority: Priority.high,
            autoCancel: true,
            onlyAlertOnce: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    } catch (_) {
      // ignore
    }
  }
}