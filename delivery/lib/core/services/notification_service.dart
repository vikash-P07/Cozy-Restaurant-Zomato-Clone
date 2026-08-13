import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/logger_service.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    try {
      // Request permission
      final status = await Permission.notification.request();
      if (status.isGranted) {
        Logger.info('Notification permission granted');
      } else {
        Logger.warning('Notification permission denied or restricted');
      }

      // Local notifications configuration
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (details) {
          Logger.info('Notification clicked: ${details.payload}');
        },
      );

      // Listen to foreground notifications
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        Logger.info('Foreground FCM notification received: ${message.notification?.title}');
        _showLocalNotification(message);
      });

      // Background FCM notification click handler
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        Logger.info('FCM notification opened app: ${message.notification?.title}');
      });

      // Retrieve push token
      final token = await _fcm.getToken();
      Logger.info('FCM Push Token: $token');
    } catch (e, stackTrace) {
      Logger.error('Failed to initialize Notification Service', error: e, stackTrace: stackTrace);
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'cozy_delivery_channel',
      'Delivery Partner Notifications',
      channelDescription: 'Notifications for COZY Delivery Partner app',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const platformDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      platformDetails,
      payload: message.data.toString(),
    );
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
