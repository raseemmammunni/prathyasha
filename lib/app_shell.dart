import 'package:flutter/material.dart';

import 'data/mock_data.dart';
import 'models/help_ticket.dart';
import 'models/squad.dart';
import 'models/volunteer_opportunity.dart';
import 'screens/discover_screen.dart';
import 'screens/home_screen.dart';
import 'screens/programs_screen.dart';
import 'screens/squad_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/brand_app_bar.dart';
import 'widgets/request_modals.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  bool _showMalayalam = false;
  int _ticketCounter = 2419;

  late List<HelpTicket> _tickets = MockData.initialTickets();
  late List<VolunteerOpportunity> _opportunities =
      MockData.initialOpportunities();
  VolunteerProfile _profile = MockData.currentVolunteer;

  String _nextTicketId() => 'TKT-${_ticketCounter++}';

  List<HelpTicket> get _myActiveTickets => _tickets
      .where((t) => t.isAssignedToMe && t.status == TicketStatus.claimed)
      .toList();

  void _showMessage(String message, {Color? backgroundColor}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor ?? AppColors.navy,
      ),
    );
  }

  Future<void> _openBloodModal() async {
    final ticket = await showBloodRequestModal(
      context,
      nextTicketId: _nextTicketId,
      showMalayalam: _showMalayalam,
    );
    if (ticket == null || !mounted) return;
    setState(() => _tickets = [ticket, ..._tickets]);
    _showMessage(
      'Blood alert ${ticket.id} posted live for ${ticket.bloodGroup}.',
      backgroundColor: AppColors.emergencyRed,
    );
  }

  Future<void> _openFoodModal() async {
    final ticket = await showFoodRequestModal(
      context,
      nextTicketId: _nextTicketId,
      showMalayalam: _showMalayalam,
    );
    if (ticket == null || !mounted) return;
    setState(() => _tickets = [ticket, ..._tickets]);
    _showMessage(
      'Open food request ${ticket.id} posted to nearby squads.',
      backgroundColor: AppColors.amberDark,
    );
  }

  Future<void> _openDisasterModal() async {
    final ticket = await showDisasterSosModal(
      context,
      nextTicketId: _nextTicketId,
      showMalayalam: _showMalayalam,
    );
    if (ticket == null || !mounted) return;
    setState(() => _tickets = [ticket, ..._tickets]);
    _showMessage(
      'Disaster SOS ${ticket.id} dispatched to rescue squads.',
      backgroundColor: AppColors.navy,
    );
  }

  Future<void> _respondToTicket(HelpTicket ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        title: const Text('Claim Request?'),
        content: Text(
          'Assign "${ticket.title}" (${ticket.id}) to ${_profile.squadName}? It will appear under My Squad → My Active Tickets.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Respond & Claim'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _tickets = _tickets.map((t) {
        if (t.id != ticket.id) return t;
        return t.copyWith(
          status: TicketStatus.claimed,
          claimedBySquad: _profile.squadName,
          isAssignedToMe: true,
        );
      }).toList();
    });
    _showMessage('${ticket.id} claimed by ${_profile.squadName}.');
  }

  void _completeTicket(HelpTicket ticket) {
    setState(() {
      _tickets = _tickets.map((t) {
        if (t.id != ticket.id) return t;
        return t.copyWith(
          status: TicketStatus.completed,
          isAssignedToMe: false,
        );
      }).toList();

      _profile = _profile.copyWith(
        requestsFulfilled: _profile.requestsFulfilled + 1,
        mealsServed: ticket.type == RequestType.food
            ? _profile.mealsServed + (ticket.headcount ?? 1)
            : _profile.mealsServed,
        bloodUnits: ticket.type == RequestType.blood
            ? _profile.bloodUnits + (ticket.unitsNeeded ?? 1)
            : _profile.bloodUnits,
      );
    });
    _showMessage(
      '${ticket.id} marked completed. Thank you for serving!',
      backgroundColor: AppColors.green,
    );
  }

  void _toggleOpportunityJoin(VolunteerOpportunity opportunity) {
    setState(() {
      _opportunities = _opportunities.map((o) {
        if (o.id != opportunity.id) return o;
        final nextJoined = !o.isJoined;
        final nextFilled = nextJoined
            ? (o.filledSpots + 1).clamp(0, o.totalSpots)
            : (o.filledSpots - 1).clamp(0, o.totalSpots);
        return o.copyWith(isJoined: nextJoined, filledSpots: nextFilled);
      }).toList();
    });
    final joinedNow = !opportunity.isJoined;
    _showMessage(
      joinedNow
          ? 'Joined "${opportunity.title}" with ${opportunity.squad}.'
          : 'Removed RSVP for "${opportunity.title}".',
      backgroundColor: joinedNow ? AppColors.green : AppColors.navy,
    );
  }

  void _toggleDuty() {
    setState(() {
      _profile = _profile.copyWith(onDuty: !_profile.onDuty);
    });
    _showMessage(
      _profile.onDuty
          ? 'You are now marked ON DUTY for nearby alerts.'
          : 'You are now marked OFF DUTY.',
      backgroundColor: _profile.onDuty ? AppColors.green : AppColors.navy,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTicketCount = _myActiveTickets.length;

    final screens = [
      HomeScreen(
        tickets: _tickets,
        showMalayalam: _showMalayalam,
        onRequestBlood: _openBloodModal,
        onRequestFood: _openFoodModal,
        onRequestDisaster: _openDisasterModal,
        onRespondTicket: _respondToTicket,
        onCompleteTicket: _completeTicket,
      ),
      ProgramsScreen(showMalayalam: _showMalayalam),
      DiscoverScreen(
        opportunities: _opportunities,
        showMalayalam: _showMalayalam,
        onToggleJoin: _toggleOpportunityJoin,
      ),
      SquadScreen(
        profile: _profile,
        activeTickets: _myActiveTickets,
        roster: MockData.squadRoster,
        showMalayalam: _showMalayalam,
        onToggleDuty: _toggleDuty,
        onCompleteTicket: _completeTicket,
      ),
    ];

    return Scaffold(
      appBar: BrandAppBar(
        showMalayalam: _showMalayalam,
        subtitle: 'Civic Aid & Disaster Coordination',
        onToggleLanguage: () =>
            setState(() => _showMalayalam = !_showMalayalam),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.emergency_outlined),
              selectedIcon: Icon(Icons.emergency_rounded),
              label: 'Need Help',
            ),
            const NavigationDestination(
              icon: Icon(Icons.verified_outlined),
              selectedIcon: Icon(Icons.verified_rounded),
              label: 'Programs',
            ),
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Discover',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: activeTicketCount > 0,
                backgroundColor: AppColors.navy,
                label: Text('$activeTicketCount'),
                child: const Icon(Icons.groups_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: activeTicketCount > 0,
                backgroundColor: AppColors.navy,
                label: Text('$activeTicketCount'),
                child: const Icon(Icons.groups_rounded),
              ),
              label: 'My Squad',
            ),
          ],
        ),
      ),
    );
  }
}
