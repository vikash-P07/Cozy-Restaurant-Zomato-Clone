import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:dio/dio.dart';
import '../../utils/logger.dart';

final mapsServiceProvider = Provider<MapsService>((ref) {
  return MapsService();
});

class MapsService {
  static const String googleMapsApiKeyAndroid = 'AIzaSyBHyZ5jwaQb6RNwfWcLLlGt-eIK1KNnhxA';
  static const String googleMapsApiKeyIOS = 'AIzaSyBHyZ5jwaQb6RNwfWcLLlGt-eIK1KNnhxA';

  /// Get current coordinates using Geolocator
  Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        logger.w('Location services are disabled.');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          logger.w('Location permissions are denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        logger.w('Location permissions are permanently denied, we cannot request permissions.');
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      logger.e('Error getting current location: $e');
      return null;
    }
  }

  /// Get street address from geographic coordinates (Reverse Geocoding)
  Future<String?> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        final street = placemark.street ?? '';
        final subLocality = placemark.subLocality ?? '';
        final locality = placemark.locality ?? '';
        final postalCode = placemark.postalCode ?? '';
        final administrativeArea = placemark.administrativeArea ?? '';
        final country = placemark.country ?? '';
        
        return '$street, $subLocality, $locality, $postalCode, $administrativeArea, $country';
      }
      return null;
    } catch (e) {
      logger.e('Error in reverse geocoding: $e');
      return null;
    }
  }

  /// Get coordinates from street address (Geocoding)
  Future<Location?> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        return locations.first;
      }
      return null;
    } catch (e) {
      logger.e('Error in geocoding address: $e');
      return null;
    }
  }

  /// Fetches polyline points between origin and destination using Google Directions API
  Future<List<LatLng>> fetchRoutePoints(LatLng origin, LatLng destination) async {
    try {
      final dio = Dio();
      final url = 'https://maps.googleapis.com/maps/api/directions/json'
          '?origin=${origin.latitude},${origin.longitude}'
          '&destination=${destination.latitude},${destination.longitude}'
          '&key=$googleMapsApiKeyAndroid';
          
      final response = await dio.get(url);
      if (response.statusCode == 200 && response.data['status'] == 'OK') {
        final routes = response.data['routes'] as List;
        if (routes.isNotEmpty) {
          final pointsEncoded = routes[0]['overview_polyline']['points'] as String;
          return _decodePolyline(pointsEncoded);
        }
      }
    } catch (e) {
      logger.e('Error fetching route points from Directions API: $e');
    }
    return [];
  }

  /// Decodes encoded Google Polyline string into a list of LatLng coordinates
  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }
}
