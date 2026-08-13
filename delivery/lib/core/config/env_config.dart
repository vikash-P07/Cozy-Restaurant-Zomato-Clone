import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

enum AppEnv { development, staging, production }

class EnvConfig {
  static late AppEnv _currentEnv;
  static String? _detectedBaseUrl;

  static Future<void> initialize({String? overrideEnv}) async {
    // Read compile-time environment variable (default to development)
    String envString = overrideEnv ?? const String.fromEnvironment('APP_ENV', defaultValue: 'development');
    
    switch (envString.toLowerCase()) {
      case 'production':
        _currentEnv = AppEnv.production;
        await dotenv.load(fileName: '.env.production');
        break;
      case 'staging':
        _currentEnv = AppEnv.staging;
        await dotenv.load(fileName: '.env.staging');
        break;
      case 'development':
      default:
        _currentEnv = AppEnv.development;
        await dotenv.load(fileName: '.env.development');
        break;
    }

    // Automatically detect current backend configuration if running locally and admin/.env is accessible
    if (!kIsWeb && _currentEnv == AppEnv.development) {
      try {
        final adminEnvFile = File('../admin/.env');
        if (adminEnvFile.existsSync()) {
          final lines = adminEnvFile.readAsLinesSync();
          for (var line in lines) {
            final trimmed = line.trim();
            if (trimmed.startsWith('APP_URL=')) {
              final url = trimmed.substring(8).trim();
              if (url.isNotEmpty) {
                _detectedBaseUrl = '$url/api';
                break;
              }
            }
          }
        }
      } catch (e) {
        // Ignore errors when running on platforms where file access is restricted (e.g. physical device)
      }
    }
  }

  static AppEnv get currentEnv => _currentEnv;

  static String get envName => dotenv.get('ENV_NAME', fallback: 'development');
  static String get baseUrl => _detectedBaseUrl ?? dotenv.get('BASE_URL', fallback: '');
  static String get googleMapsApiKey => dotenv.get('GOOGLE_MAPS_API_KEY', fallback: '');
  static String get jwtSecret => dotenv.get('JWT_SECRET', fallback: '');
  
  static String get firebaseApiKey => dotenv.get('FIREBASE_API_KEY', fallback: '');
  static String get firebaseAppId => dotenv.get('FIREBASE_APP_ID', fallback: '');
  static String get firebaseMessagingSenderId => dotenv.get('FIREBASE_MESSAGING_SENDER_ID', fallback: '');
  static String get firebaseProjectId => dotenv.get('FIREBASE_PROJECT_ID', fallback: '');
}
