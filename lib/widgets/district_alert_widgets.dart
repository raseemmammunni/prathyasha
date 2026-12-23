import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/weather_mock_data.dart';
import '../models/weather_alert.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';
import 'status_pill.dart';

String formatLocalLiveTimestamp(DateTime now) {
  return DateFormat('EEE, d MMM yyyy • h:mm a').format(now);
}

Future<String?> showDistrictPickerSheet(
  BuildContext context, {
  required String selectedDistrict,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.82,
          maxWidth: 640,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.navy,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Select Kerala District',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'All 14 districts · IMD/KSDMA offline alert preview',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                itemCount: WeatherMockData.keralaDistricts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final name = WeatherMockData.keralaDistricts[index];
                  final info = WeatherMockData.forDistrict(name);
                  final isSelected = name == selectedDistrict;
                  return Material(
                    color: isSelected ? AppColors.navySoft : AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? AppColors.navy : AppColors.border,
                        width: isSelected ? 1.4 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      dense: true,
                      onTap: () => Navigator.of(ctx).pop(name),
                      leading: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: info.alertLevel.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(
                        name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.navy,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        '${info.temperatureC}°C · ${info.condition} · ${info.rainfall24hMm.toStringAsFixed(0)} mm',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                        ),
                      ),
                      trailing: StatusPill(
                        label: info.alertLevel.shortLabel.toUpperCase(),
                        foregroundColor: info.alertLevel.onSoft,
                        backgroundColor: info.alertLevel.softBg,
                        borderColor: info.alertLevel.borderColor,
                        dense: true,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Live IST date, time, and 14-district quick switcher strip.
class LiveClockDistrictStrip extends StatefulWidget {
  const LiveClockDistrictStrip({
    super.key,
    required this.selectedDistrict,
    required this.onSelectDistrict,
  });

  final String selectedDistrict;
  final ValueChanged<String> onSelectDistrict;

  @override
  State<LiveClockDistrictStrip> createState() => _LiveClockDistrictStripState();
}

class _LiveClockDistrictStripState extends State<LiveClockDistrictStrip> {
  late String _formattedNow;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _formattedNow = formatLocalLiveTimestamp(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final next = formatLocalLiveTimestamp(DateTime.now());
      if (next != _formattedNow) {
        setState(() => _formattedNow = next);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weather = WeatherMockData.forDistrict(widget.selectedDistrict);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.schedule_rounded,
            size: 15,
            color: AppColors.navy,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _formattedNow,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 11.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: _pickDistrict,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: weather.alertLevel.softBg,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                border: Border.all(color: weather.alertLevel.borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: weather.alertLevel.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    widget.selectedDistrict,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: weather.alertLevel.onSoft,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 15,
                    color: weather.alertLevel.onSoft,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Side-by-side Date & Time box and Weather box with identical width and height.
class EqualDateWeatherRow extends StatefulWidget {
  const EqualDateWeatherRow({
    super.key,
    required this.weather,
    required this.onPickDistrict,
    required this.onWhatToDoNext,
  });

  final DistrictWeather weather;
  final VoidCallback onPickDistrict;
  final VoidCallback onWhatToDoNext;

  @override
  State<EqualDateWeatherRow> createState() => _EqualDateWeatherRowState();
}

class _EqualDateWeatherRowState extends State<EqualDateWeatherRow> {
  static final DateFormat _timeFmt = DateFormat('h:mm a');
  static final DateFormat _dayFmt = DateFormat('EEEE');
  static final DateFormat _dateFmt = DateFormat('d MMM yyyy');

  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final next = DateTime.now();
      if (next.minute != _now.minute ||
          next.hour != _now.hour ||
          next.day != _now.day) {
        setState(() => _now = next);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final w = widget.weather;
    final level = w.alertLevel;
    final fg = level.onHero;
    final isYellow = level == AlertLevel.yellow;
    final mutedFg = fg.withValues(alpha: isYellow ? 0.8 : 0.86);
    const double boxHeight = 148;

    return Row(
      children: [
        // Box 1: Date & Time (exact same width & height as Weather box)
        Expanded(
          child: InkWell(
            onTap: widget.onPickDistrict,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: boxHeight,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.navy),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 13,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'DATE & TIME',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white70,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _timeFmt.format(_now),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _dayFmt.format(_now),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _dateFmt.format(_now),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 12,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          w.district,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Box 2: Weather (exact same width & height as Date & Time box)
        Expanded(
          child: InkWell(
            onTap: widget.onWhatToDoNext,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: boxHeight,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [level.color, level.gradientEnd],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        level == AlertLevel.green
                            ? Icons.wb_sunny_rounded
                            : Icons.thunderstorm_rounded,
                        size: 13,
                        color: fg,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          level.badgeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: fg,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${w.temperatureC}°C',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: fg,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        w.condition,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${w.rainfall24hMm.toStringAsFixed(1)} mm · ${w.windKmh} km/h',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: mutedFg,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact one-tap Live Alert Status Pill shown at the top of Get Help / Dispatch.
class CompactAlertBannerPill extends StatelessWidget {
  const CompactAlertBannerPill({
    super.key,
    required this.weather,
    required this.onTap,
  });

  final DistrictWeather weather;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = weather.alertLevel;

    return Material(
      color: level.softBg,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: level.borderColor, width: 1.2),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: level.color,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  level == AlertLevel.green
                      ? Icons.wb_sunny_outlined
                      : Icons.thunderstorm_rounded,
                  color: level.onHero,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          level.badgeLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: level.onSoft,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '• ${level.actionTagline}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: level.onSoft,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${weather.district} ${weather.temperatureC}°C · ${weather.condition} · ${weather.rainfall24hMm.toStringAsFixed(0)} mm/24h',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: level.onSoft,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradient hero banner color-coded to the official IMD/KSDMA alert level.
class HeroDistrictAlertBanner extends StatelessWidget {
  const HeroDistrictAlertBanner({
    super.key,
    required this.weather,
    required this.onWhatToDoNext,
    required this.onPickDistrict,
  });

  final DistrictWeather weather;
  final VoidCallback onWhatToDoNext;
  final VoidCallback onPickDistrict;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = weather.alertLevel;
    final fg = level.onHero;
    final isYellow = level == AlertLevel.yellow;
    final mutedFg = fg.withValues(alpha: isYellow ? 0.8 : 0.88);
    final chipBg = isYellow
        ? Colors.black.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.16);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [level.color, level.gradientEnd],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      level == AlertLevel.green
                          ? Icons.verified_rounded
                          : Icons.warning_amber_rounded,
                      size: 13,
                      color: fg,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${level.badgeLabel} · ${level.actionTagline.toUpperCase()}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: fg,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.45,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: onPickDistrict,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.swap_horiz_rounded, size: 14, color: fg),
                      const SizedBox(width: 3),
                      Text(
                        'Change',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: fg,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weather.district,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: fg,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      weather.condition,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: mutedFg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      weather.zoneNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: mutedFg,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${weather.temperatureC}°C',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: fg,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    level.rainfallRange,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: mutedFg,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Metrics strip
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  icon: Icons.water_drop_outlined,
                  label: '24h Rain',
                  value: '${weather.rainfall24hMm.toStringAsFixed(1)} mm',
                  fg: fg,
                  bg: chipBg,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroMetric(
                  icon: Icons.air_rounded,
                  label: 'Wind',
                  value: '${weather.windKmh} km/h',
                  fg: fg,
                  bg: chipBg,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroMetric(
                  icon: Icons.opacity_rounded,
                  label: 'Humidity',
                  value: '${weather.humidityPercent}%',
                  fg: fg,
                  bg: chipBg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            weather.advisorySummary,
            style: theme.textTheme.bodySmall?.copyWith(
              color: fg,
              fontSize: 12.5,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Updated: ${weather.lastUpdated}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: mutedFg,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: onWhatToDoNext,
                style: FilledButton.styleFrom(
                  backgroundColor: isYellow ? AppColors.navy : Colors.white,
                  foregroundColor: isYellow ? Colors.white : AppColors.navy,
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(Icons.checklist_rounded, size: 18),
                label: const Text('What to Do Next'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.fg,
    required this.bg,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: fg),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: fg.withValues(alpha: 0.85),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: fg,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class ForecastStrip extends StatelessWidget {
  const ForecastStrip({super.key, required this.forecast});

  final List<ForecastDay> forecast;

  IconData _iconFor(String key) => switch (key) {
    'storm' => Icons.thunderstorm_rounded,
    'rain' => Icons.grain_rounded,
    'drizzle' => Icons.water_drop_outlined,
    _ => Icons.cloud_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: forecast.map((day) {
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Container(
              width: 102,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: day.dayLabel == 'Today'
                      ? day.alertLevel.borderColor
                      : AppColors.border,
                  width: day.dayLabel == 'Today' ? 1.4 : 1,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        day.dayLabel,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.navy,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: day.alertLevel.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    day.dateLabel,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 8),
                  Icon(
                    _iconFor(day.iconKey),
                    size: 24,
                    color: day.alertLevel == AlertLevel.green
                        ? AppColors.navy
                        : day.alertLevel.onSoft,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${day.highC}° / ${day.lowC}°',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.umbrella_outlined,
                        size: 12,
                        color: day.alertLevel.onSoft,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${day.rainChancePercent}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: day.alertLevel.onSoft,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class HazardRiskGrid extends StatelessWidget {
  const HazardRiskGrid({
    super.key,
    required this.hazards,
    required this.onTapHazard,
  });

  final List<HazardRisk> hazards;
  final ValueChanged<HazardRisk> onTapHazard;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < hazards.length; i += 2) {
      final left = hazards[i];
      final right = i + 1 < hazards.length ? hazards[i + 1] : null;
      rows.add(
        Row(
          children: [
            Expanded(
              child: _HazardCard(
                hazard: left,
                onTap: () => onTapHazard(left),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: right != null
                  ? _HazardCard(
                      hazard: right,
                      onTap: () => onTapHazard(right),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
      if (i + 2 < hazards.length) {
        rows.add(const SizedBox(height: 10));
      }
    }
    return Column(children: rows);
  }
}

class _HazardCard extends StatelessWidget {
  const _HazardCard({required this.hazard, required this.onTap});

  final HazardRisk hazard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = hazard.level;

    return AppCard(
      onTap: onTap,
      borderColor: level == AlertLevel.green
          ? AppColors.border
          : level.borderColor,
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: level.softBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  hazard.type.icon,
                  color: level.onSoft,
                  size: 19,
                ),
              ),
              const Spacer(),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: level.color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hazard.type.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            hazard.statusLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              color: level.onSoft,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hazard.trendLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'Guidance',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.navy,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: AppColors.navy,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> showHazardGuidanceSheet(
  BuildContext context, {
  required HazardRisk hazard,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final level = hazard.level;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: level.softBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(hazard.type.icon, color: level.onSoft, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${hazard.type.title} · ${hazard.statusLabel}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        hazard.trendLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: level.onSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(hazard.summary, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: level.softBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: level.borderColor),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, size: 18, color: level.onSoft),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      hazard.officialGuidance,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: level.onSoft,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text('Safety Checklist', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final step in hazard.safetyChecklist) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: AppColors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Got It'),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class ActionGuideCard extends StatelessWidget {
  const ActionGuideCard({
    super.key,
    required this.selectedCategory,
    required this.checkedIds,
    required this.onSelectCategory,
    required this.onToggleItem,
    required this.onTapHelpline,
  });

  final ActionGuideCategory selectedCategory;
  final Set<String> checkedIds;
  final ValueChanged<ActionGuideCategory> onSelectCategory;
  final ValueChanged<String> onToggleItem;
  final void Function(String number, String label) onTapHelpline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = WeatherMockData.actionGuideItems
        .where((i) => i.category == selectedCategory)
        .toList();
    final completedCount =
        items.where((i) => checkedIds.contains(i.id)).length;

    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'What To Do Next',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              StatusPill(
                label: '$completedCount / ${items.length} READY',
                foregroundColor: completedCount == items.length
                    ? AppColors.green
                    : AppColors.navy,
                backgroundColor: completedCount == items.length
                    ? AppColors.greenSoft
                    : AppColors.navySoft,
                borderColor: completedCount == items.length
                    ? AppColors.greenBorder
                    : AppColors.navyBorder,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ActionGuideCategory.values.map((cat) {
                final selected = cat == selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(
                      cat.icon,
                      size: 15,
                      color: selected ? Colors.white : AppColors.navy,
                    ),
                    label: Text(cat.label),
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
                      fontSize: 11.5,
                    ),
                    onSelected: (_) => onSelectCategory(cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < items.length; i++) ...[
            Material(
              color: checkedIds.contains(items[i].id)
                  ? AppColors.greenSoft
                  : AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
                side: BorderSide(
                  color: checkedIds.contains(items[i].id)
                      ? AppColors.greenBorder
                      : AppColors.border,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: CheckboxListTile(
                value: checkedIds.contains(items[i].id),
                activeColor: AppColors.green,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                onChanged: (_) => onToggleItem(items[i].id),
                title: Text(
                  items[i].title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    decoration: checkedIds.contains(items[i].id)
                        ? TextDecoration.lineThrough
                        : null,
                    color: checkedIds.contains(items[i].id)
                        ? AppColors.green
                        : AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  items[i].detail,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                ),
              ),
            ),
            if (i < items.length - 1) const SizedBox(height: 7),
          ],
          const SizedBox(height: 14),
          // Prominent Toll-Free Control Room Call Strip
          Text(
            'Toll-Free Control Rooms',
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: WeatherMockData.controlRoomNumbers.map((line) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: line == WeatherMockData.controlRoomNumbers.last
                        ? 0
                        : 6,
                  ),
                  child: InkWell(
                    onTap: () => onTapHelpline(line.number, line.label),
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 9,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navySoft,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: AppColors.navyBorder),
                      ),
                      child: Column(
                        children: [
                          Text(
                            line.number,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: line.number == '112' ||
                                      line.number == '108'
                                  ? AppColors.emergencyRed
                                  : AppColors.navy,
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            line.label.split(' ').first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.navy,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class BulletinCard extends StatelessWidget {
  const BulletinCard({
    super.key,
    required this.bulletin,
    required this.onTap,
  });

  final AlertBulletin bulletin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = bulletin.level;

    return AppCard(
      onTap: onTap,
      borderColor: level == AlertLevel.red
          ? AppColors.emergencyRedBorder
          : AppColors.border,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(
                label: bulletin.category.label,
                icon: bulletin.category.icon,
                foregroundColor: level.onSoft,
                backgroundColor: level.softBg,
                borderColor: level.borderColor,
                dense: true,
              ),
              const SizedBox(width: 6),
              StatusPill(
                label: bulletin.source.toUpperCase(),
                foregroundColor: AppColors.navy,
                backgroundColor: AppColors.navySoft,
                borderColor: AppColors.navyBorder,
                dense: true,
              ),
              const Spacer(),
              Text(
                bulletin.district,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            bulletin.headline,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: 15,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            bulletin.summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 13,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  bulletin.dateTimeLabel,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ),
              Text(
                'Read advisory',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppColors.navy,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> showBulletinDetailSheet(
  BuildContext context, {
  required AlertBulletin bulletin,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final level = bulletin.level;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                StatusPill(
                  label: bulletin.category.label,
                  icon: bulletin.category.icon,
                  foregroundColor: level.onSoft,
                  backgroundColor: level.softBg,
                  borderColor: level.borderColor,
                ),
                StatusPill(
                  label: bulletin.source.toUpperCase(),
                  foregroundColor: AppColors.navy,
                  backgroundColor: AppColors.navySoft,
                  borderColor: AppColors.navyBorder,
                ),
                StatusPill(
                  label: bulletin.district,
                  foregroundColor: AppColors.textSecondary,
                  backgroundColor: AppColors.surfaceMuted,
                  borderColor: AppColors.border,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              bulletin.headline,
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              bulletin.dateTimeLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              bulletin.fullDetails,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: level.softBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: level.borderColor),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.directions_run_rounded,
                    size: 18,
                    color: level.onSoft,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recommended Action',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: level.onSoft,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          bulletin.recommendedAction,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: level.onSoft,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Close Advisory'),
              ),
            ),
          ],
        ),
      );
    },
  );
}
