import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationService {
  static const String _locationCacheKey = 'cached_user_location';

  /// Fetches the current location string (e.g. "Lahore, Pakistan").
  /// Returns the cached location if available, otherwise prompts for GPS.
  static Future<String> getCurrentLocation({
    bool promptPermission = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_locationCacheKey);
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    // 2. Otherwise fetch it and wait
    return await _fetchAndCacheLocation(promptPermission: promptPermission);
  }

  static Future<void> setLocation(String locationStr) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_locationCacheKey, locationStr);
  }

  static Future<String> _fetchAndCacheLocation({
    bool promptPermission = false,
  }) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return 'Location Disabled';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (!promptPermission) {
          return 'Select Location';
        }
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return 'Permission Denied';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return 'Permission Denied Forever';
      }

      // Fetch actual position
      Position? position = await getRawPosition(
        promptPermission: promptPermission,
      );
      if (position == null) return 'Location Not Available';

      // Reverse geocode
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        // Extract useful parts, e.g. "Lahore, Pakistan" or "Gulberg, Lahore"
        String city = place.locality ?? place.subAdministrativeArea ?? '';
        String country = place.country ?? '';

        String locationStr = '';
        if (city.isNotEmpty && country.isNotEmpty) {
          locationStr = '$city, $country';
        } else if (city.isNotEmpty) {
          locationStr = city;
        } else if (country.isNotEmpty) {
          locationStr = country;
        } else {
          locationStr = 'Unknown Location';
        }

        // Cache it
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_locationCacheKey, locationStr);

        return locationStr;
      }
    } catch (e) {
      print('Location fetch error: $e');
    }

    return 'Location Not Available';
  }

  /// Gets the raw Position if permissions are granted, otherwise requests them if promptPermission is true.
  static Future<Position?> getRawPosition({
    bool promptPermission = false,
  }) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (!promptPermission) return null;
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }

      if (permission == LocationPermission.deniedForever) return null;

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
    } catch (e) {
      print('Error getting raw position: $e');
      return null;
    }
  }

  /// Gets the raw Position and reverse geocodes it, returning a detailed map.
  static Future<Map<String, dynamic>?> getCurrentLocationDetails({
    bool promptPermission = true,
  }) async {
    try {
      Position? position = await getRawPosition(
        promptPermission: promptPermission,
      );
      if (position == null) return null;

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        String city = place.locality ?? place.subAdministrativeArea ?? '';
        String country = place.country ?? '';
        String adminArea = place.administrativeArea ?? '';

        String address = '';
        if (city.isNotEmpty && adminArea.isNotEmpty) {
          address = '$city, $adminArea';
        } else if (city.isNotEmpty) {
          address = city;
        } else if (country.isNotEmpty) {
          address = country;
        } else {
          address = 'Unknown Location';
        }

        return {
          'lat': position.latitude,
          'lng': position.longitude,
          'city': city,
          'address': address,
        };
      }
    } catch (e) {
      print('Location detail fetch error: $e');
    }
    return null;
  }
}
