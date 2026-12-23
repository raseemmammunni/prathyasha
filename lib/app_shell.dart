import 'package:flutter/material.dart';

import 'data/mock_data.dart';
import 'data/organization_mock_data.dart';
import 'data/weather_mock_data.dart';
import 'models/chat_message.dart';
import 'models/community_hub.dart';
import 'models/help_ticket.dart';
import 'models/organization.dart';
import 'models/radio_channel.dart';
import 'models/squad.dart';
import 'models/volunteer_opportunity.dart';
import 'models/weather_alert.dart';
import 'screens/alerts_weather_screen.dart';
import 'screens/community_hub_screen.dart';
import 'screens/dispatch_screen.dart';
import 'screens/emergency_info_screen.dart';
import 'screens/organization_portal_screen.dart';
import 'screens/programs_and_drives_screen.dart';
import 'screens/public_help_screen.dart';
import 'screens/relief_map_screen.dart';
import 'screens/squad_chat_screen.dart';
import 'screens/squad_screen.dart';
import 'screens/walkie_talkie_screen.dart';
import 'services/location_service.dart';
import 'services/weather_service.dart';
import 'theme/app_theme.dart';
import 'widgets/brand_app_bar.dart';
import 'widgets/login_sheet.dart';
import 'widgets/request_modals.dart';
import 'widgets/volunteer_registration_sheet.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.locationService,
    this.weatherService,
    this.isDarkMode = false,
    this.onToggleTheme,
  });

  final LocationService? locationService;
  final WeatherService? weatherService;
  final bool isDarkMode;
  final VoidCallback? onToggleTheme;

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
  late final WeatherService _weatherService =
      widget.weatherService ?? WeatherService();

  DetectedLocation _detectedLocation = const DetectedLocation.detecting();
  String _selectedDistrict = WeatherMockData.defaultDistrict;
  DistrictWeather? _liveWeather;
  bool _isWeatherLive = false;
  bool _isRefreshingWeather = false;

  final Set<String> _checkedActionIds = <String>{'rain-2'};

  late List<HelpTicket> _tickets = MockData.initialTickets();
  late List<VolunteerOpportunity> _opportunities =
      MockData.initialOpportunities();
  late List<ChatMessage> _chatMessages = MockData.initialChatMessages();
  late List<RadioTransmission> _transmissions =
      MockData.initialTransmissions();
  late List<CampSupplyNeed> _campSupplies = CommunityMockData.initialSupplies();
  late List<SupplyOffer> _supplyOffers = CommunityMockData.initialOffers();
  late List<SafetyCheckIn> _safetyCheckIns =
      CommunityMockData.initialCheckIns();
  late List<OrganizationProfile> _organizations =
      OrganizationMockData.initialOrganizations();
  late List<OrgVolunteerRecord> _orgVolunteers =
      OrganizationMockData.initialVolunteers();
  late List<AppreciationCertificate> _certificates =
      OrganizationMockData.initialCertificates();
  VolunteerProfile _profile = MockData.currentVolunteer;

  @override
  void initState() {
    super.initState();
    _detectLocationOnLaunch();
    _fetchWeatherFor(_selectedDistrict);
  }

  Future<void> _detectLocationOnLaunch() async {
    final result = await _locationService.detectCurrentLocation(
      fallbackDistrict: _selectedDistrict,
    );
    if (!mounted) return;
    if (_detectedLocation.status == LocationDetectionStatus.manual) return;
    final districtChanged = result.district != _selectedDistrict;
    setState(() {
      _detectedLocation = result;
      _selectedDistrict = result.district;
    });
    if (districtChanged) {
      _fetchWeatherFor(result.district);
    }
  }

  Future<void> _refreshExactLocation() async {
    setState(() {
      _detectedLocation = DetectedLocation.detecting(
        district: _selectedDistrict,
      );
    });
    final result = await _locationService.detectCurrentLocation(
      fallbackDistrict: _selectedDistrict,
    );
    if (!mounted) return;
    final districtChanged = result.district != _selectedDistrict;
    setState(() {
      _detectedLocation = result;
      _selectedDistrict = result.district;
    });
    if (districtChanged) {
      _fetchWeatherFor(result.district);
    }
  }

  Future<void> _fetchWeatherFor(
    String district, {
    bool forceRefresh = false,
  }) async {
    setState(() => _isRefreshingWeather = true);
    final result = await _weatherService.fetchForDistrict(
      district,
      forceRefresh: forceRefresh,
    );
    if (!mounted || district != _selectedDistrict) {
      if (mounted) {
        setState(() => _isRefreshingWeather = false);
      }
      return;
    }
    setState(() {
      _liveWeather = result.weather;
      _isWeatherLive = result.isLive;
      _isRefreshingWeather = false;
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
      _liveWeather = WeatherMockData.forDistrict(district);
      _isWeatherLive = false;
    });
    _fetchWeatherFor(district);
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

  void _pledgeSupply(CampSupplyNeed supply) {
    setState(() {
      _campSupplies = _campSupplies.map((s) {
        if (s.id != supply.id) return s;
        return s.copyWith(
          pledgedQty: (s.pledgedQty + 5).clamp(0, s.neededQty),
        );
      }).toList();
    });
    _showMessage(
      'Thank you! Pledged +5 ${supply.unitLabel} for ${supply.campName}.',
      backgroundColor: AppColors.green,
    );
  }

  void _addSupplyOffer(SupplyOffer offer) {
    setState(() {
      _supplyOffers = [offer, ..._supplyOffers];
    });
    _showMessage(
      'Supply offer posted: ${offer.itemName} (${offer.quantityLabel}).',
      backgroundColor: AppColors.green,
    );
  }

  void _addSupplyRequest(CampSupplyNeed request) {
    setState(() {
      _campSupplies = [request, ..._campSupplies];
    });
    _showMessage(
      'Supply request posted: ${request.itemName}.',
      backgroundColor: AppColors.amber,
    );
  }

  void _postCheckIn(SafetyCheckIn checkIn) {
    setState(() {
      _safetyCheckIns = [checkIn, ..._safetyCheckIns];
    });
    _showMessage(
      '${checkIn.personName} marked safe.',
      backgroundColor: AppColors.green,
    );
  }

  Future<void> _openMapRoute() {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReliefMapScreen(detectedLocation: _detectedLocation),
      ),
    );
  }

  Future<void> _openCommunityHubRoute() {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (ctx, setModalState) => CommunityHubScreen(
            supplies: _campSupplies,
            offers: _supplyOffers,
            defaultLocation: _detectedLocation.displayLabel,
            onPledgeSupply: (item) {
              _pledgeSupply(item);
              setModalState(() {});
            },
            onAddOffer: (offer) {
              _addSupplyOffer(offer);
              setModalState(() {});
            },
            onAddSupplyRequest: (req) {
              _addSupplyRequest(req);
              setModalState(() {});
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openAlertsRoute() {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (ctx, setModalState) => Scaffold(
            appBar: AppBar(
              title: const Text('Alerts & Weather'),
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: AlertsWeatherScreen(
                  selectedDistrict: _selectedDistrict,
                  liveWeather: _liveWeather,
                  isWeatherLive: _isWeatherLive,
                  isRefreshingWeather: _isRefreshingWeather,
                  checkedActionIds: _checkedActionIds,
                  showMalayalam: _showMalayalam,
                  onRefreshWeather: () async {
                    await _fetchWeatherFor(
                      _selectedDistrict,
                      forceRefresh: true,
                    );
                    setModalState(() {});
                  },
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

  List<String> get _registrationOrgOptions => [
    ..._organizations.map((o) => o.name),
    'Independent Volunteer',
  ];

  void _syncProfileApproval(OrgVolunteerRecord record) {
    if (record.id != _profile.memberId && !record.isCurrentUser) return;
    _profile = _profile.copyWith(
      approvalStatus: record.approvalStatus,
      isVerified: record.approvalStatus == VolunteerApprovalStatus.approved,
      verifiedByAuthority: record.verifiedByAuthority,
    );
  }

  Future<void> _openLoginSheet({
    LoginAccountType initialType = LoginAccountType.volunteer,
  }) async {
    final result = await showLoginSheet(
      context,
      organizations: _organizations,
      currentVolunteer: _profile,
      initialType: initialType,
    );
    if (result == null || !mounted) return;
    if (result.type == LoginAccountType.organization &&
        result.organization != null) {
      await _openOrgPortalRoute(initialOrgId: result.organization!.id);
      return;
    }
    setState(() {
      _isVolunteerMode = true;
      _volunteerIndex = 0;
    });
    _showMessage(
      'Logged in as Volunteer (${result.username}).',
      backgroundColor: AppColors.green,
    );
  }

  Future<void> _openOrgPortalRoute({
    bool openCreateOrgOnLaunch = false,
    String? initialOrgId,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (ctx, setModalState) => OrganizationPortalScreen(
            organizations: _organizations,
            volunteers: _orgVolunteers,
            certificates: _certificates,
            openCreateOrgOnLaunch: openCreateOrgOnLaunch,
            initialOrgId: initialOrgId,
            onCreateOrganization: (org) {
              setState(() => _organizations = [..._organizations, org]);
              setModalState(() {});
            },
            onApproveVolunteer: (volunteer, authorityName) {
              final updated = volunteer.copyWith(
                approvalStatus: VolunteerApprovalStatus.approved,
                verifiedByAuthority: authorityName,
              );
              setState(() {
                _orgVolunteers = _orgVolunteers
                    .map((v) => v.id == volunteer.id ? updated : v)
                    .toList();
                _syncProfileApproval(updated);
              });
              setModalState(() {});
            },
            onRejectVolunteer: (volunteer) {
              final updated = volunteer.copyWith(
                approvalStatus: VolunteerApprovalStatus.rejected,
                verifiedByAuthority: null,
              );
              setState(() {
                _orgVolunteers = _orgVolunteers
                    .map((v) => v.id == volunteer.id ? updated : v)
                    .toList();
                _syncProfileApproval(updated);
              });
              setModalState(() {});
            },
            onBulkAddVolunteers: (batch) {
              setState(() => _orgVolunteers = [...batch, ..._orgVolunteers]);
              setModalState(() {});
            },
            onIssueCertificate: (cert) {
              setState(() => _certificates = [cert, ..._certificates]);
              setModalState(() {});
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openRegistration({bool editingExisting = false}) async {
    final profile = await showVolunteerRegistrationSheet(
      context,
      existingProfile: editingExisting ? _profile : null,
      organizationOptions: _registrationOrgOptions,
    );
    if (profile == null || !mounted) return;
    setState(() {
      _profile = profile;
      _isVolunteerMode = true;
      if (!editingExisting) {
        _volunteerIndex = 0;
      }

      if (!profile.isIndependent) {
        final record = OrgVolunteerRecord(
          id: profile.memberId,
          name: profile.name,
          phone: profile.phone,
          address: profile.address,
          aadhaarNumber: profile.aadhaarNumber,
          district: profile.baseLocation,
          organizationName: profile.squadName,
          role: profile.role,
          bloodGroup: profile.bloodGroup,
          skills: profile.skills,
          approvalStatus: profile.approvalStatus,
          missionsCount: profile.requestsFulfilled,
          mealsServed: profile.mealsServed,
          bloodUnits: profile.bloodUnits,
          verifiedByAuthority: profile.verifiedByAuthority,
          isCurrentUser: true,
        );
        final exists = _orgVolunteers.any((v) => v.id == record.id);
        _orgVolunteers = exists
            ? _orgVolunteers.map((v) => v.id == record.id ? record : v).toList()
            : [record, ..._orgVolunteers];
      }
    });

    final msg = profile.isIndependent
        ? 'Welcome, ${profile.name}! Registered as Individual Volunteer.'
        : profile.approvalStatus == VolunteerApprovalStatus.approved
            ? 'Profile updated for ${profile.name} (${profile.squadName}).'
            : 'Submitted! ${profile.name} awaits consent verification in ${profile.squadName}\'s Organization Portal.';

    _showMessage(
      msg,
      backgroundColor: profile.approvalStatus == VolunteerApprovalStatus.approved
          ? AppColors.green
          : AppColors.navy,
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
        liveWeather: _liveWeather,
        onSelectDistrict: _selectDistrict,
        onRefreshLocation: _refreshExactLocation,
        onOpenAlertsTab: () => setState(() => _publicIndex = 1),
        showMalayalam: _showMalayalam,
        onRequestBlood: _openBloodModal,
        onRequestFood: _openFoodModal,
        onRequestDisaster: _openDisasterModal,
        safetyCheckIns: _safetyCheckIns,
        onPostCheckIn: _postCheckIn,
      ),
      AlertsWeatherScreen(
        selectedDistrict: _selectedDistrict,
        liveWeather: _liveWeather,
        isWeatherLive: _isWeatherLive,
        isRefreshingWeather: _isRefreshingWeather,
        onRefreshWeather: () =>
            _fetchWeatherFor(_selectedDistrict, forceRefresh: true),
        onSelectDistrict: _selectDistrict,
        checkedActionIds: _checkedActionIds,
        onToggleActionItem: _toggleActionItem,
        showMalayalam: _showMalayalam,
      ),
      EmergencyInfoScreen(
        showMalayalam: _showMalayalam,
        detectedLocation: _detectedLocation,
        onJoinAsVolunteer: () => _openRegistration(editingExisting: false),
        onRegisterOrganization: () =>
            _openOrgPortalRoute(openCreateOrgOnLaunch: true),
        onOpenLogin: _openLoginSheet,
        onOpenMap: _openMapRoute,
        onOpenCommunityHub: _openCommunityHubRoute,
      ),
    ];

    final volunteerScreens = [
      DispatchScreen(
        tickets: _tickets,
        onDuty: _profile.onDuty,
        squadName: _profile.squadName,
        detectedLocation: _detectedLocation,
        liveWeather: _liveWeather,
        onSelectDistrict: _selectDistrict,
        onRefreshLocation: _refreshExactLocation,
        onOpenWeatherAlerts: _openAlertsRoute,
        onOpenMap: _openMapRoute,
        onOpenCommunityHub: _openCommunityHubRoute,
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
        onPhotoUpdated: (bytes) {
          setState(() => _profile = _profile.copyWith(photoBytes: bytes));
          _showMessage(
            'ID Card photo updated!',
            backgroundColor: AppColors.green,
          );
        },
        onOpenOrgPortal: _openOrgPortalRoute,
      ),
    ];

    return Scaffold(
      appBar: BrandAppBar(
        showMalayalam: _showMalayalam,
        isVolunteerMode: _isVolunteerMode,
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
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
        decoration: BoxDecoration(
          color: widget.isDarkMode
              ? const Color(0xFF131D2E)
              : AppColors.surface,
          border: Border(
            top: BorderSide(
              color: widget.isDarkMode
                  ? const Color(0xFF243248)
                  : AppColors.border,
              width: 1,
            ),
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
