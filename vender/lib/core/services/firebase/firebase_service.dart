import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/logger.dart';

final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

class FirebaseService {
  static FirebaseAnalytics get analytics => FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver get observer => FirebaseAnalyticsObserver(analytics: analytics);

  /// Root initializer for all Firebase components
  static Future<void> initialize() async {
    try {
      // Initialize Firebase App
      // In production, GoogleService-Info.plist and google-services.json must be present.
      // We wrap it in a try-catch for Phase 1 setup to allow building without actual files.
      await Firebase.initializeApp();

      // Configure Crashlytics
      FlutterError.onError = (errorDetails) {
        FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
      };
      
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      logger.i('Firebase services initialized successfully.');
    } catch (e) {
      logger.e('Failed to initialize Firebase: $e. Make sure google-services.json / GoogleService-Info.plist is configured.');
    }
  }

  /// Configure Firebase Cloud Messaging (FCM)
  Future<void> setupFCM() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // Request notification permissions (for iOS and Android 13+)
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        logger.i('User granted notification permissions.');
        
        // Fetch FCM token for device registration
        final token = await messaging.getToken();
        logger.i('FCM Registration Token: $token');

        // Setup message handlers
        FirebaseMessaging.onMessage.listen(_onForegroundMessage);
        FirebaseMessaging.onBackgroundMessage(_onBackgroundMessageHandler);
      } else {
        logger.w('User declined or has not accepted notification permissions.');
      }
    } catch (e) {
      logger.e('Error setting up FCM: $e');
    }
  }

  /// Handle foreground messages
  void _onForegroundMessage(RemoteMessage message) {
    logger.i('Received foreground notification message: ${message.messageId}');
    if (message.notification != null) {
      logger.d('Notification Title: ${message.notification!.title}');
      logger.d('Notification Body: ${message.notification!.body}');
    }
  }

  /// Log custom event to analytics
  Future<void> logEvent(String eventName, Map<String, Object>? parameters) async {
    await analytics.logEvent(name: eventName, parameters: parameters);
  }

  /// Log screen view to analytics
  Future<void> logScreenView(String screenName) async {
    await analytics.logScreenView(screenName: screenName);
  }
}

/// Background message handler must be a top-level function
Future<void> _onBackgroundMessageHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized for background processing
  await Firebase.initializeApp();
  logger.i('Handling background message: ${message.messageId}');
}
