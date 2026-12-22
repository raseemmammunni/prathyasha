import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Official IMD / KSDMA color-coded rainfall alert levels.
enum AlertLevel {
  green,
  yellow,
  orange,
  red;

  String get badgeLabel => switch (this) {
    AlertLevel.green => 'GREEN · NORMAL',
    AlertLevel.yellow => 'YELLOW ALERT',
    AlertLevel.orange => 'ORANGE ALERT',
    AlertLevel.red => 'RED ALERT',
  };

  String get shortLabel => switch (this) {
    AlertLevel.green => 'Normal',
    AlertLevel.yellow => 'Yellow',
    AlertLevel.orange => 'Orange',
    AlertLevel.red => 'Red',
  };

  String get actionTagline => switch (this) {
    AlertLevel.green => 'No Warning',
    AlertLevel.yellow => 'Be Updated',
    AlertLevel.orange => 'Be Prepared',
    AlertLevel.red => 'Take Action',
  };

  String get rainfallRange => switch (this) {
    AlertLevel.green => '< 64.5 mm / 24h',
    AlertLevel.yellow => '64.5–115.5 mm / 24h',
    AlertLevel.orange => '115.6–204.4 mm / 24h',
    AlertLevel.red => '≥ 204.5 mm / 24h',
  };

  Color get color => switch (this) {
    AlertLevel.green => AppColors.green,
    AlertLevel.yellow => AppColors.yellow,
    AlertLevel.orange => AppColors.amber,
    AlertLevel.red => AppColors.emergencyRed,
  };

  Color get gradientEnd => switch (this) {
    AlertLevel.green => const Color(0xFF1F5D24),
    AlertLevel.yellow => const Color(0xFFD98200),
    AlertLevel.orange => const Color(0xFFC45200),
    AlertLevel.red => const Color(0xFF9B1C1C),
  };

  Color get softBg => switch (this) {
    AlertLevel.green => AppColors.greenSoft,
    AlertLevel.yellow => AppColors.yellowSoft,
    AlertLevel.orange => AppColors.amberSoft,
    AlertLevel.red => AppColors.emergencyRedSoft,
  };

  Color get borderColor => switch (this) {
    AlertLevel.green => AppColors.greenBorder,
    AlertLevel.yellow => AppColors.yellowBorder,
    AlertLevel.orange => AppColors.amberBorder,
    AlertLevel.red => AppColors.emergencyRedBorder,
  };

  /// Accessible foreground color when placed on [softBg].
  Color get onSoft => switch (this) {
    AlertLevel.green => AppColors.green,
    AlertLevel.yellow => AppColors.yellowDark,
    AlertLevel.orange => AppColors.amberDark,
    AlertLevel.red => AppColors.emergencyRedDark,
  };

  /// Accessible foreground color when placed on the hero gradient banner.
  Color get onHero => switch (this) {
    AlertLevel.yellow => const Color(0xFF2D1B00),
    _ => Colors.white,
  };
}

class ForecastDay {
  const ForecastDay({
    required this.dayLabel,
    required this.dateLabel,
    required this.condition,
    required this.iconKey,
    required this.highC,
    required this.lowC,
    required this.rainChancePercent,
    required this.alertLevel,
  });

  final String dayLabel;
  final String dateLabel;
  final String condition;
  final String iconKey;
  final int highC;
  final int lowC;
  final int rainChancePercent;
  final AlertLevel alertLevel;
}

enum HazardRiskType {
  flood,
  landslide,
  coastal,
  lightning;

  String get title => switch (this) {
    HazardRiskType.flood => 'Flood Risk',
    HazardRiskType.landslide => 'Landslide Risk',
    HazardRiskType.coastal => 'Sea / Fisherman',
    HazardRiskType.lightning => 'Lightning & Wind',
  };

  IconData get icon => switch (this) {
    HazardRiskType.flood => Icons.water_rounded,
    HazardRiskType.landslide => Icons.landslide_rounded,
    HazardRiskType.coastal => Icons.sailing_rounded,
    HazardRiskType.lightning => Icons.thunderstorm_rounded,
  };
}

class HazardRisk {
  const HazardRisk({
    required this.type,
    required this.statusLabel,
    required this.trendLabel,
    required this.level,
    required this.summary,
    required this.officialGuidance,
    required this.safetyChecklist,
  });

  final HazardRiskType type;
  final String statusLabel;
  final String trendLabel;
  final AlertLevel level;
  final String summary;
  final String officialGuidance;
  final List<String> safetyChecklist;
}

enum ActionGuideCategory {
  rain,
  flashFlood,
  landslide,
  lightning;

  String get label => switch (this) {
    ActionGuideCategory.rain => 'Red/Orange Rain',
    ActionGuideCategory.flashFlood => 'Flash Flood',
    ActionGuideCategory.landslide => 'Landslide',
    ActionGuideCategory.lightning => 'Lightning',
  };

  IconData get icon => switch (this) {
    ActionGuideCategory.rain => Icons.umbrella_rounded,
    ActionGuideCategory.flashFlood => Icons.water_rounded,
    ActionGuideCategory.landslide => Icons.terrain_rounded,
    ActionGuideCategory.lightning => Icons.bolt_rounded,
  };
}

class ActionGuideItem {
  const ActionGuideItem({
    required this.id,
    required this.category,
    required this.title,
    required this.detail,
  });

  final String id;
  final ActionGuideCategory category;
  final String title;
  final String detail;
}

class DistrictWeather {
  const DistrictWeather({
    required this.district,
    required this.zoneNote,
    required this.alertLevel,
    required this.temperatureC,
    required this.condition,
    required this.rainfall24hMm,
    required this.windKmh,
    required this.humidityPercent,
    required this.lastUpdated,
    required this.advisorySummary,
    required this.forecast,
    required this.hazards,
  });

  final String district;
  final String zoneNote;
  final AlertLevel alertLevel;
  final int temperatureC;
  final String condition;
  final double rainfall24hMm;
  final int windKmh;
  final int humidityPercent;
  final String lastUpdated;
  final String advisorySummary;
  final List<ForecastDay> forecast;
  final List<HazardRisk> hazards;
}

enum BulletinCategory {
  rainAlert,
  damLevel,
  roadBlock,
  reliefCamp,
  coastal;

  String get label => switch (this) {
    BulletinCategory.rainAlert => 'RAIN ALERT',
    BulletinCategory.damLevel => 'DAM LEVEL',
    BulletinCategory.roadBlock => 'ROAD BLOCK',
    BulletinCategory.reliefCamp => 'RELIEF CAMP',
    BulletinCategory.coastal => 'COASTAL',
  };

  IconData get icon => switch (this) {
    BulletinCategory.rainAlert => Icons.thunderstorm_outlined,
    BulletinCategory.damLevel => Icons.water_outlined,
    BulletinCategory.roadBlock => Icons.alt_route_rounded,
    BulletinCategory.reliefCamp => Icons.night_shelter_outlined,
    BulletinCategory.coastal => Icons.waves_rounded,
  };
}

class AlertBulletin {
  const AlertBulletin({
    required this.id,
    required this.category,
    required this.level,
    required this.source,
    required this.district,
    required this.dateTimeLabel,
    required this.headline,
    required this.summary,
    required this.fullDetails,
    required this.recommendedAction,
  });

  final String id;
  final BulletinCategory category;
  final AlertLevel level;
  final String source;
  final String district;
  final String dateTimeLabel;
  final String headline;
  final String summary;
  final String fullDetails;
  final String recommendedAction;
}
