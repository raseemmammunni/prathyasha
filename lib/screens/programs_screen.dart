import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/program.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/status_pill.dart';

class ProgramsScreen extends StatelessWidget {
  const ProgramsScreen({
    super.key,
    required this.showMalayalam,
  });

  final bool showMalayalam;

  IconData _iconForKey(String key) => switch (key) {
    'pothichoru' => Icons.bento_rounded,
    'blood' => Icons.bloodtype_rounded,
    'palliative' => Icons.medical_services_rounded,
    'porridge' => Icons.soup_kitchen_rounded,
    _ => Icons.volunteer_activism_rounded,
  };

  Color _colorForKey(String key) => switch (key) {
    'pothichoru' => AppColors.green,
    'blood' => AppColors.emergencyRed,
    'palliative' => AppColors.navy,
    'porridge' => AppColors.amber,
    _ => AppColors.navy,
  };

  Color _softForKey(String key) => switch (key) {
    'pothichoru' => AppColors.greenSoft,
    'blood' => AppColors.emergencyRedSoft,
    'palliative' => AppColors.navySoft,
    'porridge' => AppColors.amberSoft,
    _ => AppColors.navySoft,
  };

  void _showProgramDetails(BuildContext context, AidProgram program) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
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
            StatusPill.verified(program.verifiedBadge),
            const SizedBox(height: 10),
            Text(program.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 3),
            Text(
              program.subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 14),
            Text(program.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            _DetailRow(
              icon: Icons.groups_rounded,
              label: 'Operating Squad',
              value: program.operatingSquad,
            ),
            const SizedBox(height: 8),
            _DetailRow(
              icon: Icons.schedule_rounded,
              label: 'Schedule',
              value: program.schedule,
            ),
            const SizedBox(height: 8),
            _DetailRow(
              icon: Icons.location_on_outlined,
              label: 'Coverage',
              value: program.coverageArea,
            ),
            if (program.reservedNotice != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(AppRadii.control),
                  border: Border.all(color: AppColors.greenBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.green,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        program.reservedNotice!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.green,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const featured = MockData.featuredPothichoruProgram;
    final others = MockData.recurringPrograms;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Text(
          'Verified Programs',
          style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 2),
        Text(
          showMalayalam
              ? 'സ്ഥിരീകരിച്ച സേവന പദ്ധതികൾ · കേരളം'
              : 'Scheduled community drives operated by verified Kerala squads',
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 16),

        // Featured Pothichoru card
        AppCard(
          borderColor: AppColors.greenBorder,
          borderWidth: 1.3,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top tinted header band
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.greenSoft,
                  border: Border(
                    bottom: BorderSide(color: AppColors.greenBorder, width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: StatusPill.verified(featured.verifiedBadge),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            border: Border.all(color: AppColors.greenBorder),
                          ),
                          child: Text(
                            featured.metricValue,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.green,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: AppColors.greenBorder),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.bento_rounded,
                            color: AppColors.green,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                featured.title,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (showMalayalam) ...[
                                const SizedBox(height: 2),
                                Text(
                                  featured.titleMl,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.green,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 3),
                              Text(
                                featured.subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.green,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Schedule body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Today's Drop Schedule",
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.navy,
                            fontSize: 13.5,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          featured.schedule,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < featured.drops.length; i++) ...[
                      _DropScheduleRow(drop: featured.drops[i]),
                      if (i < featured.drops.length - 1) ...[
                        const SizedBox(height: 10),
                        const Divider(),
                        const SizedBox(height: 10),
                      ],
                    ],
                    const SizedBox(height: 16),

                    // Reserved exclusive notice
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.navySoft,
                        borderRadius: BorderRadius.circular(AppRadii.control),
                        border: Border.all(color: AppColors.navyBorder),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.navy,
                            size: 18,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Reserved exclusively for Youth Brigade units. Open food requests from the public remain available under Need Help → Request Food.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _showProgramDetails(context, featured),
                        icon: const Icon(Icons.assignment_outlined, size: 18),
                        label: const Text('View Program Protocol'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        Text(
          'Recurring Community Drives',
          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 12),

        for (var i = 0; i < others.length; i++) ...[
          AppCard(
            onTap: () => _showProgramDetails(context, others[i]),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusPill.verified(others[i].verifiedBadge),
                    const Spacer(),
                    Text(
                      others[i].metricValue,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _softForKey(others[i].iconKey),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        _iconForKey(others[i].iconKey),
                        color: _colorForKey(others[i].iconKey),
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            others[i].title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (showMalayalam) ...[
                            const SizedBox(height: 2),
                            Text(
                              others[i].titleMl,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: _colorForKey(others[i].iconKey),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          const SizedBox(height: 3),
                          Text(
                            others[i].subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    _InlineInfo(
                      icon: Icons.groups_outlined,
                      text: others[i].operatingSquad,
                    ),
                    _InlineInfo(
                      icon: Icons.schedule_rounded,
                      text: others[i].schedule,
                    ),
                    _InlineInfo(
                      icon: Icons.location_on_outlined,
                      text: others[i].coverageArea,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (i < others.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _DropScheduleRow extends StatelessWidget {
  const _DropScheduleRow({required this.drop});

  final HospitalDrop drop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (fg, bg, border) = switch (drop.status) {
      DropStatus.delivered => (
        AppColors.green,
        AppColors.greenSoft,
        AppColors.greenBorder,
      ),
      DropStatus.dispatched => (
        AppColors.navy,
        AppColors.navySoft,
        AppColors.navyBorder,
      ),
      DropStatus.scheduled => (
        AppColors.textSecondary,
        AppColors.surfaceMuted,
        AppColors.border,
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 68,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                drop.time,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${drop.packetCount} pkts',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                drop.hospitalName,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                drop.gateOrWard,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        StatusPill(
          label: drop.status.label,
          foregroundColor: fg,
          backgroundColor: bg,
          borderColor: border,
          dense: true,
        ),
      ],
    );
  }
}

class _InlineInfo extends StatelessWidget {
  const _InlineInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.navy),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
