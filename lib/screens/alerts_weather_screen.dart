import 'package:flutter/material.dart';

import '../data/weather_mock_data.dart';
import '../models/weather_alert.dart';
import '../services/emergency_actions.dart';
import '../theme/app_theme.dart';
import '../widgets/district_alert_widgets.dart';
import '../widgets/status_pill.dart';

/// Sleek IMD/KSDMA Alerts & Weather Hub usable both as a Public Mode tab and
/// as a quick-access modal screen from Volunteer Mode.
class AlertsWeatherScreen extends StatefulWidget {
  const AlertsWeatherScreen({
    super.key,
    required this.selectedDistrict,
    required this.onSelectDistrict,
    required this.checkedActionIds,
    required this.onToggleActionItem,
    required this.showMalayalam,
    this.liveWeather,
    this.isWeatherLive = false,
    this.isRefreshingWeather = false,
    this.onRefreshWeather,
  });

  final String selectedDistrict;
  final ValueChanged<String> onSelectDistrict;
  final Set<String> checkedActionIds;
  final ValueChanged<String> onToggleActionItem;
  final bool showMalayalam;
  final DistrictWeather? liveWeather;
  final bool isWeatherLive;
  final bool isRefreshingWeather;
  final VoidCallback? onRefreshWeather;

  @override
  State<AlertsWeatherScreen> createState() => _AlertsWeatherScreenState();
}

class _AlertsWeatherScreenState extends State<AlertsWeatherScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _actionGuideKey = GlobalKey();
  ActionGuideCategory _selectedGuideCategory = ActionGuideCategory.rain;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickDistrict() async {
    final chosen = await showDistrictPickerSheet(
      context,
      selectedDistrict: widget.selectedDistrict,
    );
    if (chosen != null && chosen != widget.selectedDistrict) {
      widget.onSelectDistrict(chosen);
    }
  }

  void _scrollToActionGuide() {
    final ctx = _actionGuideKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onTapHelpline(String number, String label) {
    EmergencyActions.callNumber(context, number: number, label: label);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weather = widget.liveWeather ??
        WeatherMockData.forDistrict(widget.selectedDistrict);

    final sortedBulletins = [...WeatherMockData.officialBulletins]
      ..sort((a, b) {
        final aMatch = a.district == widget.selectedDistrict ? 0 : 1;
        final bMatch = b.district == widget.selectedDistrict ? 0 : 1;
        return aMatch.compareTo(bMatch);
      });

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        EqualDateWeatherRow(
          weather: weather,
          onPickDistrict: _pickDistrict,
          onWhatToDoNext: _scrollToActionGuide,
        ),
        const SizedBox(height: 10),

        // Live Open-Meteo source status + refresh button
        Row(
          children: [
            StatusPill(
              label: widget.isWeatherLive
                  ? 'OPEN-METEO LIVE'
                  : 'OFFLINE PREVIEW CACHE',
              icon: widget.isWeatherLive
                  ? Icons.cloud_done_rounded
                  : Icons.cloud_off_outlined,
              foregroundColor:
                  widget.isWeatherLive ? AppColors.green : AppColors.navy,
              backgroundColor: widget.isWeatherLive
                  ? AppColors.greenSoft
                  : AppColors.navySoft,
              borderColor: widget.isWeatherLive
                  ? AppColors.greenBorder
                  : AppColors.navyBorder,
              dense: true,
            ),
            const Spacer(),
            if (widget.onRefreshWeather != null)
              TextButton.icon(
                onPressed:
                    widget.isRefreshingWeather ? null : widget.onRefreshWeather,
                icon: widget.isRefreshingWeather
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded, size: 17),
                label: Text(
                  widget.isRefreshingWeather ? 'Syncing…' : 'Refresh',
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        // 1. Hero Live District Alert Banner
        HeroDistrictAlertBanner(
          weather: weather,
          onWhatToDoNext: _scrollToActionGuide,
          onPickDistrict: _pickDistrict,
        ),
        const SizedBox(height: 12),

        // Official IMD/KSDMA compact legend bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: AlertLevel.values.map((lvl) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: lvl.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    lvl.shortLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),

        // 2. 5-Day Weather & Rain Forecast Strip
        Text(
          '5-Day Weather & Rain Forecast',
          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 2),
        Text(
          widget.showMalayalam
              ? 'അടുത്ത 5 ദിവസത്തെ മഴ പ്രവചനം · ${weather.district}'
              : 'High / low temperature, rain probability & alert dot',
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 10),
        ForecastStrip(forecast: weather.forecast),
        const SizedBox(height: 22),

        // 3. 2x2 Hazard Risk Grid
        Text(
          'Hazard Risk Status',
          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 2),
        Text(
          widget.showMalayalam
              ? 'വെള്ളപ്പൊക്കം, ഉരുൾപൊട്ടൽ, കടൽ, ഇടിമിന്നൽ മുന്നറിയിപ്പ്'
              : 'Tap any hazard card for its safety checklist & official guidance',
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 10),
        HazardRiskGrid(
          hazards: weather.hazards,
          onTapHazard: (hazard) => showHazardGuidanceSheet(
            context,
            hazard: hazard,
          ),
        ),
        const SizedBox(height: 22),

        // 4. Interactive "What To Do Next" Action Guide
        Container(
          key: _actionGuideKey,
          child: ActionGuideCard(
            selectedCategory: _selectedGuideCategory,
            checkedIds: widget.checkedActionIds,
            onSelectCategory: (cat) =>
                setState(() => _selectedGuideCategory = cat),
            onToggleItem: widget.onToggleActionItem,
            onTapHelpline: _onTapHelpline,
          ),
        ),
        const SizedBox(height: 24),

        // 5. Live Alert News & Official Bulletins Feed
        Row(
          children: [
            Expanded(
              child: Text(
                'Official Alert Bulletins',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                ),
              ),
            ),
            Text(
              'IMD · KSDMA',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        for (var i = 0; i < sortedBulletins.length; i++) ...[
          BulletinCard(
            bulletin: sortedBulletins[i],
            onTap: () => showBulletinDetailSheet(
              context,
              bulletin: sortedBulletins[i],
            ),
          ),
          if (i < sortedBulletins.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}
