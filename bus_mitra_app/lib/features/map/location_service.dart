import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Why the location is unavailable, in words that can be shown to the user.
class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Reads the phone's location, asking for permission when needed.
class LocationService {
  const LocationService();

  static const _timeout = Duration(seconds: 10);

  /// Throws [LocationException] if the location cannot be read.
  Future<Position> getCurrentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationException(
          'Location is turned off. Turn it on in your phone settings.',
        );
      }
      await _ensurePermission();
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeout),
      );
    } on LocationException {
      rethrow;
    } on LocationServiceDisabledException {
      // The user declined Android's prompt to improve location accuracy.
      throw const LocationException(
        'Your phone needs its location settings turned on. Try again and '
        'choose "Turn on".',
      );
    } on TimeoutException {
      throw const LocationException(
        'Finding your location took too long. Please try again.',
      );
    } catch (e) {
      debugPrint('Could not get the location: $e');
      throw const LocationException('Could not get your location.');
    }
  }

  Future<void> _ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(
        'BusMitra needs location permission to show where you are.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Location permission is blocked. Allow it for BusMitra in your phone '
        'settings, then try again.',
      );
    }
  }
}
