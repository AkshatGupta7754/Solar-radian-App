// file: lib/services/location_service.dart

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart'; // for debugPrint

class LocationService {
  static Future<Position> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("Location services are disabled.");
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception("Location permissions are denied.");
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception("Location permissions are permanently denied.");
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  static Future<Map<String, dynamic>> getLocationData() async {
    Position position = await _getCurrentPosition();

    String placeName = "Unknown location";
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        String name = p.name ?? '';
        String locality = p.locality ?? '';
        String country = p.country ?? '';

        // If everything is empty, use fallback
        if (name.isEmpty && locality.isEmpty && country.isEmpty) {
          placeName =
              "${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}";
        } else {
          placeName = "$name, $locality, $country".replaceAll(
            RegExp(r'^, |, ,| ,$'),
            '',
          );
        }
      }
    } catch (e) {
      debugPrint("Reverse geocoding failed: $e");
      // Fallback to coordinates if reverse geocoding fails
      placeName =
          "${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}";
    }

    return {
      "latitude": position.latitude,
      "longitude": position.longitude,
      "placeName": placeName,
    };
  }
}
