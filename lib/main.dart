import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'services/location_service.dart';
import 'services/weather_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PrathyashaApp());
}

class PrathyashaApp extends StatefulWidget {
  const PrathyashaApp({
    super.key,
    this.locationService,
    this.weatherService,
  });

  final LocationService? locationService;
  final WeatherService? weatherService;

  @override
  State<PrathyashaApp> createState() => _PrathyashaAppState();
}

class _PrathyashaAppState extends State<PrathyashaApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prathyasha — Kerala',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: AppShell(
        locationService: widget.locationService,
        weatherService: widget.weatherService,
        isDarkMode: _isDarkMode,
        onToggleTheme: () => setState(() => _isDarkMode = !_isDarkMode),
      ),
    );
  }
}
