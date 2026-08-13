import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../features/home/data/home_models.dart';

class LocationService {
  Future<AddressModel> getCurrentAddress() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return _getFallbackAddress('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return _getFallbackAddress('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return _getFallbackAddress('Location permissions are permanently denied.');
    }

    Position? position;

    // 1. Try fast last known position first
    try {
      position = await Geolocator.getLastKnownPosition();
    } catch (e) {
      debugPrint('Error getting last known position: $e');
    }

    // 2. If no last known position, get current position with generous timeout and medium accuracy
    if (position == null) {
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 12),
          ),
        );
      } catch (e) {
        debugPrint('Error getting current position: $e');
        try {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.lowest,
              timeLimit: Duration(seconds: 8),
            ),
          );
        } catch (_) {}
      }
    }

    if (position == null) {
      return _getFallbackAddress('Could not obtain GPS coordinates.');
    }

    // 3. Perform reverse geocoding with fallback to raw Lat/Lng
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 5));

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        final String city = place.locality ?? place.subAdministrativeArea ?? place.administrativeArea ?? 'City';
        final String pincode = place.postalCode ?? '';
        final String street = place.street ?? place.name ?? '';
        final String subLocality = place.subLocality ?? '';
        
        final List<String> addressParts = [
          if (street.isNotEmpty && street != place.name) street,
          if (subLocality.isNotEmpty) subLocality,
          if (city.isNotEmpty) city,
          if (pincode.isNotEmpty) pincode,
        ];

        final String formatted = addressParts.isNotEmpty
            ? addressParts.join(', ')
            : '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';

        return AddressModel(
          city: city.isNotEmpty ? city : 'Current Area',
          pincode: pincode,
          formattedAddress: formatted,
          latitude: position.latitude,
          longitude: position.longitude,
          tag: 'Current Location',
        );
      }
    } catch (e) {
      debugPrint('Geocoding error: $e');
    }

    // If reverse geocoding failed, return actual detected GPS coordinates
    return AddressModel(
      city: 'Detected Area',
      pincode: '',
      formattedAddress: 'GPS: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
      latitude: position.latitude,
      longitude: position.longitude,
      tag: 'Current GPS',
    );
  }

  AddressModel _getFallbackAddress(String reason) {
    return AddressModel(
      city: 'Mumbai',
      pincode: '400053',
      formattedAddress: 'Flat 402, Shiv Link Apartment, Andheri West, Mumbai, 400053',
      latitude: 19.1136,
      longitude: 72.8697,
      tag: 'Default Location',
    );
  }
}

