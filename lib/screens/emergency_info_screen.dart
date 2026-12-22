import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/emergency_info.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/status_pill.dart';

/// Public Mode Emergency Info tab: offline-ready Kerala helplines, nearby
/// relief camps & hospitals, and the Join as a Volunteer CTA.
class EmergencyInfoScreen extends StatelessWidget {
  const EmergencyInfoScreen({
    super.key,
    required this.showMalayalam,
    required this.onJoinAsVolunteer,
  });

  final bool showMalayalam;
  final VoidCallback onJoinAsVolunteer;

  void _showDialConfirmation(BuildContext context, KeralaHelpline line) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Dial ${line.number} (${line.title}) on your phone dialer.',
          ),
          backgroundColor: line.isUrgent
              ? AppColors.emergencyRed
              : AppColors.navy,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const helplines = MockData.keralaHelplines;
    const places = MockData.nearbyReliefPlaces;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Emergency Info',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    showMalayalam
                        ? 'അടിയന്തര ഹെൽപ്പ്‌ലൈൻ · ഓഫ്‌ലൈൻ ലഭ്യം'
                        : 'Offline-ready Kerala helplines & relief centres',
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            StatusPill.verified('OFFLINE READY'),
          ],
        ),
        const SizedBox(height: 16),

        // Volunteer Registration CTA Card
        AppCard(
          backgroundColor: AppColors.navy,
          borderColor: AppColors.navy,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.volunteer_activism_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Want to help your neighbourhood?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Register for blood alerts, relief runs & squad radio.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onJoinAsVolunteer,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.navy,
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: const Text('Join'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onJoinAsVolunteer,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.how_to_reg_rounded, size: 19),
            label: const Text('Join as a Volunteer'),
          ),
        ),
        const SizedBox(height: 24),

        Text(
          'Kerala Emergency Helplines',
          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 10),

        for (var i = 0; i < helplines.length; i++) ...[
          _HelplineCard(
            helpline: helplines[i],
            onTap: () => _showDialConfirmation(context, helplines[i]),
          ),
          if (i < helplines.length - 1) const SizedBox(height: 10),
        ],
        const SizedBox(height: 24),

        Text(
          'Nearby Relief Camps & Hospitals',
          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 10),

        for (var i = 0; i < places.length; i++) ...[
          _ReliefPlaceCard(place: places[i]),
          if (i < places.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _HelplineCard extends StatelessWidget {
  const _HelplineCard({required this.helpline, required this.onTap});

  final KeralaHelpline helpline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = helpline.isUrgent ? AppColors.emergencyRed : AppColors.navy;
    final soft =
        helpline.isUrgent ? AppColors.emergencyRedSoft : AppColors.navySoft;
    final border = helpline.isUrgent
        ? AppColors.emergencyRedBorder
        : AppColors.navyBorder;

    return AppCard(
      onTap: onTap,
      borderColor: helpline.isUrgent ? border : AppColors.border,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 48,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            alignment: Alignment.center,
            child: Text(
              helpline.number,
              style: theme.textTheme.titleMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  helpline.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  helpline.subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.call_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReliefPlaceCard extends StatelessWidget {
  const _ReliefPlaceCard({required this.place});

  final ReliefPlace place;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isHospital = place.type.toLowerCase().contains('hospital');

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isHospital ? AppColors.navySoft : AppColors.greenSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Icon(
              isHospital
                  ? Icons.local_hospital_rounded
                  : Icons.night_shelter_rounded,
              color: isHospital ? AppColors.navy : AppColors.green,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  place.area,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    StatusPill(
                      label: place.type.toUpperCase(),
                      foregroundColor:
                          isHospital ? AppColors.navy : AppColors.green,
                      backgroundColor: isHospital
                          ? AppColors.navySoft
                          : AppColors.greenSoft,
                      borderColor: isHospital
                          ? AppColors.navyBorder
                          : AppColors.greenBorder,
                      dense: true,
                    ),
                    StatusPill(
                      label: place.availability,
                      foregroundColor: AppColors.textSecondary,
                      backgroundColor: AppColors.surfaceMuted,
                      borderColor: AppColors.border,
                      dense: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            place.distanceLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
