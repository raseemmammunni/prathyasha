import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/weather_alert.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';

/// Single prominent Hero Card for the Home (`Get Help`) screen combining:
/// 1. Top row: Auto-detected location pin + name (tappable) & Alert Level badge
/// 2. Focal row: Large live local Time/Date (`intl` + 1s Timer) & Weather
/// 3. Bottom row: Translucent pills for Rain, Wind, Humidity + "Alerts & Next Steps →"
class LiveHomeHeroCard extends StatefulWidget {
  const LiveHomeHeroCard({
    super.key,
    required this.weather,
    required this.detectedLocation,
    required this.onTapLocation,
    required this.onOpenAlerts,
    this.onRefreshLocation,
  });

  final DistrictWeather weather;
  final DetectedLocation detectedLocation;
  final VoidCallback onTapLocation;
  final VoidCallback onOpenAlerts;
  final VoidCallback? onRefreshLocation;

  @override
  State<LiveHomeHeroCard> createState() => _LiveHomeHeroCardState();
}

class _LiveHomeHeroCardState extends State<LiveHomeHeroCard> {
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _dateFormat = DateFormat('EEEE, d MMM yyyy');

  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final current = DateTime.now();
      // Always rebuild when the displayed minute changes (or every tick for
      // a live subtle indicator while keeping rebuilds super lightweight).
      if (current.minute != _now.minute ||
          current.hour != _now.hour ||
          current.day != _now.day) {
        setState(() => _now = current);
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  IconData _weatherIcon(AlertLevel level, String condition) {
    final lower = condition.toLowerCase();
    if (level == AlertLevel.red || level == AlertLevel.orange) {
      return Icons.thunderstorm_rounded;
    }
    if (lower.contains('rain') || lower.contains('shower')) {
      return Icons.grain_rounded;
    }
    if (lower.contains('cloud')) return Icons.cloud_queue_rounded;
    return Icons.wb_sunny_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = widget.weather.alertLevel;
    final fg = level.onHero;
    final isYellow = level == AlertLevel.yellow;
    final mutedFg = fg.withValues(alpha: isYellow ? 0.78 : 0.86);
    final glassBg = isYellow
        ? Colors.black.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.16);
    final glassBorder = isYellow
        ? Colors.black.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.22);

    final timeString = _timeFormat.format(_now);
    final dateString = _dateFormat.format(_now);

    final isDetecting =
        widget.detectedLocation.status == LocationDetectionStatus.detecting;
    final isUnavailable =
        widget.detectedLocation.status == LocationDetectionStatus.unavailable;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [level.color, level.gradientEnd],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Subtle calm radial highlight circle for modern visual depth
          Positioned(
            right: -36,
            top: -36,
            child: IgnorePointer(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isYellow ? Colors.black : Colors.white)
                      .withValues(alpha: 0.07),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Row: Auto-detected Location + Live Alert Level Badge
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: InkWell(
                              onTap: widget.onTapLocation,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: glassBg,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                  border: Border.all(color: glassBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isDetecting)
                                      SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(fg),
                                        ),
                                      )
                                    else
                                      Icon(
                                        isUnavailable
                                            ? Icons.location_off_outlined
                                            : Icons.my_location_rounded,
                                        size: 14,
                                        color: fg,
                                      ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        widget.detectedLocation.displayLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: fg,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.1,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 15,
                                      color: fg,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (widget.onRefreshLocation != null) ...[
                            const SizedBox(width: 6),
                            Tooltip(
                              message: 'Detect exact GPS location',
                              child: InkWell(
                                onTap: isDetecting
                                    ? null
                                    : widget.onRefreshLocation,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: glassBg,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: glassBorder),
                                  ),
                                  child: Icon(
                                    Icons.gps_fixed_rounded,
                                    size: 14,
                                    color: fg,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: glassBg,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(color: glassBorder),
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
                            level == AlertLevel.green
                                ? 'NORMAL'
                                : level.badgeLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: fg,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 2. Main Focal Row: Large Live Time/Date + Current Weather
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            timeString,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: fg,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            dateString,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: mutedFg,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.weather.district} · ${level.actionTagline}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: fg.withValues(alpha: 0.92),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (widget.detectedLocation.formattedCoords !=
                              null) ...[
                            const SizedBox(height: 3),
                            Text(
                              '${widget.detectedLocation.formattedCoords}'
                              '${widget.detectedLocation.accuracyMeters != null ? ' · ±${widget.detectedLocation.accuracyMeters!.round()}m' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: mutedFg,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              _weatherIcon(level, widget.weather.condition),
                              size: 26,
                              color: fg,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${widget.weather.temperatureC}°C',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: fg,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.weather.condition,
                          textAlign: TextAlign.right,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: fg,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 3. Bottom Compact Metrics Row + "Alerts & Next Steps →"
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _GlassMetricPill(
                      icon: Icons.water_drop_outlined,
                      label: '${widget.weather.rainfall24hMm.toStringAsFixed(0)} mm',
                      fg: fg,
                      bg: glassBg,
                      border: glassBorder,
                    ),
                    _GlassMetricPill(
                      icon: Icons.air_rounded,
                      label: '${widget.weather.windKmh} km/h',
                      fg: fg,
                      bg: glassBg,
                      border: glassBorder,
                    ),
                    _GlassMetricPill(
                      icon: Icons.opacity_rounded,
                      label: '${widget.weather.humidityPercent}%',
                      fg: fg,
                      bg: glassBg,
                      border: glassBorder,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: widget.onOpenAlerts,
                    style: FilledButton.styleFrom(
                      backgroundColor: isYellow ? AppColors.navy : Colors.white,
                      foregroundColor: isYellow ? Colors.white : AppColors.navy,
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.thunderstorm_outlined, size: 18),
                    label: const Text('Alerts & Next Steps →'),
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

class _GlassMetricPill extends StatelessWidget {
  const _GlassMetricPill({
    required this.icon,
    required this.label,
    required this.fg,
    required this.bg,
    required this.border,
  });

  final IconData icon;
  final String label;
  final Color fg;
  final Color bg;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
