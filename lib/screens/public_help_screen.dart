import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/mock_data.dart';
import '../data/weather_mock_data.dart';
import '../models/community_hub.dart';
import '../models/help_ticket.dart';
import '../models/program.dart';
import '../models/weather_alert.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/action_card.dart';
import '../widgets/app_card.dart';
import '../widgets/district_alert_widgets.dart';
import '../widgets/live_home_hero_card.dart';
import '../widgets/status_pill.dart';

/// Public Mode home tab: single prominent live Hero Card (auto-detected
/// location, IMD alert color, real-time clock, weather & next steps),
/// panic-friendly emergency request buttons, today's free Pothichoru meal
/// points, and a clean read-only status tracker for submitted requests.
class PublicHelpScreen extends StatelessWidget {
  const PublicHelpScreen({
    super.key,
    required this.submittedTickets,
    required this.detectedLocation,
    required this.onSelectDistrict,
    required this.onOpenAlertsTab,
    required this.showMalayalam,
    required this.onRequestBlood,
    required this.onRequestFood,
    required this.onRequestDisaster,
    this.liveWeather,
    this.onRefreshLocation,
    this.safetyCheckIns = const [],
    this.onPostCheckIn,
  });

  final List<HelpTicket> submittedTickets;
  final DetectedLocation detectedLocation;
  final ValueChanged<String> onSelectDistrict;
  final VoidCallback onOpenAlertsTab;
  final bool showMalayalam;
  final VoidCallback onRequestBlood;
  final VoidCallback onRequestFood;
  final VoidCallback onRequestDisaster;
  final DistrictWeather? liveWeather;
  final VoidCallback? onRefreshLocation;
  final List<SafetyCheckIn> safetyCheckIns;
  final ValueChanged<SafetyCheckIn>? onPostCheckIn;

  void _openCheckInSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final locationCtrl = TextEditingController(
      text: detectedLocation.displayLabel,
    );
    final noteCtrl = TextEditingController(
      text: 'Safe indoors and reachable by phone.',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.viewInsetsOf(ctx).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Mark Myself Safe',
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Let your family and neighbours know you are safe right now.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Full Name / Family Name',
                hintText: 'e.g. Meera & Family',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: locationCtrl,
              decoration: const InputDecoration(
                labelText: 'Current Area / Camp',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Note'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                onPostCheckIn?.call(
                  SafetyCheckIn(
                    id: 'CHK-${DateTime.now().millisecondsSinceEpoch % 10000}',
                    personName: name,
                    locationLabel: locationCtrl.text.trim().isEmpty
                        ? detectedLocation.displayLabel
                        : locationCtrl.text.trim(),
                    note: noteCtrl.text.trim(),
                    timestamp: DateFormat('h:mm a').format(DateTime.now()),
                  ),
                );
                Navigator.of(ctx).pop();
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.verified_user_rounded),
              label: const Text('Post "I Am Safe" Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDistrict(BuildContext context) async {
    final chosen = await showDistrictPickerSheet(
      context,
      selectedDistrict: detectedLocation.district,
    );
    if (chosen != null && chosen != detectedLocation.district) {
      onSelectDistrict(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mealDrops = MockData.featuredPothichoruProgram.drops;
    final weather =
        liveWeather ?? WeatherMockData.forDistrict(detectedLocation.district);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // Single unified Hero Card combining location, alert badge, live clock,
        // weather metrics, and one-tap "Alerts & Next Steps →" CTA
        LiveHomeHeroCard(
          weather: weather,
          detectedLocation: detectedLocation,
          onTapLocation: () => _pickDistrict(context),
          onRefreshLocation: onRefreshLocation,
          onOpenAlerts: onOpenAlertsTab,
        ),
        const SizedBox(height: 18),

        Text(
          'Need Help Right Now?',
          style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 2),
        Text(
          showMalayalam
              ? 'സഹായം ആവശ്യമുണ്ടോ? · ലോഗിൻ ആവശ്യമില്ല'
              : '12 volunteers nearby · Tap any option · No login required',
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 14),

        // 3 Existing emergency request cards
        EmergencyActionCard(
          title: 'Request Blood',
          malayalamLabel: showMalayalam ? 'രക്തം ആവശ്യമാണ്' : null,
          subtitle: 'Blood group chips, hospital name & urgent donor alert',
          icon: Icons.bloodtype_rounded,
          accentColor: AppColors.emergencyRed,
          softColor: AppColors.emergencyRedSoft,
          badgeText: 'URGENT',
          badgeColor: AppColors.emergencyRed,
          onTap: onRequestBlood,
        ),
        const SizedBox(height: 10),
        EmergencyActionCard(
          title: 'Request Food',
          malayalamLabel: showMalayalam ? 'ഭക്ഷണ സഹായം' : null,
          subtitle: 'Open food help for anyone in need nearby',
          icon: Icons.restaurant_rounded,
          accentColor: AppColors.amber,
          softColor: AppColors.amberSoft,
          onTap: onRequestFood,
        ),
        const SizedBox(height: 10),
        EmergencyActionCard(
          title: 'Disaster Rescue SOS',
          malayalamLabel: showMalayalam ? 'ദുരന്ത രക്ഷാപ്രവർത്തനം' : null,
          subtitle: 'Flood, landslide, or stranded emergency dispatch',
          icon: Icons.sos_rounded,
          accentColor: AppColors.navy,
          softColor: AppColors.navySoft,
          badgeText: 'SOS',
          badgeColor: AppColors.emergencyRed,
          filled: true,
          onTap: onRequestDisaster,
        ),
        const SizedBox(height: 14),

        // "I am Safe" check-in feature moved to Home tab
        AppCard(
          borderColor: AppColors.greenBorder,
          backgroundColor: AppColors.greenSoft,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.verified_user_rounded,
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
                          'Are you safe right now?',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                          ),
                        ),
                        Text(
                          showMalayalam
                              ? 'ഞാൻ സുരക്ഷിതനാണ് · കുടുംബത്തെ അറിയിക്കുക'
                              : 'Share a quick status check-in with family & neighbours',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (safetyCheckIns.isNotEmpty)
                    StatusPill.verified('${safetyCheckIns.length} SAFE'),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _openCheckInSheet(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  minimumSize: const Size.fromHeight(46),
                ),
                icon: const Icon(Icons.favorite_rounded, size: 18),
                label: const Text('I am Safe'),
              ),
              if (safetyCheckIns.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.greenBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.green,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Latest: ${safetyCheckIns.first.personName} · ${safetyCheckIns.first.locationLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      Text(
                        safetyCheckIns.first.timestamp,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Compact Today's Free Meal Points card (Pothichoru)
        AppCard(
          borderColor: AppColors.greenBorder,
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.greenSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.bento_rounded,
                      color: AppColors.green,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Free Meal Points",
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          showMalayalam
                              ? 'പൊതിച്ചോറ് · Youth Brigade'
                              : 'Pothichoru distributed by Youth Brigade',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.green,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusPill.verified('FREE'),
                ],
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < mealDrops.length; i++) ...[
                _PublicMealRow(drop: mealDrops[i]),
                if (i < mealDrops.length - 1) ...[
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Live status tracker for submitted requests
        Row(
          children: [
            Expanded(
              child: Text(
                'Your Request Status',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                ),
              ),
            ),
            if (submittedTickets.isNotEmpty)
              StatusPill(
                label: '${submittedTickets.length} TRACKED',
                foregroundColor: AppColors.navy,
                backgroundColor: AppColors.navySoft,
                borderColor: AppColors.navyBorder,
                dense: true,
              ),
          ],
        ),
        const SizedBox(height: 10),

        if (submittedTickets.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.track_changes_rounded,
                    color: AppColors.navy,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No active requests submitted yet',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Submit a Blood, Food, or SOS request above to track live volunteer response here.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < submittedTickets.length; i++) ...[
            _PublicStatusTrackerCard(ticket: submittedTickets[i]),
            if (i < submittedTickets.length - 1) const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _PublicMealRow extends StatelessWidget {
  const _PublicMealRow({required this.drop});

  final HospitalDrop drop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                drop.hospitalName,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                drop.gateOrWard,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              drop.time,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
              ),
            ),
            Text(
              '${drop.packetCount} pkts',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.green,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PublicStatusTrackerCard extends StatelessWidget {
  const _PublicStatusTrackerCard({required this.ticket});

  final HelpTicket ticket;

  int get _activeStep => switch (ticket.status) {
    TicketStatus.pending => 0,
    TicketStatus.claimed => 1,
    TicketStatus.enRoute => 2,
    TicketStatus.completed => 3,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final step = _activeStep;
    const labels = ['Received', 'Claimed', 'En Route', 'Done'];

    return AppCard(
      borderColor: ticket.status == TicketStatus.completed
          ? AppColors.greenBorder
          : AppColors.navyBorder,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: StatusPill.forTicket(ticket)),
              const SizedBox(width: 8),
              Text(
                ticket.id,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            ticket.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${ticket.location} · ${ticket.timeAgo}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(labels.length, (i) {
              final reached = i <= step;
              final color = i == step && ticket.status == TicketStatus.completed
                  ? AppColors.green
                  : reached
                      ? AppColors.navy
                      : AppColors.border;
              return Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (i > 0)
                          Expanded(
                            child: Container(
                              height: 3,
                              color: reached ? color : AppColors.border,
                            ),
                          ),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: reached ? color : AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: reached ? color : AppColors.border,
                              width: 2,
                            ),
                          ),
                        ),
                        if (i < labels.length - 1)
                          Expanded(
                            child: Container(
                              height: 3,
                              color: i < step ? color : AppColors.border,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9.5,
                        color: reached ? AppColors.navy : AppColors.textMuted,
                        fontWeight:
                            reached ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
