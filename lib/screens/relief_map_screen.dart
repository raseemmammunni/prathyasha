import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/community_hub.dart';
import '../services/emergency_actions.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/status_pill.dart';

class ReliefMapScreen extends StatefulWidget {
  const ReliefMapScreen({super.key, required this.detectedLocation});

  final DetectedLocation detectedLocation;

  @override
  State<ReliefMapScreen> createState() => _ReliefMapScreenState();
}

class _ReliefMapScreenState extends State<ReliefMapScreen> {
  String _selectedFilter = 'All';
  ReliefMapPin? _selectedPin = CommunityMockData.mapPins.first;

  List<ReliefMapPin> get _filteredPins {
    if (_selectedFilter == 'All') return CommunityMockData.mapPins;
    return CommunityMockData.mapPins
        .where((p) => p.category == _selectedFilter)
        .toList();
  }

  Color _pinColor(String category) => switch (category) {
    'Hospital' => AppColors.emergencyRed,
    'Camp' => AppColors.navy,
    'Meals' => AppColors.green,
    _ => AppColors.amber,
  };

  IconData _pinIcon(String category) => switch (category) {
    'Hospital' => Icons.local_hospital_rounded,
    'Camp' => Icons.night_shelter_rounded,
    'Meals' => Icons.bento_rounded,
    _ => Icons.location_on_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final districtCoord =
        kKeralaDistrictCoords[widget.detectedLocation.district] ??
        kKeralaDistrictCoords['Kozhikode']!;
    final center = LatLng(
      widget.detectedLocation.latitude ?? districtCoord.lat,
      widget.detectedLocation.longitude ?? districtCoord.lng,
    );
    final pins = _filteredPins;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kerala Relief Map'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Hospital', 'Camp', 'Meals'].map((cat) {
                  final selected = _selectedFilter == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.navy,
                      backgroundColor: AppColors.background,
                      side: BorderSide(
                        color: selected ? AppColors.navy : AppColors.border,
                      ),
                      labelStyle: theme.textTheme.labelSmall?.copyWith(
                        color: selected ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => setState(() {
                        _selectedFilter = cat;
                        final next = _filteredPins;
                        if (next.isNotEmpty) _selectedPin = next.first;
                      }),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 11.2,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'org.prathyasha.prathyasha',
                    ),
                    MarkerLayer(
                      markers: pins.map((pin) {
                        final isSelected = _selectedPin?.id == pin.id;
                        final color = _pinColor(pin.category);
                        return Marker(
                          point: LatLng(pin.latitude, pin.longitude),
                          width: isSelected ? 52 : 42,
                          height: isSelected ? 52 : 42,
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedPin = pin),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: isSelected ? 3 : 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                _pinIcon(pin.category),
                                color: Colors.white,
                                size: isSelected ? 24 : 19,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                if (_selectedPin != null)
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 16,
                    child: SafeArea(
                      top: false,
                      child: AppCard(
                        borderColor: _pinColor(_selectedPin!.category)
                            .withValues(alpha: 0.4),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StatusPill(
                                  label: _selectedPin!.category.toUpperCase(),
                                  icon: _pinIcon(_selectedPin!.category),
                                  foregroundColor:
                                      _pinColor(_selectedPin!.category),
                                  backgroundColor:
                                      _pinColor(_selectedPin!.category)
                                          .withValues(alpha: 0.1),
                                  borderColor: _pinColor(_selectedPin!.category)
                                      .withValues(alpha: 0.3),
                                  dense: true,
                                ),
                                const Spacer(),
                                Text(
                                  _selectedPin!.area,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _selectedPin!.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _selectedPin!.detail,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () =>
                                    EmergencyActions.openDirections(
                                      context,
                                      latitude: _selectedPin!.latitude,
                                      longitude: _selectedPin!.longitude,
                                      label: _selectedPin!.name,
                                    ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.navy,
                                  minimumSize: const Size.fromHeight(44),
                                ),
                                icon: const Icon(
                                  Icons.directions_rounded,
                                  size: 18,
                                ),
                                label: const Text('Open Directions'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
