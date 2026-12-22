import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../data/weather_mock_data.dart';
import '../models/weather_alert.dart';
import 'location_service.dart';

class WeatherFetchResult {
  const WeatherFetchResult({
    required this.weather,
    required this.isLive,
  });

  final DistrictWeather weather;
  final bool isLive;
}

/// Live Open-Meteo weather fetcher (free, no API key required) for all 14
/// Kerala districts with automatic in-memory caching and graceful offline fallback.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client;

  final http.Client? _client;
  final Map<String, WeatherFetchResult> _cache = {};

  static AlertLevel alertLevelFromRainfallMm(double mm) {
    if (mm >= 204.5) return AlertLevel.red;
    if (mm >= 115.6) return AlertLevel.orange;
    if (mm >= 64.5) return AlertLevel.yellow;
    return AlertLevel.green;
  }

  static String conditionFromWmoCode(int code) {
    if (code == 0) return 'Clear Sky';
    if (code == 1 || code == 2) return 'Partly Cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Mist / Fog';
    if (code >= 51 && code <= 57) return 'Light Drizzle';
    if (code >= 61 && code <= 63) return 'Moderate Rain';
    if (code == 65 || code == 67) return 'Heavy Rain';
    if (code >= 80 && code <= 81) return 'Rain Showers';
    if (code == 82) return 'Very Heavy Rain';
    if (code >= 95) return 'Thunderstorm';
    return 'Passing Showers';
  }

  static String iconKeyFromWmoCode(int code) {
    if (code >= 95 || code == 65 || code == 82) return 'storm';
    if (code >= 61 && code <= 67 || code >= 80) return 'rain';
    if (code >= 51 && code <= 57) return 'drizzle';
    return 'cloudy';
  }

  Future<WeatherFetchResult> fetchForDistrict(
    String district, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cache.containsKey(district)) {
      return _cache[district]!;
    }

    final fallback = WeatherMockData.forDistrict(district);
    final coords = kKeralaDistrictCoords[district] ??
        kKeralaDistrictCoords[WeatherMockData.defaultDistrict]!;

    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': coords.lat.toStringAsFixed(4),
      'longitude': coords.lng.toStringAsFixed(4),
      'current': 'temperature_2m,relative_humidity_2m,precipitation,weather_code,wind_speed_10m',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max',
      'forecast_days': '5',
      'timezone': 'Asia/Kolkata',
    });

    final client = _client ?? http.Client();
    final shouldClose = _client == null;

    try {
      final response = await client
          .get(uri)
          .timeout(const Duration(seconds: 7));
      if (response.statusCode != 200) {
        return WeatherFetchResult(weather: fallback, isLive: false);
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final current = json['current'] as Map<String, dynamic>?;
      final daily = json['daily'] as Map<String, dynamic>?;
      if (current == null || daily == null) {
        return WeatherFetchResult(weather: fallback, isLive: false);
      }

      final temp = (current['temperature_2m'] as num?)?.round() ??
          fallback.temperatureC;
      final humidity = (current['relative_humidity_2m'] as num?)?.round() ??
          fallback.humidityPercent;
      final wind =
          (current['wind_speed_10m'] as num?)?.round() ?? fallback.windKmh;
      final wmoCode = (current['weather_code'] as num?)?.toInt() ?? 2;

      final times = (daily['time'] as List<dynamic>? ?? []);
      final codes = (daily['weather_code'] as List<dynamic>? ?? []);
      final maxTemps = (daily['temperature_2m_max'] as List<dynamic>? ?? []);
      final minTemps = (daily['temperature_2m_min'] as List<dynamic>? ?? []);
      final precipSums = (daily['precipitation_sum'] as List<dynamic>? ?? []);
      final precipProbs =
          (daily['precipitation_probability_max'] as List<dynamic>? ?? []);

      final todayRainMm = precipSums.isNotEmpty
          ? (precipSums.first as num?)?.toDouble() ?? fallback.rainfall24hMm
          : fallback.rainfall24hMm;
      final liveLevel = alertLevelFromRainfallMm(todayRainMm);

      final forecast = <ForecastDay>[];
      final dateFmt = DateFormat('d MMM');
      final dayFmt = DateFormat('EEE');

      for (var i = 0; i < times.length && i < 5; i++) {
        final dt = DateTime.tryParse(times[i].toString()) ?? DateTime.now();
        final rainSum = i < precipSums.length
            ? (precipSums[i] as num?)?.toDouble() ?? 0.0
            : 0.0;
        final prob = i < precipProbs.length
            ? (precipProbs[i] as num?)?.round() ?? 0
            : 0;
        final code = i < codes.length ? (codes[i] as num?)?.toInt() ?? 2 : 2;
        final high = i < maxTemps.length
            ? (maxTemps[i] as num?)?.round() ?? temp
            : temp;
        final low = i < minTemps.length
            ? (minTemps[i] as num?)?.round() ?? (temp - 4)
            : (temp - 4);

        forecast.add(
          ForecastDay(
            dayLabel: i == 0 ? 'Today' : dayFmt.format(dt),
            dateLabel: dateFmt.format(dt),
            condition: conditionFromWmoCode(code),
            iconKey: iconKeyFromWmoCode(code),
            highC: high,
            lowC: low,
            rainChancePercent: prob.clamp(0, 100),
            alertLevel: alertLevelFromRainfallMm(rainSum),
          ),
        );
      }

      final updatedLabel =
          'Live • ${DateFormat('d MMM, h:mm a').format(DateTime.now())}';

      final liveWeather = DistrictWeather(
        district: fallback.district,
        zoneNote: fallback.zoneNote,
        alertLevel: liveLevel,
        temperatureC: temp,
        condition: conditionFromWmoCode(wmoCode),
        rainfall24hMm: todayRainMm,
        windKmh: wind,
        humidityPercent: humidity,
        lastUpdated: updatedLabel,
        advisorySummary: liveLevel == AlertLevel.green
            ? 'Live Open-Meteo telemetry: No severe rain threshold crossed for $district. Local advisories still apply.'
            : 'Live Open-Meteo telemetry indicates ${liveLevel.badgeLabel} rainfall (${todayRainMm.toStringAsFixed(1)} mm/24h). Stay alert and check KSDMA bulletins.',
        forecast: forecast.isEmpty ? fallback.forecast : forecast,
        hazards: fallback.hazards,
      );

      final result = WeatherFetchResult(weather: liveWeather, isLive: true);
      _cache[district] = result;
      return result;
    } catch (_) {
      return WeatherFetchResult(weather: fallback, isLive: false);
    } finally {
      if (shouldClose) {
        client.close();
      }
    }
  }
}
