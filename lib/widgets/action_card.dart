import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Panic-friendly, large touch-target action card for emergency and aid requests.
class EmergencyActionCard extends StatelessWidget {
  const EmergencyActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.softColor,
    required this.onTap,
    this.badgeText,
    this.badgeColor,
    this.malayalamLabel,
    this.filled = false,
  });

  final String title;
  final String subtitle;
  final String? malayalamLabel;
  final IconData icon;
  final Color accentColor;
  final Color softColor;
  final String? badgeText;
  final Color? badgeColor;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppRadii.card);
    final bg = filled ? accentColor : AppColors.surface;
    final fg = filled ? Colors.white : AppColors.textPrimary;
    final subFg = filled
        ? Colors.white.withValues(alpha: 0.86)
        : AppColors.textSecondary;
    final iconBg = filled ? Colors.white.withValues(alpha: 0.16) : softColor;
    final iconFg = filled ? Colors.white : accentColor;
    final borderColor = filled ? accentColor : accentColor.withValues(alpha: 0.28);

    return Material(
      color: bg,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 82),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: borderColor, width: filled ? 1 : 1.2),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 28, color: iconFg),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: fg,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor ?? accentColor,
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              badgeText!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (malayalamLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        malayalamLabel!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: filled
                              ? Colors.white.withValues(alpha: 0.9)
                              : accentColor,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: subFg,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: filled
                      ? Colors.white.withValues(alpha: 0.14)
                      : AppColors.surfaceMuted,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: filled ? Colors.white : accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
