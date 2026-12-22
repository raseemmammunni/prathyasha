import 'package:flutter/material.dart';

import 'data/mock_data.dart';
import 'data/weather_mock_data.dart';
import 'models/chat_message.dart';
import 'models/help_ticket.dart';
import 'models/radio_channel.dart';
import 'models/squad.dart';
import 'models/volunteer_opportunity.dart';
import 'screens/alerts_weather_screen.dart';
import 'screens/dispatch_screen.dart';
import 'screens/emergency_info_screen.dart';
import 'screens/programs_and_drives_screen.dart';
import 'screens/public_help_screen.dart';
import 'screens/squad_chat_screen.dart';
import 'screens/squad_screen.dart';
import 'screens/walkie_talkie_screen.dart';
import 'services/location_service.dart';
import 'theme/app_theme.dart';
import 'widgets/brand_app_bar.dart';
import 'widgets/request_modals.dart';
import 'widgets/volunteer_registration_sheet.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.locationService});

  final LocationService? locationService;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _isVolunteerMode = false;
  int _publicIndex = 0;
  int _volunteerIndex = 0;
  bool _showMalayalam = false;
  int _ticketCounter = 2419;
  int _messageCounter = 8;

  late final LocationService _locationService =
      widget.locationService ?? const LocationService();
  DetectedLocation _detectedLocation = const DetectedLocation.detecting();
  String _selectedDistrict = WeatherMockData.defaultDistrict;
  final Set<String> _checkedActionIds = <String>{'rain-2'};

  late List<HelpTicket> _tickets = MockData.initialTickets();
  late List<VolunteerOpportunity> _opportunities =
      MockData.initialOpportunities();
  late List<ChatMessage> _chatMessages = MockData.initialChatMessages();
  late List<RadioTransmission> _transmissions =
      MockData.initialTransmissions();
  VolunteerProfile _profile = MockData.currentVolunteer;

  @override
  void initState() {
    super.initState();
    _detectLocationOnLaunch();
  }

  Future<void> _detectLocationOnLaunch() async {
    final result = await _locationService.detectCurrentLocation(
      fallbackDistrict: _selectedDistrict,
    );
    if (!mounted) return;
    // Do not override if the user manually picked a district while detecting.
    if (_detectedLocation.status == LocationDetectionStatus.manual) return;
    setState(() {
      _detectedLocation = result;
      _selectedDistrict = result.district;
    });
  }

  String _nextTicketId() => 'TKT-${_ticketCounter++}';

  List<HelpTicket> get _submittedPublicTickets =>
      _tickets.where((t) => t.createdByUser).toList();

  List<HelpTicket> get _myActiveTickets => _tickets
      .where(
        (t) =>
            t.isAssignedToMe &&
            (t.status == TicketStatus.claimed ||
                t.status == TicketStatus.enRoute),
      )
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

  void _toggleMode() {
    setState(() {
      _isVolunteerMode = !_isVolunteerMode;
    });
  }

  void _selectDistrict(String district) {
    setState(() {
      _selectedDistrict = district;
      _detectedLocation = DetectedLocation.manual(district);
    });
  }

  void _toggleActionItem(String id) {
    setState(() {
      if (_checkedActionIds.contains(id)) {
        _checkedActionIds.remove(id);
      } else {
        _checkedActionIds.add(id);
      }
    });
  }

  Future<void> _openAlertsRoute() {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeCtx) => StatefulBuilder(
          builder: (ctx, setModalState) => Scaffold(
            appBar: AppBar(
              title: const Text('Alerts & Weather'),
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.navy,
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: AlertsWeatherScreen(
                  selectedDistrict: _selectedDistrict,
                  checkedActionIds: _checkedActionIds,
                  showMalayalam: _showMalayalam,
                  onSelectDistrict: (district) {
                    _selectDistrict(district);
                    setModalState(() {});
                  },
                  onToggleActionItem: (id) {
                    _toggleActionItem(id);
                    setModalState(() {});
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openRegistration({bool editingExisting = false}) async {
    final profile = await showVolunteerRegistrationSheet(
      context,
      existingProfile: editingExisting ? _profile : null,
    );
    if (profile == null || !mounted) return;
    setState(() {
      _profile = profile;
      _isVolunteerMode = true;
      if (!editingExisting) {
        _volunteerIndex = 0;
      }
    });
    _showMessage(
      'Welcome, ${profile.name}! Demo-verified under ${profile.squadName}.',
      backgroundColor: AppColors.green,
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
      'Blood alert ${ticket.id} submitted live for ${ticket.bloodGroup}.',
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

  Future<void> _claimTicket(HelpTicket ticket) async {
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
          'Assign "${ticket.title}" (${ticket.id}) to ${_profile.squadName}? You can then update it to En Route and Completed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Claim Ticket'),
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

  void _markEnRoute(HelpTicket ticket) {
    setState(() {
      _tickets = _tickets.map((t) {
        if (t.id != ticket.id) return t;
        return t.copyWith(status: TicketStatus.enRoute);
      }).toList();
    });
    _showMessage(
      '${ticket.id} updated to En Route.',
      backgroundColor: AppColors.navy,
    );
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

  void _sendChatMessage({
    required ChatChannelId channel,
    required String body,
    String? attachmentLabel,
  }) {
    final now = TimeOfDay.now();
    final formatted =
        '${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';

    setState(() {
      _chatMessages = [
        ..._chatMessages,
        ChatMessage(
          id: 'MSG-${_messageCounter++}',
          channel: channel,
          senderName: _profile.name,
          senderSquad: _profile.squadName,
          body: body,
          timestamp: formatted,
          isMe: true,
          attachmentLabel: attachmentLabel,
        ),
      ];
    });
  }

  void _addTransmission(RadioTransmission tx) {
    setState(() {
      _transmissions = [tx, ..._transmissions];
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeTicketCount = _myActiveTickets.length;

    final publicScreens = [
      PublicHelpScreen(
        submittedTickets: _submittedPublicTickets,
        detectedLocation: _detectedLocation,
        onSelectDistrict: _selectDistrict,
        onOpenAlertsTab: () => setState(() => _publicIndex = 1),
        showMalayalam: _showMalayalam,
        onRequestBlood: _openBloodModal,
        onRequestFood: _openFoodModal,
        onRequestDisaster: _openDisasterModal,
      ),
      AlertsWeatherScreen(
        selectedDistrict: _selectedDistrict,
        onSelectDistrict: _selectDistrict,
        checkedActionIds: _checkedActionIds,
        onToggleActionItem: _toggleActionItem,
        showMalayalam: _showMalayalam,
      ),
      EmergencyInfoScreen(
        showMalayalam: _showMalayalam,
        onJoinAsVolunteer: () => _openRegistration(editingExisting: false),
      ),
    ];

    final volunteerScreens = [
      DispatchScreen(
        tickets: _tickets,
        onDuty: _profile.onDuty,
        squadName: _profile.squadName,
        detectedLocation: _detectedLocation,
        onSelectDistrict: _selectDistrict,
        onOpenWeatherAlerts: _openAlertsRoute,
        showMalayalam: _showMalayalam,
        onToggleDuty: _toggleDuty,
        onClaimTicket: _claimTicket,
        onMarkEnRoute: _markEnRoute,
        onCompleteTicket: _completeTicket,
      ),
      ProgramsAndDrivesScreen(
        opportunities: _opportunities,
        showMalayalam: _showMalayalam,
        onToggleJoin: _toggleOpportunityJoin,
      ),
      SquadChatScreen(
        messages: _chatMessages,
        tickets: _tickets,
        currentProfile: _profile,
        onSendMessage: _sendChatMessage,
      ),
      WalkieTalkieScreen(
        transmissions: _transmissions,
        currentProfile: _profile,
        onAddTransmission: _addTransmission,
      ),
      SquadScreen(
        profile: _profile,
        activeTickets: _myActiveTickets,
        roster: MockData.squadRoster,
        showMalayalam: _showMalayalam,
        onToggleDuty: _toggleDuty,
        onMarkEnRoute: _markEnRoute,
        onCompleteTicket: _completeTicket,
        onEditRegistration: () => _openRegistration(editingExisting: true),
      ),
    ];

    return Scaffold(
      appBar: BrandAppBar(
        showMalayalam: _showMalayalam,
        isVolunteerMode: _isVolunteerMode,
        onToggleMode: _toggleMode,
        onToggleLanguage: () =>
            setState(() => _showMalayalam = !_showMalayalam),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: _isVolunteerMode
              ? IndexedStack(
                  index: _volunteerIndex,
                  children: volunteerScreens,
                )
              : IndexedStack(
                  index: _publicIndex,
                  children: publicScreens,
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
        child: _isVolunteerMode
            ? NavigationBar(
                selectedIndex: _volunteerIndex,
                onDestinationSelected: (idx) =>
                    setState(() => _volunteerIndex = idx),
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.assignment_outlined),
                    selectedIcon: Icon(Icons.assignment_rounded),
                    label: 'Dispatch',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.verified_outlined),
                    selectedIcon: Icon(Icons.verified_rounded),
                    label: 'Programs',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.forum_outlined),
                    selectedIcon: Icon(Icons.forum_rounded),
                    label: 'Chat',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.settings_input_antenna_outlined),
                    selectedIcon: Icon(Icons.settings_input_antenna_rounded),
                    label: 'Radio',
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
              )
            : NavigationBar(
                selectedIndex: _publicIndex,
                onDestinationSelected: (idx) =>
                    setState(() => _publicIndex = idx),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.emergency_outlined),
                    selectedIcon: Icon(Icons.emergency_rounded),
                    label: 'Get Help',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.thunderstorm_outlined),
                    selectedIcon: Icon(Icons.thunderstorm_rounded),
                    label: 'Alerts & News',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.support_agent_outlined),
                    selectedIcon: Icon(Icons.support_agent_rounded),
                    label: 'Emergency Info',
                  ),
                ],
              ),
      ),
    );
  }
}
