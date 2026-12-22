import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/squad.dart';
import '../theme/app_theme.dart';
import 'status_pill.dart';

Future<void> showVolunteerIdCardSheet(
  BuildContext context, {
  required VolunteerProfile profile,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _VolunteerIdCardSheet(profile: profile),
  );
}

class _VolunteerIdCardSheet extends StatelessWidget {
  const _VolunteerIdCardSheet({required this.profile});

  final VolunteerProfile profile;

  String get _qrPayload =>
      'PRATHYASHA-KL|ID:${profile.memberId}|NAME:${profile.name}|'
      'SQUAD:${profile.squadName}|BG:${profile.bloodGroup}|'
      'VERIFIED:${profile.isVerified}|LOC:${profile.baseLocation}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 480,
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.navyBorder, width: 1.5),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // Navy Header Band
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.navy, AppColors.navyLight],
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.health_and_safety_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PRATHYASHA · KERALA',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                Text(
                                  'Digital Volunteer Pass',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (profile.isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.green,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: Colors.white,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'VERIFIED',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Body
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: AppColors.navySoft,
                                child: Text(
                                  profile.initials,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      profile.name,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            color: AppColors.navy,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    Text(
                                      '${profile.squadName} · ${profile.role}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    Text(
                                      profile.baseLocation,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: AppColors.textMuted,
                                            fontSize: 11.5,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Crisp High-Contrast QR Container (always white for scanners)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: QrImageView(
                              data: _qrPayload,
                              version: QrVersions.auto,
                              size: 160,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: AppColors.navy,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'ID: ${profile.memberId}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Present at hospital gates & relief checkpoints for quick verification.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 10),

                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            alignment: WrapAlignment.center,
                            children: [
                              StatusPill(
                                label: 'BLOOD ${profile.bloodGroup}',
                                icon: Icons.bloodtype_rounded,
                                foregroundColor: AppColors.emergencyRedDark,
                                backgroundColor: AppColors.emergencyRedSoft,
                                borderColor: AppColors.emergencyRedBorder,
                                dense: true,
                              ),
                              StatusPill(
                                label: profile.availableToDonate
                                    ? 'DONOR READY'
                                    : 'DONOR PAUSED',
                                foregroundColor: profile.availableToDonate
                                    ? AppColors.green
                                    : AppColors.textSecondary,
                                backgroundColor: profile.availableToDonate
                                    ? AppColors.greenSoft
                                    : AppColors.surfaceMuted,
                                borderColor: profile.availableToDonate
                                    ? AppColors.greenBorder
                                    : AppColors.border,
                                dense: true,
                              ),
                              StatusPill(
                                label: profile.onDuty ? 'ON DUTY' : 'OFF DUTY',
                                foregroundColor: AppColors.navy,
                                backgroundColor: AppColors.navySoft,
                                borderColor: AppColors.navyBorder,
                                dense: true,
                              ),
                            ],
                          ),
                          if (profile.skills.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: profile.skills
                                  .map((s) => SkillChip(label: s))
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close Pass'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
