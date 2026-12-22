import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../data/weather_mock_data.dart';

enum LocationDetectionStatus {
  detecting,
  detected,
  unavailable,
  manual,
}

class DetectedLocation {
  const DetectedLocation({
    required this.status,
    required this.district,
    required this.displayLabel,
    this.isAutoDetected = false,
    this.latitude,
    this.longitude,
  });

  const DetectedLocation.detecting({
    this.district = WeatherMockData.defaultDistrict,
  }) : status = LocationDetectionStatus.detecting,
       displayLabel = 'Detecting location…',
       isAutoDetected = false,
       latitude = null,
       longitude = null;

  const DetectedLocation.unavailable({
    this.district = WeatherMockData.defaultDistrict,
  }) : status = LocationDetectionStatus.unavailable,
       displayLabel = 'Location unavailable — Tap to select',
       isAutoDetected = false,
       latitude = null,
       longitude = null;

  factory DetectedLocation.manual(String district) => DetectedLocation(
    status: LocationDetectionStatus.manual,
    district: district,
    displayLabel: '$district, Kerala',
    isAutoDetected: false,
  );

  final LocationDetectionStatus status;
  final String district;
  final String displayLabel;
  final bool isAutoDetected;
  final double? latitude;
  final double? longitude;
}

/// Coordinates (lat, lng) for all 14 Kerala district headquarters used for
/// instant nearest-district matching (and as a zero-crash Web fallback).
const Map<String, ({double lat, double lng})> kKeralaDistrictCoords = {
  'Thiruvananthapuram': (lat: 8.5241, lng: 76.9366),
  'Kollam': (lat: 8.8932, lng: 76.6141),
  'Pathanamthitta': (lat: 9.2648, lng: 76.7870),
  'Alappuzha': (lat: 9.4981, lng: 76.3388),
  'Kottayam': (lat: 9.5916, lng: 76.5222),
  'Idukki': (lat: 9.8494, lng: 76.9800),
  'Ernakulam': (lat: 9.9816, lng: 76.2999),
  'Thrissur': (lat: 10.5276, lng: 76.2144),
  'Palakkad': (lat: 10.7867, lng: 76.6548),
  'Malappuram': (lat: 11.0510, lng: 76.0711),
  'Kozhikode': (lat: 11.2588, lng: 75.7804),
  'Wayanad': (lat: 11.6854, lng: 76.1320),
  'Kannur': (lat: 11.8745, lng: 75.3704),
  'Kasaragod': (lat: 12.4996, lng: 74.9869),
};

class LocationService {
  const LocationService();

  /// Attempts to read device GPS coordinates and resolve a clean Kerala label
  /// and closest matching district. Always fails gracefully without throwing.
  Future<DetectedLocation> detectCurrentLocation({
    String fallbackDistrict = WeatherMockData.defaultDistrict,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return DetectedLocation.unavailable(district: fallbackDistrict);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return DetectedLocation.unavailable(district: fallbackDistrict);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 6),
        ),
      );

      final nearestDistrict = matchNearestDistrict(
        position.latitude,
        position.longitude,
      );

      String displayLabel = '$nearestDistrict, Kerala';
      String resolvedDistrict = nearestDistrict;

      if (!kIsWeb) {
        try {
          final placemarks = await Geocoding()
              .placemarkFromCoordinates(position.latitude, position.longitude)
              .timeout(const Duration(seconds: 5));
          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            final locality = _firstNonEmpty([
              p.locality,
              p.subLocality,
              p.subAdministrativeArea,
            ]);
            final admin = _firstNonEmpty([
              p.subAdministrativeArea,
              p.administrativeArea,
            ]);

            final textMatch = matchDistrictByText(
              '${p.subAdministrativeArea ?? ''} ${p.locality ?? ''} ${p.subLocality ?? ''}',
            );
            if (textMatch != null) {
              resolvedDistrict = textMatch;
            }

            if (locality != null &&
                admin != null &&
                locality.toLowerCase() != admin.toLowerCase()) {
              displayLabel = '$locality, $admin';
            } else if (locality != null) {
              displayLabel = '$locality, Kerala';
            } else {
              displayLabel = '$resolvedDistrict, Kerala';
            }
          }
        } catch (_) {
          // Reverse geocoding unavailable; keep nearest district fallback.
        }
      }

      return DetectedLocation(
        status: LocationDetectionStatus.detected,
        district: resolvedDistrict,
        displayLabel: displayLabel,
        isAutoDetected: true,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return DetectedLocation.unavailable(district: fallbackDistrict);
    }
  }

  static String? matchDistrictByText(String raw) {
    final lower = raw.toLowerCase();
    for (final district in WeatherMockData.keralaDistricts) {
      if (lower.contains(district.toLowerCase())) {
        return district;
      }
    }
    if (lower.contains('calicut')) return 'Kozhikode';
    if (lower.contains('cochin') || lower.contains('kochi')) return 'Ernakulam';
    if (lower.contains('trivandrum')) return 'Thiruvananthapuram';
    if (lower.contains('trichur')) return 'Thrissur';
    if (lower.contains('alleppey')) return 'Alappuzha';
    if (lower.contains('palghat')) return 'Palakkad';
    if (lower.contains('cannanore')) return 'Kannur';
    if (lower.contains('quilon')) return 'Kollam';
    if (lower.contains('kondotty') || lower.contains('manjeri')) {
      return 'Malappuram';
    }
    if (lower.contains('meppadi') || lower.contains('kalpetta')) {
      return 'Wayanad';
    }
    return null;
  }

  static String matchNearestDistrict(double lat, double lng) {
    var best = WeatherMockData.defaultDistrict;
    var bestDist = double.infinity;
    kKeralaDistrictCoords.forEach((district, coord) {
      final d = _haversineKm(lat, lng, coord.lat, coord.lng);
      if (d < bestDist) {
        bestDist = d;
        best = district;
      }
    });
    return best;
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _toRad(double deg) => deg * math.pi / 180.0;

  static String? _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }
}
