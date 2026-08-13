import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Service to launch Google Maps navigation from the Rider App.
///
/// URL priority chain:
///   1. google.navigation intent (Android native)
///   2. comgooglemaps:// (iOS native)
///   3. geo: URI (Android fallback)
///   4. https://maps.google.com (browser last resort)
class NavigationService {
  NavigationService._();

  static bool _isValidCoordinate(double lat, double lng) {
    if (lat == 0.0 && lng == 0.0) return false;
    if (lat < -90 || lat > 90) return false;
    if (lng < -180 || lng > 180) return false;
    return true;
  }

  /// Launch Google Maps turn-by-turn navigation to [lat], [lng].
  static Future<void> launchGoogleMaps({
    required BuildContext context,
    required double lat,
    required double lng,
    String label = 'Destination',
  }) async {
    if (!_isValidCoordinate(lat, lng)) {
      if (context.mounted) {
        _showError(context, 'Invalid destination coordinates. Cannot open navigation.');
      }
      return;
    }

    final latStr = lat.toStringAsFixed(6);
    final lngStr = lng.toStringAsFixed(6);
    final encodedLabel = Uri.encodeComponent(label);

    // Priority 1: Android Google Maps navigation intent
    final androidNavUri = Uri.parse('google.navigation:q=$latStr,$lngStr&mode=d');
    if (await canLaunchUrl(androidNavUri)) {
      await launchUrl(androidNavUri);
      return;
    }

    // Priority 2: comgooglemaps scheme (iOS native)
    final iosNavUri = Uri.parse(
      'comgooglemaps://?daddr=$latStr,$lngStr&directionsmode=driving',
    );
    if (await canLaunchUrl(iosNavUri)) {
      await launchUrl(iosNavUri);
      return;
    }

    // Priority 3: geo: URI (universal Android fallback)
    final geoUri = Uri.parse('geo:$latStr,$lngStr?q=$latStr,$lngStr($encodedLabel)');
    if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri);
      return;
    }

    // Priority 4: Browser fallback
    final webUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latStr,$lngStr&travelmode=driving',
    );
    if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
      return;
    }

    if (context.mounted) {
      _showError(context, 'No maps application found. Please install Google Maps.');
    }
  }

  static void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

