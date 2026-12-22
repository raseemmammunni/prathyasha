import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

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
    this.exactAddress,
    this.accuracyMeters,
  });

  const DetectedLocation.detecting({
    this.district = WeatherMockData.defaultDistrict,
  }) : status = LocationDetectionStatus.detecting,
       displayLabel = 'Detecting exact location…',
       isAutoDetected = false,
       latitude = null,
       longitude = null,
       exactAddress = null,
       accuracyMeters = null;

  const DetectedLocation.unavailable({
    this.district = WeatherMockData.defaultDistrict,
  }) : status = LocationDetectionStatus.unavailable,
       displayLabel = 'Location unavailable — Tap to select',
       isAutoDetected = false,
       latitude = null,
       longitude = null,
       exactAddress = null,
       accuracyMeters = null;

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
  final String? exactAddress;
  final double? accuracyMeters;

  String? get formattedCoords {
    final lat = latitude;
    final lng = longitude;
    if (lat == null || lng == null) return null;
    final ns = lat >= 0 ? 'N' : 'S';
    final ew = lng >= 0 ? 'E' : 'W';
    return '${lat.abs().toStringAsFixed(4)}° $ns, ${lng.abs().toStringAsFixed(4)}° $ew';
  }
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

  /// Attempts to read high-accuracy device GPS coordinates and resolve the exact
  /// street/area/locality address (on both Web and mobile) plus the closest
  /// matching Kerala district. Always fails gracefully without throwing.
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

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (_) {
        // If high-accuracy GPS times out indoors, fall back to last known fix.
        try {
          position = await Geolocator.getLastKnownPosition();
        } catch (_) {
          position = null;
        }
      }

      if (position == null) {
        return DetectedLocation.unavailable(district: fallbackDistrict);
      }

      final lat = position.latitude;
      final lng = position.longitude;
      final nearestDistrict = matchNearestDistrict(lat, lng);

      String displayLabel = '$nearestDistrict, Kerala';
      String? exactAddress;
      String resolvedDistrict = nearestDistrict;

      // 1. On mobile/desktop native, try platform reverse geocoding first.
      if (!kIsWeb) {
        try {
          final placemarks = await Geocoding()
              .placemarkFromCoordinates(lat, lng)
              .timeout(const Duration(seconds: 5));
          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            final parts = _dedupeParts([
              p.street,
              p.subLocality,
              p.locality,
              p.subAdministrativeArea,
              p.postalCode,
            ]);
            final textMatch = matchDistrictByText(
              '${p.subAdministrativeArea ?? ''} ${p.locality ?? ''} ${p.subLocality ?? ''}',
            );
            if (textMatch != null) {
              resolvedDistrict = textMatch;
            }
            if (parts.isNotEmpty) {
              exactAddress = parts.join(', ');
              displayLabel = exactAddress;
            }
          }
        } catch (_) {
          // Fall through to Nominatim reverse geocoding below.
        }
      }

      // 2. On Web (Chrome) or if native geocoding returned nothing, use
      //    OpenStreetMap Nominatim for exact street/area/postcode resolution.
      if (exactAddress == null) {
        final nominatim = await _reverseGeocodeNominatim(lat, lng);
        if (nominatim != null) {
          resolvedDistrict = nominatim.district ?? resolvedDistrict;
          exactAddress = nominatim.exactAddress;
          displayLabel = nominatim.displayLabel;
        }
      }

      return DetectedLocation(
        status: LocationDetectionStatus.detected,
        district: resolvedDistrict,
        displayLabel: displayLabel,
        isAutoDetected: true,
        latitude: lat,
        longitude: lng,
        exactAddress: exactAddress,
        accuracyMeters: position.accuracy > 0 ? position.accuracy : null,
      );
    } catch (_) {
      return DetectedLocation.unavailable(district: fallbackDistrict);
    }
  }

  Future<({String displayLabel, String exactAddress, String? district})?>
  _reverseGeocodeNominatim(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=jsonv2&lat=$lat&lon=$lng&zoom=18&addressdetails=1',
      );
      final resp = await http
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Accept-Language': 'en',
            },
          )
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode != 200) return null;

      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final address = data['address'] as Map<String, dynamic>?;
      final rawDisplay = data['display_name'] as String?;

      if (address == null) {
        if (rawDisplay != null && rawDisplay.trim().isNotEmpty) {
          final cleaned = rawDisplay.trim();
          return (
            displayLabel: cleaned,
            exactAddress: cleaned,
            district: matchDistrictByText(cleaned),
          );
        }
        return null;
      }

      final parts = _dedupeParts([
        address['road'] as String?,
        address['neighbourhood'] as String?,
        address['suburb'] as String?,
        address['village'] as String?,
        address['town'] as String?,
        address['city'] as String?,
        address['state_district'] as String?,
        address['postcode'] as String?,
      ]);

      final matchText = [
        address['state_district'] as String? ?? '',
        address['county'] as String? ?? '',
        address['city'] as String? ?? '',
        address['town'] as String? ?? '',
        address['village'] as String? ?? '',
        address['suburb'] as String? ?? '',
      ].join(' ');

      final exact = parts.isNotEmpty
          ? parts.join(', ')
          : (rawDisplay?.trim() ?? '');
      if (exact.isEmpty) return null;

      return (
        displayLabel: exact,
        exactAddress: exact,
        district: matchDistrictByText(matchText),
      );
    } catch (_) {
      return null;
    }
  }

  static List<String> _dedupeParts(List<String?> raw) {
    final result = <String>[];
    final seen = <String>{};
    for (final item in raw) {
      if (item == null) continue;
      final trimmed = item.trim();
      if (trimmed.isEmpty) continue;
      final key = trimmed.toLowerCase();
      if (seen.add(key)) {
        result.add(trimmed);
      }
    }
    return result;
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
}
