import 'package:flutter/material.dart';

import '../models/help_ticket.dart';
import '../theme/app_theme.dart';
import '../widgets/action_card.dart';
import '../widgets/ticket_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.tickets,
    required this.showMalayalam,
    required this.onRequestBlood,
    required this.onRequestFood,
    required this.onRequestDisaster,
    required this.onRespondTicket,
    required this.onCompleteTicket,
  });

  final List<HelpTicket> tickets;
  final bool showMalayalam;
  final VoidCallback onRequestBlood;
  final VoidCallback onRequestFood;
  final VoidCallback onRequestDisaster;
  final ValueChanged<HelpTicket> onRespondTicket;
  final ValueChanged<HelpTicket> onCompleteTicket;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  RequestType? _selectedFilter;

  List<HelpTicket> get _filteredTickets {
    if (_selectedFilter == null) return widget.tickets;
    return widget.tickets.where((t) => t.type == _selectedFilter).toList();
  }

  int get _pendingCount =>
      widget.tickets.where((t) => t.status == TicketStatus.pending).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filteredTickets;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Compact live status banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: const Color(0xFF66BB6A),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.4),
                    width: 2,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Active in Kondotty & Kozhikode • 12 volunteers nearby',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  'LIVE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Header
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Need Help Right Now?',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.showMalayalam
                        ? 'സഹായം ആവശ്യമുണ്ടോ? · ലോഗിൻ ആവശ്യമില്ല'
                        : 'One-tap citizen aid requests · No login required',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 3 Prominent One-Tap Action Cards
        EmergencyActionCard(
          title: 'Request Blood',
          malayalamLabel: widget.showMalayalam ? 'രക്തം ആവശ്യമാണ്' : null,
          subtitle: 'Blood group chips, hospital name & urgent donor alert',
          icon: Icons.bloodtype_rounded,
          accentColor: AppColors.emergencyRed,
          softColor: AppColors.emergencyRedSoft,
          badgeText: 'URGENT',
          badgeColor: AppColors.emergencyRed,
          onTap: widget.onRequestBlood,
        ),
        const SizedBox(height: 10),
        EmergencyActionCard(
          title: 'Request Food',
          malayalamLabel: widget.showMalayalam ? 'ഭക്ഷണ സഹായം' : null,
          subtitle: 'Open food help — any nearby squad or volunteer can fulfill',
          icon: Icons.restaurant_rounded,
          accentColor: AppColors.amber,
          softColor: AppColors.amberSoft,
          onTap: widget.onRequestFood,
        ),
        const SizedBox(height: 10),
        EmergencyActionCard(
          title: 'Disaster Rescue SOS',
          malayalamLabel:
              widget.showMalayalam ? 'ദുരന്ത രക്ഷാപ്രവർത്തനം' : null,
          subtitle: 'Flood, landslide, or stranded emergency dispatch',
          icon: Icons.sos_rounded,
          accentColor: AppColors.navy,
          softColor: AppColors.navySoft,
          badgeText: 'SOS',
          badgeColor: AppColors.emergencyRed,
          filled: true,
          onTap: widget.onRequestDisaster,
        ),
        const SizedBox(height: 26),

        // Live Nearby Requests Header
        Row(
          children: [
            Expanded(
              child: Text(
                'Live Nearby Requests',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _pendingCount > 0
                    ? AppColors.emergencyRedSoft
                    : AppColors.greenSoft,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                border: Border.all(
                  color: _pendingCount > 0
                      ? AppColors.emergencyRedBorder
                      : AppColors.greenBorder,
                ),
              ),
              child: Text(
                '$_pendingCount OPEN',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: _pendingCount > 0
                      ? AppColors.emergencyRedDark
                      : AppColors.green,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Compact type filter bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChipItem(
                label: 'All (${widget.tickets.length})',
                selected: _selectedFilter == null,
                onTap: () => setState(() => _selectedFilter = null),
              ),
              const SizedBox(width: 8),
              _FilterChipItem(
                label: 'Blood',
                selected: _selectedFilter == RequestType.blood,
                selectedColor: AppColors.emergencyRed,
                onTap: () => setState(
                  () => _selectedFilter = RequestType.blood,
                ),
              ),
              const SizedBox(width: 8),
              _FilterChipItem(
                label: 'Food',
                selected: _selectedFilter == RequestType.food,
                selectedColor: AppColors.amber,
                onTap: () => setState(
                  () => _selectedFilter = RequestType.food,
                ),
              ),
              const SizedBox(width: 8),
              _FilterChipItem(
                label: 'Disaster SOS',
                selected: _selectedFilter == RequestType.disaster,
                selectedColor: AppColors.navy,
                onTap: () => setState(
                  () => _selectedFilter = RequestType.disaster,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Live Feed Cards
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.inbox_outlined,
                  size: 32,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 8),
                Text(
                  'No requests in this category right now.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < filtered.length; i++) ...[
            TicketCard(
              ticket: filtered[i],
              showCompleteButton: filtered[i].isAssignedToMe,
              onRespond: filtered[i].status == TicketStatus.pending
                  ? () => widget.onRespondTicket(filtered[i])
                  : null,
              onComplete: filtered[i].isAssignedToMe &&
                      filtered[i].status == TicketStatus.claimed
                  ? () => widget.onCompleteTicket(filtered[i])
                  : null,
            ),
            if (i < filtered.length - 1) const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor = AppColors.navy,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: selectedColor,
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? selectedColor : AppColors.border),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: selected ? Colors.white : AppColors.textSecondary,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (_) => onTap(),
    );
  }
}
