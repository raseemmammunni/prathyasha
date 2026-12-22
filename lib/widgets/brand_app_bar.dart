import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandAppBar({
    super.key,
    required this.showMalayalam,
    required this.onToggleLanguage,
    required this.isVolunteerMode,
    required this.onToggleMode,
    this.isDarkMode = false,
    this.onToggleTheme,
    this.subtitle,
  });

  final bool showMalayalam;
  final VoidCallback onToggleLanguage;
  final bool isVolunteerMode;
  final VoidCallback onToggleMode;
  final bool isDarkMode;
  final VoidCallback? onToggleTheme;
  final String? subtitle;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 430;

    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 14,
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.health_and_safety_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'Prathyasha',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: isDarkMode ? Colors.white : AppColors.navy,
                          fontWeight: FontWeight.w800,
                          fontSize: isCompact ? 16 : 18.5,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                    if (!isCompact) ...[
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? Colors.white.withValues(alpha: 0.12)
                              : AppColors.navySoft,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(
                            color: isDarkMode
                                ? Colors.white.withValues(alpha: 0.2)
                                : AppColors.navyBorder,
                          ),
                        ),
                        child: Text(
                          'KERALA',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isDarkMode ? Colors.white : AppColors.navy,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  showMalayalam
                      ? 'പ്രത്യാശ · കേരള സിവിക് എയ്ഡ്'
                      : subtitle ??
                          (isVolunteerMode
                              ? 'Volunteer Dispatch Mode'
                              : 'Public Citizen Help · Kerala'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 10.5,
                    color: isDarkMode ? Colors.white70 : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Clean mode switch pill
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Semantics(
            button: true,
            label: isVolunteerMode
                ? 'Switch to Public Mode'
                : 'Switch to Volunteer Portal',
            child: InkWell(
              onTap: onToggleMode,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: Container(
                height: 34,
                padding: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 11),
                decoration: BoxDecoration(
                  color: isVolunteerMode
                      ? AppColors.greenSoft
                      : AppColors.navySoft,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: isVolunteerMode
                        ? AppColors.greenBorder
                        : AppColors.navyBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isVolunteerMode
                          ? Icons.public_rounded
                          : Icons.shield_outlined,
                      size: 14,
                      color: isVolunteerMode
                          ? AppColors.green
                          : AppColors.navy,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isVolunteerMode
                          ? (isCompact ? 'Public' : 'Public Mode')
                          : (isCompact ? 'Volunteer' : 'Volunteer Portal'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isVolunteerMode
                            ? AppColors.green
                            : AppColors.navy,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Night / Battery-saver toggle
        if (onToggleTheme != null)
          IconButton(
            onPressed: onToggleTheme,
            tooltip: isDarkMode ? 'Light Mode' : 'Night / Battery-Saver Mode',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 20,
              color: isDarkMode ? Colors.white : AppColors.navy,
            ),
          ),
        // Bilingual toggle
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Semantics(
            button: true,
            label: showMalayalam
                ? 'Switch off Malayalam subtitles'
                : 'Show Malayalam subtitles',
            child: InkWell(
              onTap: onToggleLanguage,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: showMalayalam
                      ? AppColors.navy
                      : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: showMalayalam ? AppColors.navy : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.translate_rounded,
                      size: 14,
                      color: showMalayalam ? Colors.white : AppColors.navy,
                    ),
                    if (!isCompact) ...[
                      const SizedBox(width: 4),
                      Text(
                        showMalayalam ? 'EN+മല' : 'EN',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: showMalayalam ? Colors.white : AppColors.navy,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
