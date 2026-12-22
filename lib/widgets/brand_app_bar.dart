import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandAppBar({
    super.key,
    required this.showMalayalam,
    required this.onToggleLanguage,
    this.subtitle,
  });

  final bool showMalayalam;
  final VoidCallback onToggleLanguage;
  final String? subtitle;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.health_and_safety_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Prathyasha',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                        fontSize: 19,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navySoft,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(color: AppColors.navyBorder),
                      ),
                      child: Text(
                        'KERALA',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.navy,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ),
                  ],
                ),
                if (subtitle != null || showMalayalam)
                  Text(
                    showMalayalam
                        ? 'പ്രത്യാശ · കേരള സിവിക് എയ്ഡ്'
                        : subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Semantics(
            button: true,
            label: showMalayalam
                ? 'Switch off Malayalam subtitles'
                : 'Show Malayalam subtitles',
            child: InkWell(
              onTap: onToggleLanguage,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 10),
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
                      size: 15,
                      color: showMalayalam ? Colors.white : AppColors.navy,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      showMalayalam ? 'EN+മല' : 'EN',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: showMalayalam ? Colors.white : AppColors.navy,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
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
