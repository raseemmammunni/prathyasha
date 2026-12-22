import 'package:flutter/material.dart';

import '../models/volunteer_opportunity.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/status_pill.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({
    super.key,
    required this.opportunities,
    required this.showMalayalam,
    required this.onToggleJoin,
  });

  final List<VolunteerOpportunity> opportunities;
  final bool showMalayalam;
  final ValueChanged<VolunteerOpportunity> onToggleJoin;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  OpportunityCategory _selectedCategory = OpportunityCategory.all;

  List<VolunteerOpportunity> get _filteredOpportunities {
    if (_selectedCategory == OpportunityCategory.all) {
      return widget.opportunities;
    }
    return widget.opportunities
        .where((o) => o.category == _selectedCategory)
        .toList();
  }

  Color _accentForCategory(OpportunityCategory category) => switch (category) {
    OpportunityCategory.blood => AppColors.emergencyRed,
    OpportunityCategory.foodDrives => AppColors.amber,
    OpportunityCategory.disasterDrill => AppColors.navy,
    OpportunityCategory.palliative => AppColors.green,
    OpportunityCategory.cleanup => AppColors.green,
    OpportunityCategory.all => AppColors.navy,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filteredOpportunities;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Text(
          'Volunteer Opportunities',
          style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 2),
        Text(
          widget.showMalayalam
              ? 'സന്നദ്ധസേവന അവസരങ്ങൾ · കേരളം'
              : 'Join upcoming drills, camps & drives across Kerala',
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 14),

        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: OpportunityCategory.values.map((category) {
              final selected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(category.label),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.navy,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.navy : AppColors.border,
                  ),
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) =>
                      setState(() => _selectedCategory = category),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        if (filtered.isEmpty)
          AppCard(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'No upcoming events in this category.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
          )
        else
          for (var i = 0; i < filtered.length; i++) ...[
            _OpportunityCard(
              opportunity: filtered[i],
              accentColor: _accentForCategory(filtered[i].category),
              onToggleJoin: () => widget.onToggleJoin(filtered[i]),
            ),
            if (i < filtered.length - 1) const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _OpportunityCard extends StatelessWidget {
  const _OpportunityCard({
    required this.opportunity,
    required this.accentColor,
    required this.onToggleJoin,
  });

  final VolunteerOpportunity opportunity;
  final Color accentColor;
  final VoidCallback onToggleJoin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isJoined = opportunity.isJoined;
    final spotsLeft = opportunity.spotsLeft;

    return AppCard(
      borderColor: isJoined ? AppColors.greenBorder : AppColors.border,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(
                label: opportunity.category.label.toUpperCase(),
                foregroundColor: accentColor,
                backgroundColor: accentColor.withValues(alpha: 0.1),
                borderColor: accentColor.withValues(alpha: 0.28),
                dense: true,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  opportunity.squad,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            opportunity.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            opportunity.summary,
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13.2),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  opportunity.location,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 5),
              Text(
                opportunity.dateTime,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Skill tags
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children:
                opportunity.skillTags.map((s) => SkillChip(label: s)).toList(),
          ),
          const SizedBox(height: 14),

          // Spots left progress bar
          Row(
            children: [
              Text(
                '${opportunity.filledSpots}/${opportunity.totalSpots} joined',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                spotsLeft == 0 ? 'Full' : '$spotsLeft spots left',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: spotsLeft <= 5 ? AppColors.amberDark : AppColors.green,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: opportunity.fillRatio,
              minHeight: 7,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: AlwaysStoppedAnimation<Color>(
                isJoined
                    ? AppColors.green
                    : spotsLeft <= 5
                        ? AppColors.amber
                        : AppColors.navy,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Join / Joined toggle
          SizedBox(
            width: double.infinity,
            child: isJoined
                ? OutlinedButton.icon(
                    onPressed: onToggleJoin,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.green,
                      backgroundColor: AppColors.greenSoft,
                      side: const BorderSide(
                        color: AppColors.greenBorder,
                        width: 1.3,
                      ),
                    ),
                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                    label: const Text('Joined'),
                  )
                : FilledButton.icon(
                    onPressed: spotsLeft == 0 ? null : onToggleJoin,
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                    label: const Text('Join Drive'),
                  ),
          ),
        ],
      ),
    );
  }
}
