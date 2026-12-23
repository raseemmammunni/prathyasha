import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prathyasha/data/mock_data.dart';
import 'package:prathyasha/data/organization_mock_data.dart';
import 'package:prathyasha/data/weather_mock_data.dart';
import 'package:prathyasha/main.dart';
import 'package:prathyasha/screens/alerts_weather_screen.dart';
import 'package:prathyasha/screens/discover_screen.dart';
import 'package:prathyasha/screens/dispatch_screen.dart';
import 'package:prathyasha/screens/emergency_info_screen.dart';
import 'package:prathyasha/screens/public_help_screen.dart';
import 'package:prathyasha/screens/walkie_talkie_screen.dart';
import 'package:prathyasha/services/certificate_pdf_service.dart';
import 'package:prathyasha/services/id_card_pdf_service.dart';
import 'package:prathyasha/services/location_service.dart';
import 'package:prathyasha/services/weather_service.dart';
import 'package:prathyasha/widgets/live_home_hero_card.dart';

class _FakeLocationService extends LocationService {
  const _FakeLocationService(this.result);

  final DetectedLocation result;

  @override
  Future<DetectedLocation> detectCurrentLocation({
    String fallbackDistrict = 'Kozhikode',
  }) async {
    return result;
  }
}

class _FakeWeatherService extends WeatherService {
  @override
  Future<WeatherFetchResult> fetchForDistrict(
    String district, {
    bool forceRefresh = false,
  }) async {
    return WeatherFetchResult(
      weather: WeatherMockData.forDistrict(district),
      isLive: true,
    );
  }
}

void main() {
  testWidgets(
    'Prathyasha unified Hero Card falls back gracefully when location is unavailable',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        PrathyashaApp(
          locationService: const _FakeLocationService(
            DetectedLocation.unavailable(district: 'Kozhikode'),
          ),
          weatherService: _FakeWeatherService(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LiveHomeHeroCard), findsOneWidget);
      expect(
        find.text('Location unavailable — Tap to select'),
        findsOneWidget,
      );
      expect(find.text('Alerts & Next Steps →'), findsOneWidget);
    },
  );

  testWidgets(
    'Prathyasha full flow: Live Weather, Emergency Toolkit, Supplies & Safe, Registration, Digital ID QR, and Volunteer Mode',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        PrathyashaApp(
          locationService: const _FakeLocationService(
            DetectedLocation(
              status: LocationDetectionStatus.detected,
              district: 'Kozhikode',
              displayLabel: 'Kozhikode, Kerala',
              isAutoDetected: true,
              latitude: 11.2588,
              longitude: 75.7804,
            ),
          ),
          weatherService: _FakeWeatherService(),
        ),
      );
      await tester.pumpAndSettle();

      // --- Night / Battery-Saver Dark Mode toggle ---
      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.light_mode_outlined));
      await tester.pumpAndSettle();

      // --- Public Mode (3 tabs + unified live Hero Card) ---
      expect(find.text('Prathyasha'), findsOneWidget);
      expect(find.text('KERALA'), findsOneWidget);
      expect(find.byType(LiveHomeHeroCard), findsOneWidget);
      expect(find.text('Kozhikode, Kerala'), findsOneWidget);
      expect(find.text('Alerts & Next Steps →'), findsOneWidget);
      expect(find.text('Get Help'), findsOneWidget);
      expect(find.text('Alerts & News'), findsOneWidget);
      expect(find.text('Emergency Info'), findsOneWidget);
      expect(find.text('Request Blood'), findsOneWidget);

      final publicScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(PublicHelpScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.scrollUntilVisible(
        find.text('Request Food'),
        150,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Request Food'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Disaster Rescue SOS'),
        150,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Disaster Rescue SOS'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text("Today's Free Meal Points"),
        200,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text("Today's Free Meal Points"), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Request Blood'),
        -200,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();

      // Submit a Blood Request in Public Mode
      await tester.tap(find.text('Request Blood'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('A-'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Hospital Name & Ward'),
        'Baby Memorial Hospital, Kozhikode',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Bystander Contact Number'),
        '+91 98470 55511',
      );
      final broadcastBtn = find.text('Broadcast A- Blood Alert');
      await tester.ensureVisible(broadcastBtn);
      await tester.pumpAndSettle();
      await tester.tap(broadcastBtn);
      await tester.pumpAndSettle();

      final createdBlood = find.text('A- Blood Needed — 1 Unit');
      await tester.scrollUntilVisible(
        createdBlood,
        250,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();
      expect(createdBlood, findsOneWidget);

      // --- Alerts & News tab (Open-Meteo LIVE badge + district switch + checklist) ---
      await tester.tap(find.text('Alerts & News'));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
      await tester.pumpAndSettle();

      expect(find.text('OPEN-METEO LIVE'), findsOneWidget);
      expect(find.text('Kozhikode'), findsWidgets);
      expect(find.text('What to Do Next'), findsOneWidget);

      // Switch district from Kozhikode -> Wayanad (Red Alert)
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Wayanad'),
        250,
        scrollable: find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wayanad'));
      await tester.pumpAndSettle();
      expect(find.text('Wayanad'), findsWidgets);
      expect(find.textContaining('RED ALERT'), findsWidgets);

      final alertsScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(AlertsWeatherScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.scrollUntilVisible(
        find.text('5-Day Weather & Rain Forecast'),
        220,
        scrollable: alertsScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('5-Day Weather & Rain Forecast'), findsOneWidget);

      final grabBag = find.text('Pack 72-hour Emergency Grab-Bag');
      await tester.scrollUntilVisible(
        grabBag,
        220,
        scrollable: alertsScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('1 / 4 READY'), findsOneWidget);
      await tester.tap(grabBag);
      await tester.pumpAndSettle();
      expect(find.text('2 / 4 READY'), findsOneWidget);

      // --- Emergency Info tab (Urgent-first: Toolkit -> Helplines -> Camps -> Resources -> Join Box) ---
      await tester.tap(find.text('Emergency Info'));
      await tester.pumpAndSettle();
      expect(find.text('Emergency Toolkit'), findsOneWidget);
      expect(find.text('SOS Strobe'), findsOneWidget);
      expect(find.text('Open Organization Dashboard'), findsNothing);

      final infoScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(EmergencyInfoScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.scrollUntilVisible(
        find.text('Kerala Emergency Helplines'),
        200,
        scrollable: infoScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('112'), findsOneWidget);
      expect(find.text('108'), findsOneWidget);

      // Scroll down to secondary Community Resources -> Relief Supplies
      final suppliesBtn = find.text('Relief Supplies');
      await tester.scrollUntilVisible(
        suppliesBtn,
        220,
        scrollable: infoScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(suppliesBtn);
      await tester.pumpAndSettle();
      expect(find.text('Relief Supplies'), findsOneWidget);
      expect(find.textContaining('Willing to Give ('), findsOneWidget);
      await tester.tap(find.textContaining('Request ('));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pledge +5').first);
      await tester.pumpAndSettle();
      expect(find.text('19 / 25 Cans'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
      await tester.pumpAndSettle();

      // Scroll down to combined Join Prathyasha box at bottom
      final joinVolunteerBtn = find.text('Want to Help Neighbor');
      await tester.scrollUntilVisible(
        joinVolunteerBtn,
        220,
        scrollable: infoScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Register as Organization'), findsOneWidget);
      expect(find.text('Already registered? Login'), findsOneWidget);
      await tester.tap(joinVolunteerBtn);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Anandu Krishnan',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone Number'),
        '+91 94470 12345',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Residential Address'),
        'Krishna Nivas, Thurakkal, Kondotty PO, Malappuram 673638',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'District / Area'),
        'Kondotty, Malappuram',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Aadhaar Number (12 digits)'),
        '482910387412',
      );
      await tester.tap(find.text('Submit for Authority Verification'));
      await tester.pumpAndSettle();

      // --- Volunteer Mode (5 bottom tabs + shared LiveHomeHeroCard) ---
      expect(find.text('Public Mode'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DispatchScreen),
          matching: find.byType(LiveHomeHeroCard),
        ),
        findsOneWidget,
      );
      final dispatchScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(DispatchScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('A- Blood Needed — 1 Unit'),
        200,
        scrollable: dispatchScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('A- Blood Needed — 1 Unit'), findsOneWidget);

      // Programs & Drives tab
      await tester.tap(find.text('Programs'));
      await tester.pumpAndSettle();
      expect(find.text('Pothichoru — Hospital Meal Drive'), findsOneWidget);
      await tester.tap(find.text('Volunteer Drives (6)'));
      await tester.pumpAndSettle();
      final discoverScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(DiscoverScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Join Drive').first,
        200,
        scrollable: discoverScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Join Drive').first);
      await tester.pumpAndSettle();
      expect(find.text('Joined'), findsWidgets);

      // Squad Chat tab
      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'On standby near Kondotty junction.',
      );
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(find.text('On standby near Kondotty junction.'), findsOneWidget);

      // Walkie-Talkie tab
      await tester.tap(find.text('Radio'));
      await tester.pumpAndSettle();
      final radioScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(WalkieTalkieScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('HOLD TO TALK'),
        200,
        scrollable: radioScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('HOLD TO TALK'), findsOneWidget);

      // My Squad tab + printable CR80 Digital Volunteer ID Card (Front/Back/QR/Address/Aadhaar)
      await tester.tap(find.text('My Squad'));
      await tester.pumpAndSettle();
      expect(find.text('Anandu Krishnan'), findsOneWidget);
      expect(find.text('PENDING AUTHORITY'), findsOneWidget);

      await tester.tap(find.text('Digital ID Card'));
      await tester.pumpAndSettle();
      expect(find.text('Digital Volunteer Pass'), findsOneWidget);
      expect(find.text('PRY-KL-5190'), findsOneWidget);
      expect(find.text('Add Photo'), findsOneWidget);
      expect(find.text('Print / Save PDF'), findsOneWidget);

      await tester.tap(find.text('Back Side'));
      await tester.pumpAndSettle();
      expect(find.text('AADHAAR NO.'), findsOneWidget);
      expect(find.text('RESIDENTIAL ADDRESS'), findsOneWidget);
      expect(find.text('XXXX XXXX 7412'), findsOneWidget);
      expect(find.text('AUTHORIZED SIGNATORY'), findsOneWidget);

      await tester.tap(find.text('Close Pass'));
      await tester.pumpAndSettle();

      // Open Organization Portal -> Verify pending volunteer -> Bulk Add -> Certificates
      await tester.tap(find.text('Organization Portal & Certificates'));
      await tester.pumpAndSettle();
      expect(find.text('Organization Portal'), findsOneWidget);
      final pendingHeading = find.text('Pending Authority Verification');
      await tester.ensureVisible(pendingHeading);
      await tester.pumpAndSettle();
      expect(pendingHeading, findsOneWidget);
      final approveBtn = find.text('Approve & Verify').first;
      await tester.ensureVisible(approveBtn);
      await tester.pumpAndSettle();
      await tester.tap(approveBtn);
      await tester.pumpAndSettle();

      // Bulk Add tab
      await tester.tap(find.text('Bulk Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Load Sample'));
      await tester.pumpAndSettle();
      final importBtn = find.text('Import Volunteers into Roster');
      await tester.ensureVisible(importBtn);
      await tester.pumpAndSettle();
      await tester.tap(importBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('Imported 3 volunteers'), findsOneWidget);

      // Certificates tab
      await tester.tap(find.textContaining('Certificates ('));
      await tester.pumpAndSettle();
      expect(find.text('Certificate of Appreciation'), findsWidgets);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
      await tester.pumpAndSettle();
      expect(find.text('VERIFIED VOLUNTEER'), findsOneWidget);
    },
  );

  test('IdCardPdfService builds valid printable CR80 PDF bytes', () async {
    final bytes = await IdCardPdfService.buildPrintablePdf(
      MockData.currentVolunteer,
    );
    expect(bytes.length, greaterThan(1000));
    final header = String.fromCharCodes(bytes.take(5));
    expect(header, '%PDF-');
  });

  test('CertificatePdfService builds valid A4 landscape PDF bytes', () async {
    final bytes = await CertificatePdfService.buildCertificatePdf(
      OrganizationMockData.initialCertificates().first,
    );
    expect(bytes.length, greaterThan(1000));
    final header = String.fromCharCodes(bytes.take(5));
    expect(header, '%PDF-');
  });

  testWidgets(
    'Exact GPS location & Register as Organization opens Dashboard',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        PrathyashaApp(
          locationService: const _FakeLocationService(
            DetectedLocation(
              status: LocationDetectionStatus.detected,
              district: 'Kozhikode',
              displayLabel: 'Thondayad Bypass Rd, Kottooli, Kozhikode, 673016',
              exactAddress: 'Thondayad Bypass Rd, Kottooli, Kozhikode, 673016',
              isAutoDetected: true,
              latitude: 11.2588,
              longitude: 75.7804,
              accuracyMeters: 14,
            ),
          ),
          weatherService: _FakeWeatherService(),
        ),
      );
      await tester.pumpAndSettle();

      // Exact location label + formatted coordinates + accuracy displayed
      expect(
        find.text('Thondayad Bypass Rd, Kottooli, Kozhikode, 673016'),
        findsOneWidget,
      );
      expect(
        find.text('11.2588° N, 75.7804° E · ±14m'),
        findsOneWidget,
      );
      expect(find.byTooltip('Detect exact GPS location'), findsOneWidget);
      final publicScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(PublicHelpScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;
      final iAmSafeBtn = find.text('I am Safe');
      await tester.scrollUntilVisible(
        iAmSafeBtn,
        200,
        scrollable: publicScroll,
      );
      await tester.pumpAndSettle();
      expect(iAmSafeBtn, findsOneWidget);

      // Navigate to Emergency Info -> scroll to Register as Organization
      await tester.tap(find.text('Emergency Info'));
      await tester.pumpAndSettle();
      expect(find.text('Open Organization Dashboard'), findsNothing);
      final infoScroll = find
          .descendant(
            of: find.descendant(
              of: find.byType(EmergencyInfoScreen),
              matching: find.byType(ListView),
            ).first,
            matching: find.byType(Scrollable),
          )
          .first;
      final regOrgBtn = find.text('Register as Organization');
      await tester.scrollUntilVisible(
        regOrgBtn,
        240,
        scrollable: infoScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(regOrgBtn);
      await tester.pumpAndSettle();

      // Registration sheet auto-opens with mandatory Reg No, Address, Email & Password
      expect(find.text('Create Organization Portal'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Organization Name *'),
        'Malabar Care Trust',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Registration Number * (Mandatory)'),
        'KL/KKD/2026/901',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Official Address * (Mandatory)'),
        '2nd Floor, Civic Plaza, Mavoor Road, Kozhikode 673004',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Authorized Authority Name *'),
        'Dr. Anoop Nair',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Official Contact Phone *'),
        '+91 98470 90123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Official Email (Login ID) *'),
        'admin@malabarcare.org',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Portal Login Password *'),
        'care2026',
      );
      final launchBtn = find.text('Launch Organization Portal');
      await tester.ensureVisible(launchBtn);
      await tester.pumpAndSettle();
      await tester.tap(launchBtn);
      await tester.pumpAndSettle();

      // Lands directly on the newly created Organization's Dashboard
      expect(find.text('Organization Portal'), findsOneWidget);
      expect(find.text('Malabar Care Trust'), findsWidgets);
      expect(find.text('Dashboard (0)'), findsOneWidget);

      // Go back and test Login as that newly registered Organization
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).clearSnackBars();
      await tester.pumpAndSettle();
      final loginBtn = find.text('Already registered? Login');
      await tester.scrollUntilVisible(
        loginBtn,
        150,
        scrollable: infoScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(loginBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Organization'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'Organization Email / Reg No. / Name',
        ),
        'admin@malabarcare.org',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'care2026',
      );
      final loginSubmit = find.text('Login to Organization Dashboard');
      await tester.ensureVisible(loginSubmit);
      await tester.pumpAndSettle();
      await tester.tap(loginSubmit);
      await tester.pumpAndSettle();
      expect(find.text('Organization Portal'), findsOneWidget);
      expect(find.text('Malabar Care Trust'), findsWidgets);
    },
  );
}
