import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/logger_service.dart';

class AppVersionService {
  // Returns true if local app version is supported, false if force update is needed.
  Future<bool> isAppVersionValid() async {
    try {
      // Simulate reading package info / version check
      const currentLocalVersion = '1.0.0';
      // In production, we get this from Firebase Remote Config or an API endpoint
      const minRequiredVersion = '1.0.0'; 
      
      final localParts = currentLocalVersion.split('.').map(int.parse).toList();
      final minParts = minRequiredVersion.split('.').map(int.parse).toList();

      for (var i = 0; i < 3; i++) {
        if (localParts[i] < minParts[i]) {
          return false; // Local version is outdated
        } else if (localParts[i] > minParts[i]) {
          return true; // Local version is newer
        }
      }
      return true;
    } catch (e, stackTrace) {
      Logger.error('Failed to check app version', error: e, stackTrace: stackTrace);
      return true; // Fallback to allow app launch
    }
  }
}

final appVersionServiceProvider = Provider<AppVersionService>((ref) {
  return AppVersionService();
});
