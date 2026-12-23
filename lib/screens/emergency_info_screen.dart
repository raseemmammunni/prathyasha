import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/emergency_info.dart';
import '../services/emergency_actions.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/emergency_toolkit_sheet.dart';
import '../widgets/status_pill.dart';

/// Public Mode Emergency Info tab: offline-ready Kerala helplines (real tel:
/// dial), Emergency Toolkit (SOS Strobe, Torch, GPS SMS, WhatsApp SOS), quick
/// links to Relief Map and Camp Supplies / I Am Safe, nearby hospitals/camps,
/// and the Join as a Volunteer CTA.
class EmergencyInfoScreen extends StatelessWidget {
  const EmergencyInfoScreen({
    super.key,
    required this.showMalayalam,
    required this.onJoinAsVolunteer,
    this.detectedLocation,
    this.onOpenMap,
    this.onOpenCommunityHub,
    this.onRegisterOrganization,
    this.onOpenLogin,
  });

  final bool showMalayalam;
  final VoidCallback onJoinAsVolunteer;
  final DetectedLocation? detectedLocation;
  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenCommunityHub;
  final VoidCallback? onRegisterOrganization;
  final VoidCallback? onOpenLogin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const helplines = MockData.keralaHelplines;
    const places = MockData.nearbyReliefPlaces;
    final location =
        detectedLocation ?? const DetectedLocation.unavailable();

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
                        : 'Offline-ready Kerala helplines, tools & relief centres',
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            StatusPill.verified('OFFLINE READY'),
          ],
        ),
        const SizedBox(height: 16),

        // 1. URGENT: Emergency Utility Toolkit (SOS Strobe, Torch, GPS SMS, WhatsApp)
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Emergency Toolkit',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  StatusPill.urgent('1-TAP TOOLS'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ToolTile(
                      icon: Icons.flare_rounded,
                      label: 'SOS Strobe',
                      color: AppColors.emergencyRed,
                      bg: AppColors.emergencyRedSoft,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const SosStrobeScreen(initialTorchMode: false),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ToolTile(
                      icon: Icons.flashlight_on_rounded,
                      label: 'Torch',
                      color: AppColors.navy,
                      bg: AppColors.navySoft,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const SosStrobeScreen(initialTorchMode: true),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ToolTile(
                      icon: Icons.sms_outlined,
                      label: 'GPS SMS',
                      color: AppColors.amberDark,
                      bg: AppColors.amberSoft,
                      onTap: () => EmergencyActions.sendGpsSms(
                        context,
                        location: location,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ToolTile(
                      icon: Icons.share_location_rounded,
                      label: 'WhatsApp',
                      color: AppColors.green,
                      bg: AppColors.greenSoft,
                      onTap: () => EmergencyActions.shareWhatsAppSos(
                        context,
                        location: location,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 2. URGENT: Kerala Emergency Helplines
        Text(
          'Kerala Emergency Helplines',
          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 2),
        Text(
          'Tap any helpline to dial immediately',
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 10),

        for (var i = 0; i < helplines.length; i++) ...[
          _HelplineCard(
            helpline: helplines[i],
            onTap: () => EmergencyActions.callNumber(
              context,
              number: helplines[i].number,
              label: helplines[i].title,
            ),
          ),
          if (i < helplines.length - 1) const SizedBox(height: 10),
        ],
        const SizedBox(height: 22),

        // 3. URGENT: Nearby Relief Camps & Hospitals
        Text(
          'Nearby Relief Camps & Hospitals',
          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 10),

        for (var i = 0; i < places.length; i++) ...[
          _ReliefPlaceCard(place: places[i]),
          if (i < places.length - 1) const SizedBox(height: 10),
        ],

        // 4. SECONDARY: Community Resources (Relief Map & Relief Supplies)
        if (onOpenMap != null || onOpenCommunityHub != null) ...[
          const SizedBox(height: 22),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Community Resources',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Live shelter map & supply donations/requests',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (onOpenMap != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onOpenMap,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                          icon: const Icon(Icons.map_outlined, size: 17),
                          label: const Text('Relief Map'),
                        ),
                      ),
                    if (onOpenMap != null && onOpenCommunityHub != null)
                      const SizedBox(width: 10),
                    if (onOpenCommunityHub != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onOpenCommunityHub,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                          icon: const Icon(
                            Icons.inventory_2_outlined,
                            size: 17,
                          ),
                          label: const Text('Relief Supplies'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),

        // 5. SECONDARY: Single combined Join & Login Box
        AppCard(
          backgroundColor: AppColors.navy,
          borderColor: AppColors.navy,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.volunteer_activism_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Join Prathyasha',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Help your neighbours as a volunteer or register your relief / news organization.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onJoinAsVolunteer,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46),
                ),
                icon: const Icon(Icons.how_to_reg_rounded, size: 19),
                label: const Text('Want to Help Neighbor'),
              ),
              if (onRegisterOrganization != null) ...[
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: onRegisterOrganization,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.navy,
                    minimumSize: const Size.fromHeight(46),
                  ),
                  icon: const Icon(Icons.add_business_rounded, size: 19),
                  label: const Text('Register as Organization'),
                ),
              ],
              if (onOpenLogin != null) ...[
                const SizedBox(height: 10),
                Divider(color: Colors.white.withValues(alpha: 0.18), height: 1),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: onOpenLogin,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(38),
                  ),
                  icon: const Icon(Icons.login_rounded, size: 17),
                  label: const Text('Already registered? Login'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.22)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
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
