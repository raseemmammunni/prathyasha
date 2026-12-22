import 'package:flutter/material.dart';

import '../data/weather_mock_data.dart';
import '../models/help_ticket.dart';
import '../models/weather_alert.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/district_alert_widgets.dart';
import '../widgets/live_home_hero_card.dart';
import '../widgets/status_pill.dart';
import '../widgets/ticket_card.dart';

enum _DispatchFilter {
  all,
  blood,
  food,
  sos,
  urgent;

  String get label => switch (this) {
    _DispatchFilter.all => 'All',
    _DispatchFilter.blood => 'Blood',
    _DispatchFilter.food => 'Food',
    _DispatchFilter.sos => 'SOS',
    _DispatchFilter.urgent => 'Urgent',
  };
}

class DispatchScreen extends StatefulWidget {
  const DispatchScreen({
    super.key,
    required this.tickets,
    required this.onDuty,
    required this.squadName,
    required this.detectedLocation,
    required this.onSelectDistrict,
    required this.onOpenWeatherAlerts,
    required this.showMalayalam,
    required this.onToggleDuty,
    required this.onClaimTicket,
    required this.onMarkEnRoute,
    required this.onCompleteTicket,
    this.liveWeather,
    this.onOpenMap,
    this.onOpenCommunityHub,
    this.onRefreshLocation,
  });

  final List<HelpTicket> tickets;
  final bool onDuty;
  final String squadName;
  final DetectedLocation detectedLocation;
  final ValueChanged<String> onSelectDistrict;
  final VoidCallback onOpenWeatherAlerts;
  final bool showMalayalam;
  final VoidCallback onToggleDuty;
  final ValueChanged<HelpTicket> onClaimTicket;
  final ValueChanged<HelpTicket> onMarkEnRoute;
  final ValueChanged<HelpTicket> onCompleteTicket;
  final DistrictWeather? liveWeather;
  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenCommunityHub;
  final VoidCallback? onRefreshLocation;

  @override
  State<DispatchScreen> createState() => _DispatchScreenState();
}

class _DispatchScreenState extends State<DispatchScreen> {
  _DispatchFilter _selectedFilter = _DispatchFilter.all;

  Future<void> _pickDistrict() async {
    final chosen = await showDistrictPickerSheet(
      context,
      selectedDistrict: widget.detectedLocation.district,
    );
    if (chosen != null && chosen != widget.detectedLocation.district) {
      widget.onSelectDistrict(chosen);
    }
  }

  List<HelpTicket> get _filteredTickets {
    return widget.tickets.where((t) {
      return switch (_selectedFilter) {
        _DispatchFilter.all => true,
        _DispatchFilter.blood => t.type == RequestType.blood,
        _DispatchFilter.food => t.type == RequestType.food,
        _DispatchFilter.sos => t.type == RequestType.disaster,
        _DispatchFilter.urgent =>
          t.isUrgent && t.status != TicketStatus.completed,
      };
    }).toList();
  }

  Color _chipColor(_DispatchFilter filter) => switch (filter) {
    _DispatchFilter.blood => AppColors.emergencyRed,
    _DispatchFilter.food => AppColors.amber,
    _DispatchFilter.sos => AppColors.navy,
    _DispatchFilter.urgent => AppColors.emergencyRed,
    _DispatchFilter.all => AppColors.navy,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filteredTickets;
    final weather = widget.liveWeather ??
        WeatherMockData.forDistrict(widget.detectedLocation.district);
    final openCount =
        widget.tickets.where((t) => t.status == TicketStatus.pending).length;
    final activeCount = widget.tickets
        .where(
          (t) =>
              t.isAssignedToMe &&
              (t.status == TicketStatus.claimed ||
                  t.status == TicketStatus.enRoute),
        )
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // Same unified live date/time/location/weather Hero Card as Public Mode
        LiveHomeHeroCard(
          weather: weather,
          detectedLocation: widget.detectedLocation,
          onTapLocation: _pickDistrict,
          onRefreshLocation: widget.onRefreshLocation,
          onOpenAlerts: widget.onOpenWeatherAlerts,
        ),
        const SizedBox(height: 12),

        if (widget.onOpenMap != null || widget.onOpenCommunityHub != null) ...[
          Row(
            children: [
              if (widget.onOpenMap != null)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onOpenMap,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      backgroundColor: AppColors.surface,
                    ),
                    icon: const Icon(Icons.map_outlined, size: 17),
                    label: const Text('Relief Map'),
                  ),
                ),
              if (widget.onOpenMap != null && widget.onOpenCommunityHub != null)
                const SizedBox(width: 8),
              if (widget.onOpenCommunityHub != null)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onOpenCommunityHub,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      backgroundColor: AppColors.surface,
                    ),
                    icon: const Icon(Icons.inventory_2_outlined, size: 17),
                    label: const Text('Supplies & Safe'),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],

        // Volunteer On-Duty Header Card
        AppCard(
          borderColor: widget.onDuty ? AppColors.greenBorder : AppColors.border,
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: widget.onDuty
                      ? AppColors.greenSoft
                      : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  widget.onDuty
                      ? Icons.radar_rounded
                      : Icons.pause_circle_outline_rounded,
                  color: widget.onDuty ? AppColors.green : AppColors.textMuted,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.onDuty ? 'On Duty · Receiving Alerts' : 'Off Duty',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.squadName} • $openCount open · $activeCount assigned to you',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: widget.onDuty,
                activeThumbColor: AppColors.green,
                onChanged: (_) => widget.onToggleDuty(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Feed title + workflow hint
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dispatch Feed',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.showMalayalam
                        ? 'സന്നദ്ധ വിതരണം · Claim → En Route → Completed'
                        : 'Workflow: Claim → En Route → Completed',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            StatusPill(
              label: '$openCount PENDING',
              foregroundColor: openCount > 0
                  ? AppColors.emergencyRedDark
                  : AppColors.green,
              backgroundColor: openCount > 0
                  ? AppColors.emergencyRedSoft
                  : AppColors.greenSoft,
              borderColor: openCount > 0
                  ? AppColors.emergencyRedBorder
                  : AppColors.greenBorder,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Filters: All, Blood, Food, SOS, Urgent
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _DispatchFilter.values.map((filter) {
              final selected = _selectedFilter == filter;
              final color = _chipColor(filter);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    filter == _DispatchFilter.all
                        ? 'All (${widget.tickets.length})'
                        : filter.label,
                  ),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: color,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(color: selected ? color : AppColors.border),
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _selectedFilter = filter),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.inbox_outlined,
                  size: 32,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 8),
                Text(
                  'No dispatch tickets match this filter.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < filtered.length; i++) ...[
            TicketCard(
              ticket: filtered[i],
              respondLabel: 'Claim Ticket',
              showCompleteButton: filtered[i].isAssignedToMe,
              onRespond: filtered[i].status == TicketStatus.pending
                  ? () => widget.onClaimTicket(filtered[i])
                  : null,
              onMarkEnRoute: filtered[i].isAssignedToMe &&
                      filtered[i].status == TicketStatus.claimed
                  ? () => widget.onMarkEnRoute(filtered[i])
                  : null,
              onComplete: filtered[i].isAssignedToMe &&
                      (filtered[i].status == TicketStatus.claimed ||
                          filtered[i].status == TicketStatus.enRoute)
                  ? () => widget.onCompleteTicket(filtered[i])
                  : null,
            ),
            if (i < filtered.length - 1) const SizedBox(height: 12),
          ],
      ],
    );
  }
}
