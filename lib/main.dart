import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'services/location_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PrathyashaApp());
}

class PrathyashaApp extends StatelessWidget {
  const PrathyashaApp({super.key, this.locationService});

  final LocationService? locationService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prathyasha — Kerala',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AppShell(locationService: locationService),
    );
  }
}
